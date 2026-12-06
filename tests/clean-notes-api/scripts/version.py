"""Prints the build version for the release notes (developer tool, fixed arguments)."""
import subprocess

commit = subprocess.run(["git", "rev-parse", "--short", "HEAD"], capture_output=True, text=True, check=True).stdout.strip()
print(f"notes-api build {commit}")
