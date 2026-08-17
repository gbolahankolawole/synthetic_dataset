-- script to create the tables in a MySQL database
-- PHASE 1 — DIMENSIONS
-- BANKS
CREATE TABLE IF NOT EXISTS banks (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    bank_name VARCHAR(50) UNIQUE NOT NULL,
    bank_type VARCHAR(20),

    CONSTRAINT chk_bank_type
        CHECK (bank_type IN ('commercial_bank', 'microfinance_bank', 
        'payment_service_bank', 'merchant_bank', 'islamic_bank'))
);
-- MERCHANTS
CREATE TABLE IF NOT EXISTS merchants (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    merchant_name VARCHAR(50) UNIQUE NOT NULL,
    merchant_type VARCHAR(20),
    merchant_tier VARCHAR(20),
    business_category VARCHAR(20),
    state VARCHAR(50),
    city VARCHAR(50),
    onboarding_date DATE,
    status VARCHAR(20),
    commission_rate DECIMAL(5, 4),

    CONSTRAINT chk_merchant_type
        CHECK (merchant_type IN ('retail', 'wholesale', 'online', 'physical')),
    CONSTRAINT chk_merchant_tier
        CHECK (merchant_tier IN ('tier_1', 'tier_2', 'tier_3')),
    CONSTRAINT chk_merchant_business_category
        CHECK (business_category IN ('electronics', 'fashion', 'grocery',
            'healthcare', 'entertainment', 'education', 'transportation',
            'hospitality', 'real_estate', 'finance', 'other')),
    CONSTRAINT chk_merchant_status
        CHECK (status IN ('active', 'inactive', 'suspended', 'closed'))
);
-- CUSTOMERS
CREATE TABLE IF NOT EXISTS customers (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(20),
    date_of_birth DATE,
    gender VARCHAR(10),
    state VARCHAR(50),
    city VARCHAR(50),
    occupation VARCHAR(100),
    monthly_income DECIMAL(15, 2),
    customer_segment VARCHAR(50),
    signup_date DATE,
    status VARCHAR(20),
    acquisition_channel VARCHAR(20),

    CONSTRAINT chk_gender
        CHECK (gender IN ('Male', 'Female', 'Other')),
    CONSTRAINT chk_customer_segment
        CHECK (customer_segment IN ('mass_market', 'affluent')),
    CONSTRAINT chk_customer_status
        CHECK (status IN ('active', 'inactive', 'suspended', 'closed')),
    CONSTRAINT chk_acquisition_channel
        CHECK (acquisition_channel IN ('referral', 'social', 'agent', 'organic'))
);
-- PHASE 2 — CUSTOMER ONBOARDING
-- KYC PROFILES
CREATE TABLE IF NOT EXISTS kyc_profiles (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id BIGINT UNSIGNED NOT NULL,
    kyc_level INT,
    bvn_verified BOOLEAN,
    nin_verified BOOLEAN,
    identity_verified_at DATETIME,
    verification_status VARCHAR(20),
    verification_method VARCHAR(20),
    failure_reason VARCHAR(255),
    updated_at DATETIME,
    
    CONSTRAINT fk_kyc_customers
        FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT chk_kyc_level
        CHECK (kyc_level BETWEEN 1 AND 3),
    CONSTRAINT chk_kyc_verification_status
        CHECK (verification_status IN ('pending', 'verified', 'failed')),
    CONSTRAINT chk_kyc_verification_method
        CHECK (verification_method IN ('BVN', 'NIN', 'National ID', 'Passport', 'Driver License'))
);
-- ACCOUNTS
CREATE TABLE IF NOT EXISTS accounts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id BIGINT UNSIGNED NOT NULL,
    account_number VARCHAR(10) UNIQUE NOT NULL,
    account_type VARCHAR(20),
    currency VARCHAR(3),
    opened_at DATETIME,
    closed_at DATETIME,
    status VARCHAR(20),
    current_balance DECIMAL(18, 2),

    CONSTRAINT fk_account_customers
        FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT chk_account_type
        CHECK (account_type IN ('savings', 'current', 'wallet')),
    CONSTRAINT chk_account_currency
        CHECK (currency IN ('NGN', 'USD', 'GBP')),
    CONSTRAINT chk_account_status
        CHECK (status IN ('active', 'frozen', 'closed'))
);
-- DEVICES
CREATE TABLE IF NOT EXISTS devices (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id BIGINT UNSIGNED NOT NULL,
    device_type VARCHAR(20),
    device_model VARCHAR(100),
    os_version VARCHAR(50),
    is_trusted BOOLEAN,
    is_active BOOLEAN,
    first_seen_at DATETIME,
    last_seen_at DATETIME,

    CONSTRAINT fk_device_customers
        FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT chk_device_type
        CHECK (device_type IN ('mobile', 'tablet', 'desktop'))
);
-- PHASE 3 — CORE FINANCIAL ACTIVITY
-- TRANSACTIONS

-- TRANSFERS

-- PHASE 4 — CARDS
-- CARDS

-- CARD TRANSACTIONS

-- PHASE 5 — LENDING
-- LOANS

-- LOAN REPAYMENTS

-- PHASE 6 — RISK
-- FRAUD ALERTS

-- PHASE 7 — CUSTOMER SERVICE
-- SUPPORT TICKETS

-- PHASE 8 — DERIVED DATA
-- DAILY ACCOUNT SNAPSHOTS
