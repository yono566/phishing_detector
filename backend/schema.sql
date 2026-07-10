-- MySQL Database Schema
CREATE DATABASE IF NOT EXISTS phishing_detector;
USE phishing_detector;

CREATE TABLE IF NOT EXISTS scan_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    url VARCHAR(2083) NOT NULL,
    is_phishing BOOLEAN NOT NULL,
    confidence FLOAT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Extracted features saved for reference/logging
    url_length INT NOT NULL,
    num_dots INT NOT NULL,
    num_hyphens INT NOT NULL,
    has_ip BOOLEAN NOT NULL,
    has_at_symbol BOOLEAN NOT NULL,
    num_subdomains INT NOT NULL,
    num_slashes INT NOT NULL
);
