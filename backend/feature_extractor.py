import re
from urllib.parse import urlparse

def extract_features(url: str) -> dict:
    """
    Extracts lexical features from a URL.
    Returns a dictionary of features and values.
    """
    # Ensure scheme is present for urlparse to work correctly
    original_url = url
    if not re.match(r"^https?://", url, re.IGNORECASE):
        url = "http://" + url
        
    try:
        parsed_url = urlparse(url)
        hostname = parsed_url.hostname or ""
        path = parsed_url.path or ""
    except Exception:
        hostname = ""
        path = ""
        
    # Feature 1: URL Length
    url_length = len(original_url)
    
    # Feature 2: Number of dots
    num_dots = original_url.count(".")
    
    # Feature 3: Number of hyphens
    num_hyphens = original_url.count("-")
    
    # Feature 4: Contains IP address as host
    ip_pattern = r"^(?:[0-9]{1,3}\.){3}[0-9]{1,3}$"
    has_ip = 1 if re.match(ip_pattern, hostname) else 0
    
    # Feature 5: Has '@' symbol
    has_at_symbol = 1 if "@" in original_url else 0
    
    # Feature 6: Number of subdomains
    # Example: 'sub.domain.co.uk' -> dot count in hostname minus 1 (or 2 for co.uk)
    # Simple heuristic: split hostname by dot, count parts. If parts > 2, parts - 2 is subdomain count.
    hostname_parts = [p for p in hostname.split(".") if p]
    if len(hostname_parts) > 2:
        num_subdomains = len(hostname_parts) - 2
    else:
        num_subdomains = 0
        
    # Feature 7: Number of slashes
    num_slashes = original_url.count("/")
    
    return {
        "url_length": url_length,
        "num_dots": num_dots,
        "num_hyphens": num_hyphens,
        "has_ip": has_ip,
        "has_at_symbol": has_at_symbol,
        "num_subdomains": num_subdomains,
        "num_slashes": num_slashes
    }

def get_feature_names() -> list:
    """
    Returns the names of features in the exact order needed by the model.
    """
    return [
        "url_length",
        "num_dots",
        "num_hyphens",
        "has_ip",
        "has_at_symbol",
        "num_subdomains",
        "num_slashes"
    ]
