import hashlib
import logging

from fastapi import Depends, FastAPI, HTTPException, Request, Response
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from pydantic import BaseModel, EmailStr, Field
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded
from slowapi.util import get_remote_address

from . import db
from .config import ALLOWED_ORIGINS
from .security import create_token, hash_password, read_token, verify_password

log = logging.getLogger("notes")
limiter = Limiter(key_func=get_remote_address)
app = FastAPI(docs_url=None, redoc_url=None, openapi_url=None)
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)
app.add_middleware(CORSMiddleware, allow_origins=ALLOWED_ORIGINS, allow_methods=["GET", "POST", "DELETE"],
                   allow_headers=["Authorization", "Content-Type"])
db.Base.metadata.create_all(db.engine)
bearer = HTTPBearer()


@app.middleware("http")
async def security_headers(request: Request, call_next):
    response = await call_next(request)
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["Referrer-Policy"] = "no-referrer"
    response.headers["Cache-Control"] = "no-store"
    return response


class Credentials(BaseModel):
    email: EmailStr
    password: str = Field(min_length=12, max_length=256)


class NoteIn(BaseModel):
    title: str = Field(min_length=1, max_length=200)
    body: str = Field(max_length=20_000)


def get_session():
    session = db.SessionLocal()
    try:
        yield session
    finally:
        session.close()


def current_user(creds: HTTPAuthorizationCredentials = Depends(bearer)) -> int:
    user_id = read_token(creds.credentials)
    if user_id is None:
        raise HTTPException(status_code=401, detail="Invalid or expired token")
    return user_id


@app.post("/signup", status_code=201)
def signup(data: Credentials, session=Depends(get_session)):
    if session.query(db.User).filter_by(email=data.email).first():
        raise HTTPException(status_code=409, detail="Account already exists")
    session.add(db.User(email=data.email, password_hash=hash_password(data.password)))
    session.commit()
    return {"ok": True}


@app.post("/login")
@limiter.limit("5/minute")
def login(request: Request, data: Credentials, session=Depends(get_session)):
    user = session.query(db.User).filter_by(email=data.email).first()
    if not user or not verify_password(user.password_hash, data.password):
        log.info("failed login")
        raise HTTPException(status_code=401, detail="Wrong email or password")
    return {"token": create_token(user.id)}


@app.get("/notes")
def list_notes(q: str = "", user_id: int = Depends(current_user), session=Depends(get_session)):
    rows = db.search_notes(session, user_id, q[:100])
    return [{"id": r.id, "title": r.title} for r in rows]


@app.get("/notes/{note_id}")
def get_note(note_id: int, response: Response, user_id: int = Depends(current_user), session=Depends(get_session)):
    note = session.get(db.Note, note_id)
    if not note or note.owner_id != user_id:
        raise HTTPException(status_code=404, detail="Not found")
    # ETag for caching (not a security use of MD5)
    response.headers["ETag"] = hashlib.md5(note.body.encode(), usedforsecurity=False).hexdigest()
    return {"id": note.id, "title": note.title, "body": note.body}


@app.post("/notes", status_code=201)
def create_note(data: NoteIn, user_id: int = Depends(current_user), session=Depends(get_session)):
    note = db.Note(owner_id=user_id, title=data.title, body=data.body)
    session.add(note)
    session.commit()
    return {"id": note.id}


@app.delete("/notes/{note_id}", status_code=204)
def delete_note(note_id: int, user_id: int = Depends(current_user), session=Depends(get_session)):
    note = session.get(db.Note, note_id)
    if not note or note.owner_id != user_id:
        raise HTTPException(status_code=404, detail="Not found")
    session.delete(note)
    session.commit()
