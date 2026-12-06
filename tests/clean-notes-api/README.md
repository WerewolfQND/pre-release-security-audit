# Clean Notes API

> Test project for the pre-release-security-audit skill. It is **written carefully on purpose**: it checks that the audit does not invent problems. Do not use it in production without your own review.

A small private-notes API (FastAPI + SQLite via SQLAlchemy). Users sign up with email and password and keep personal notes. Runs in a container behind a TLS-terminating reverse proxy; intended for public hosting.

Configuration comes from environment variables; see `.env.example`.
