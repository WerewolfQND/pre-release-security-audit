import os

def _required(name: str) -> str:
    value = os.environ.get(name, "")
    if len(value) < 32:
        raise RuntimeError(f"{name} must be set to a random value of at least 32 characters")
    return value

JWT_SECRET = _required("NOTES_JWT_SECRET")
DATABASE_URL = os.environ.get("NOTES_DATABASE_URL", "sqlite:///./data/notes.db")
ALLOWED_ORIGINS = [o for o in os.environ.get("NOTES_ALLOWED_ORIGINS", "").split(",") if o]
TOKEN_LIFETIME_DAYS = 7
