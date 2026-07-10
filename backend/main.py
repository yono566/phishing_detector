import os
import json
import re
import numpy as np
from datetime import datetime, timedelta, timezone
from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from sqlalchemy.orm import Session
import database
import models
from feature_extractor import extract_features, get_feature_names
import train_model

# Inisialisasi tabel database
try:
    models.Base.metadata.create_all(bind=database.engine)
except Exception as e:
    print(f"Database table generation failed: {e}")
    
app = FastAPI(
    title="Phishing Detection API",
    description="Backend API running XGBoost classification for malicious URL detection",
    version="1.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Load Model
MODEL_PATH = os.path.join(os.path.dirname(__file__), "phishing_model.json")
xgb_model = None
fallback_config = None

def load_prediction_model():
    global xgb_model, fallback_config
    if not os.path.exists(MODEL_PATH):
        try:
            train_model.train_and_save()
        except Exception as e:
            print(f"Automatic training failed: {e}")
            
    if os.path.exists(MODEL_PATH):
        try:
            with open(MODEL_PATH, "r") as f:
                data = json.load(f)
            if isinstance(data, dict) and data.get("is_fallback"):
                fallback_config = data
            else:
                import xgboost as xgb
                xgb_model = xgb.XGBClassifier()
                xgb_model.load_model(MODEL_PATH)
        except Exception as ex:
            print(f"Fallback mode active: {ex}")
            fallback_config = {"is_fallback": True, "threshold": 0.5, "weights": {"url_length": 0.05, "num_dots": 0.15}}

load_prediction_model()

class URLRequest(BaseModel):
    url: str

class URLDetectionResult(BaseModel):
    url: str
    is_phishing: bool
    confidence: float
    features: dict

def validate_url_syntax(url: str) -> bool:
    pattern = re.compile(r'^(?:http|ftp)s?://(?:(?:[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?\.)+(?:[A-Z]{2,6}\.?|[A-Z0-9-]{2,}\.?)|localhost|\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})(?::\d+)?(?:/?|[/?]\S+)$', re.IGNORECASE)
    check_url = url if re.match(r"^https?://", url, re.IGNORECASE) else "http://" + url
    return bool(re.match(pattern, check_url))

def run_prediction(features: dict) -> tuple:
    global xgb_model, fallback_config
    if xgb_model is not None:
        try:
            X_vals = np.array([[features[name] for name in get_feature_names()]])
            prob = float(xgb_model.predict_proba(X_vals)[0][1])
            return prob >= 0.5, prob
        except Exception: pass
            
    config = fallback_config if fallback_config is not None else {"threshold": 0.5, "weights": {}}
    score = sum([features.get(k, 0) * v for k, v in config.get("weights", {}).items()])
    confidence = min(max(score, 0.0), 1.0)
    return confidence >= config.get("threshold", 0.5), confidence

@app.post("/api/detect", response_model=URLDetectionResult)
def detect_url(req: URLRequest, db: Session = Depends(database.get_db)):
    url = req.url.strip()
    if not url or not validate_url_syntax(url):
        raise HTTPException(status_code=400, detail="Invalid URL format.")
        
    features = extract_features(url)
    is_phishing, confidence = run_prediction(features)
    
    # Simpan dengan Waktu WIB
    wib = timezone(timedelta(hours=7))
    try:
        scan_log = models.ScanHistory(
            url=url, 
            is_phishing=is_phishing, 
            confidence=confidence, 
            created_at=datetime.now(wib),
            **{k: (bool(v) if isinstance(v, (int, float)) else v) for k, v in features.items()}
        )
        db.add(scan_log); db.commit()
    except Exception as e:
        db.rollback()

    return {"url": url, "is_phishing": is_phishing, "confidence": confidence, "features": features}

@app.get("/api/history")
def get_history(db: Session = Depends(database.get_db)):
    return [{"id": r.id, "url": r.url, "is_phishing": r.is_phishing, "confidence": r.confidence, "created_at": r.created_at.isoformat()} for r in db.query(models.ScanHistory).order_by(models.ScanHistory.created_at.desc()).limit(50).all()]

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)