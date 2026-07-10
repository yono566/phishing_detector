from sqlalchemy import Column, Integer, String, Boolean, Float, DateTime, func
from database import Base

class ScanHistory(Base):
    __tablename__ = "scan_history"

    id = Column(Integer, primary_key=True, index=True)
    url = Column(String(2083), nullable=False)
    is_phishing = Column(Boolean, nullable=False)
    confidence = Column(Float, nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Feature columns
    url_length = Column(Integer, nullable=False)
    num_dots = Column(Integer, nullable=False)
    num_hyphens = Column(Integer, nullable=False)
    has_ip = Column(Boolean, nullable=False)
    has_at_symbol = Column(Boolean, nullable=False)
    num_subdomains = Column(Integer, nullable=False)
    num_slashes = Column(Integer, nullable=False)
