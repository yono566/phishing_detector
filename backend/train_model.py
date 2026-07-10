import os
import json
import numpy as np
import pandas as pd
from feature_extractor import extract_features, get_feature_names

def generate_synthetic_data():
    """
    Generates a synthetic list of phishing and legitimate URLs for training.
    This ensures the system is runnable immediately without requiring large files.
    """
    legitimate_urls = [
        "https://www.google.com",
        "https://www.github.com/trending",
        "https://www.microsoft.com/en-us",
        "https://www.wikipedia.org",
        "https://www.amazon.com/gp/goldbox",
        "https://www.apple.com/macbook-pro",
        "https://www.nytimes.com/section/world",
        "https://www.stackoverflow.com/questions",
        "https://www.reddit.com/r/python",
        "https://www.linkedin.com/feed",
        "https://www.netflix.com/browse",
        "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
        "https://www.facebook.com",
        "https://www.twitter.com/home",
        "https://www.zoom.us/join",
        "https://www.dropbox.com/home",
        "https://www.spotify.com",
        "https://www.medium.com",
        "https://www.quora.com",
        "https://www.slack.com"
    ]
    
    phishing_urls = [
        "http://www.secure-login-bankofamerica.com/login.php",
        "http://paypal-security-update-verification.net/signin",
        "http://192.168.100.12/verify/apple/id.html",
        "http://login-microsoftonline-com.top/auth/oauth2",
        "http://netflix-billing-alert-update.com/payment",
        "http://secure-entry-wells-fargo.info/login",
        "http://verify-identity-chase-online.org/logon",
        "http://facebook-security-check.xyz/login.php",
        "http://amazon-prime-promo-giftcard.net",
        "http://gmail-account-recovery-security.support/reset",
        "http://steam-community-trade-offer.click/inventory",
        "http://blockchain-wallet-verification.co/login",
        "http://dropbox-shared-file-download.net/pdf",
        "http://instagram-login-verify-badge.xyz",
        "http://adobe-pdf-document-viewer-online.info/sign",
        "http://bank-of-america-verify-alert.com",
        "http://walmart-gift-cards-claim-now.net",
        "http://fedex-package-tracking-update.com/receipt",
        "http://dhl-delivery-failed-notification.org/confirm",
        "http://appleid-icould-support-login.com"
    ]
    
    data = []
    
    # Process legitimate (Label 0)
    for url in legitimate_urls:
        feats = extract_features(url)
        feats["label"] = 0
        feats["url"] = url
        data.append(feats)
        
    # Process phishing (Label 1)
    for url in phishing_urls:
        feats = extract_features(url)
        feats["label"] = 1
        feats["url"] = url
        data.append(feats)
        
    return pd.DataFrame(data)

def train_and_save():
    print("Generating training dataset...")
    df = generate_synthetic_data()
    
    feature_cols = get_feature_names()
    X = df[feature_cols].values
    y = df["label"].values
    
    print("Initializing XGBoost training...")
    try:
        import xgboost as xgb
        
        # Configure model
        model = xgb.XGBClassifier(
            max_depth=3,
            learning_rate=0.1,
            n_estimators=100,
            objective="binary:logistic",
            eval_metric="logloss",
            random_state=42
        )
        
        print("Training model...")
        model.fit(X, y)
        
        # Save model
        model_path = os.path.join(os.path.dirname(__file__), "phishing_model.json")
        model.save_model(model_path)
        print(f"XGBoost model saved successfully to: {model_path}")
        
    except ImportError:
        print("Warning: xgboost is not installed. Creating a dummy model representation for development...")
        # If XGBoost is not installed during agent environment compilation,
        # write a fallback decision tree metadata file so the backend can still load it
        # and function via a simple Python heuristic predictor.
        dummy_model = {
            "is_fallback": True,
            "features": feature_cols,
            "weights": {
                "url_length": 0.05,
                "num_dots": 0.15,
                "num_hyphens": 0.20,
                "has_ip": 0.90,
                "has_at_symbol": 0.85,
                "num_subdomains": 0.25,
                "num_slashes": 0.10
            },
            "threshold": 0.5
        }
        model_path = os.path.join(os.path.dirname(__file__), "phishing_model.json")
        with open(model_path, "w") as f:
            json.dump(dummy_model, f, indent=4)
        print(f"Fallback dummy model metadata saved to: {model_path}")

if __name__ == "__main__":
    train_and_save()
