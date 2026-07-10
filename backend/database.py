import os
from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker

# Kita arahkan langsung ke file 'phishing.db' di folder yang sama dengan database.py
# Ini jauh lebih stabil dan tidak akan kena error 'port blocked'
DATABASE_URL = "sqlite:///./phishing.db"

# Configure database engine untuk SQLite
# connect_args wajib ada agar SQLite aman digunakan di FastAPI (Multi-thread)
engine = create_engine(
    DATABASE_URL, 
    connect_args={"check_same_thread": False}
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

def get_db():
    """
    Dependency generator untuk session database.
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()