import os
from datetime import datetime
from fastapi import FastAPI

app = FastAPI()

APP_ENV = os.getenv("APP_ENV", "local")
WELCOME_MSG = os.getenv("WELCOME_MSG", "Hello from Kubernetes!")
DB_PASSWORD = os.getenv("DB_PASSWORD", "not-set")
DATA_DIR = "/data"

@app.get("/")
def read_root():
    return {
        "status": "healthy",
        "environment": APP_ENV,
        "message": WELCOME_MSG,
        "secret_loaded": DB_PASSWORD != "not-set"
    }

@app.post("/write")
def write_data():
    os.makedirs(DATA_DIR, exist_ok=True)
    file_path = os.path.join(DATA_DIR, "audit.log")
    with open(file_path, "a") as f:
        f.write(f"Recorded event at {datetime.utcnow().isoformat()}\n")
    return {"status": "written", "path": file_path}
