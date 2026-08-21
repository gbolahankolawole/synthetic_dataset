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
-- TRANSFERS
CREATE TABLE IF NOT EXISTS transfers (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id BIGINT UNSIGNED NOT NULL,
    sender_account_number VARCHAR(10) NOT NULL,
    receiver_account_number VARCHAR(10) NOT NULL,
    sender_bank_id BIGINT UNSIGNED NOT NULL,
    receiver_bank_id BIGINT UNSIGNED NOT NULL,
    sender_account_id BIGINT UNSIGNED,
    receiver_account_id BIGINT UNSIGNED,
    amount DECIMAL(18, 2),
    fee DECIMAL(18, 2),
    currency VARCHAR(3),
    transfer_type VARCHAR(20),
    status VARCHAR(20),
    initiated_at DATETIME,
    completed_at DATETIME,

    CONSTRAINT fk_transfer_customers
        FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT fk_transfer_sender_banks
        FOREIGN KEY (sender_bank_id) REFERENCES banks(id),
    CONSTRAINT fk_transfer_receiver_banks
        FOREIGN KEY (receiver_bank_id) REFERENCES banks(id),
    CONSTRAINT fk_transfer_sender_accounts
        FOREIGN KEY (sender_account_id) REFERENCES accounts(id),
    CONSTRAINT fk_transfer_receiver_accounts
        FOREIGN KEY (receiver_account_id) REFERENCES accounts(id),
    CONSTRAINT chk_transfer_currency
        CHECK (currency IN ('NGN', 'USD', 'GBP')),
    CONSTRAINT chk_transfer_type
        CHECK (transfer_type IN ('internal', 'interbank')),
    CONSTRAINT chk_transfer_status
        CHECK (status IN ('successful', 'failed', 'reversed', 'pending'))
);
-- TRANSACTIONS
CREATE TABLE IF NOT EXISTS transactions (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id BIGINT UNSIGNED NOT NULL,
    account_id BIGINT UNSIGNED NOT NULL,
    transfer_id BIGINT UNSIGNED NOT NULL,
    merchant_id BIGINT UNSIGNED,
    device_id BIGINT UNSIGNED,
    transaction_type VARCHAR(20),
    direction VARCHAR(20),
    amount DECIMAL(18, 2),
    fee DECIMAL(18, 2),
    currency VARCHAR(3),
    status VARCHAR(20),
    channel VARCHAR(20),
    transaction_reference VARCHAR(100) UNIQUE,
    failure_reason VARCHAR(255),
    ip_address VARCHAR(45),
    transaction_timestamp DATETIME,

    CONSTRAINT fk_transaction_customers
        FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT fk_transaction_accounts
        FOREIGN KEY (account_id) REFERENCES accounts(id),
    CONSTRAINT fk_transaction_transfers
        FOREIGN KEY (transfer_id) REFERENCES transfers(id),
    CONSTRAINT fk_transaction_merchants
        FOREIGN KEY (merchant_id) REFERENCES merchants(id),
    CONSTRAINT fk_transaction_devices
        FOREIGN KEY (device_id) REFERENCES devices(id),
    CONSTRAINT chk_transaction_type
        CHECK (transaction_type IN ('deposit', 'withdrawal', 'transfer', 'payment',
            'airtime', 'bill_payment')),
    CONSTRAINT chk_transaction_direction
        CHECK (direction IN ('credit', 'debit')),
    CONSTRAINT chk_transaction_currency
        CHECK (currency IN ('NGN', 'USD', 'GBP')),
    CONSTRAINT chk_transaction_channel
        CHECK (channel IN ('app', 'USSD', 'web', 'POS', 
            'ATM', 'agent')),
    CONSTRAINT chk_transaction_status
        CHECK (status IN ('successful', 'failed', 'reversed', 'pending'))
);

-- PHASE 4 — CARDS
-- CARDS
CREATE TABLE IF NOT EXISTS cards (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id BIGINT UNSIGNED NOT NULL,
    account_id BIGINT UNSIGNED NOT NULL,
    card_number VARCHAR(16) UNIQUE NOT NULL,
    card_type VARCHAR(20),
    card_network VARCHAR(20),
    is_virtual BOOLEAN,
    expiration_date DATE,
    cvv VARCHAR(4),
    last_four_digits VARCHAR(4),
    status VARCHAR(20),
    issued_at DATETIME,
    activated_at DATETIME,
    deactivated_at DATETIME,

    CONSTRAINT fk_card_customers
        FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT fk_card_accounts
        FOREIGN KEY (account_id) REFERENCES accounts(id),
    CONSTRAINT chk_card_type
        CHECK (card_type IN ('debit', 'credit', 'prepaid')),
    CONSTRAINT chk_card_network
        CHECK (card_network IN ('Visa', 'MasterCard', 'Verve')),
    CONSTRAINT chk_card_status
        CHECK (status IN ('active', 'inactive', 'blocked', 'expired'))
);
-- CARD TRANSACTIONS
CREATE TABLE IF NOT EXISTS card_transactions (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    card_id BIGINT UNSIGNED NOT NULL,
    transaction_id BIGINT UNSIGNED NOT NULL,
    merchant_id BIGINT UNSIGNED,
    amount DECIMAL(18, 2),
    currency VARCHAR(3),
    is_international BOOLEAN,
    location_state VARCHAR(50),
    transaction_type VARCHAR(20),
    channel VARCHAR(20),
    status VARCHAR(20),
    transaction_timestamp DATETIME,

    CONSTRAINT fk_card_transaction_cards
        FOREIGN KEY (card_id) REFERENCES cards(id),
    CONSTRAINT fk_card_transaction_transactions
        FOREIGN KEY (transaction_id) REFERENCES transactions(id),
    CONSTRAINT fk_card_transaction_merchants
        FOREIGN KEY (merchant_id) REFERENCES merchants(id),
    CONSTRAINT chk_card_transaction_currency
        CHECK (currency IN ('NGN', 'USD', 'GBP')),
    CONSTRAINT chk_card_transaction_type
        CHECK (transaction_type IN ('purchase', 'withdrawal', 'refund')),
    CONSTRAINT chk_card_transaction_channel
        CHECK (channel IN ('POS', 'ATM', 'online', 'contactless')),
    CONSTRAINT chk_card_transaction_status
        CHECK (status IN ('successful', 'failed', 'reversed', 'pending'))
);
-- PHASE 5 — LENDING
-- LOANS
CREATE TABLE IF NOT EXISTS loans (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id BIGINT UNSIGNED NOT NULL,
    account_id BIGINT UNSIGNED NOT NULL,
    principal_amount DECIMAL(18, 2),
    interest_rate DECIMAL(7, 4),
    term_months INT,
    application_date DATE,
    approval_date DATE,
    disbursement_date DATE,
    maturity_date DATE,
    credit_score INT,
    loan_product VARCHAR(50),
    rejection_reason VARCHAR(255),
    status VARCHAR(20),

    CONSTRAINT fk_loan_customers
        FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT fk_loan_accounts
        FOREIGN KEY (account_id) REFERENCES accounts(id),
    CONSTRAINT chk_loan_product
        CHECK (loan_product IN ('personal', 'salary advance', 'SME', 'mortgage', 
            'auto', 'education', 'payday', 'revolving', 'secured', 'unsecured')),
    CONSTRAINT chk_loan_status
        CHECK (status IN ('applied', 'approved', 'disbursed', 'repaid', 'defaulted', 'closed', 'rejected', 'pending'))
);
-- LOAN REPAYMENTS
CREATE TABLE IF NOT EXISTS loan_repayments (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    loan_id BIGINT UNSIGNED NOT NULL,
    due_date DATE,
    payment_date DATE,
    principal_due DECIMAL(18, 2),
    interest_due DECIMAL(18, 2),
    amount_paid DECIMAL(18, 2),
    days_overdue INT,
    payment_method VARCHAR(20),
    status VARCHAR(20),

    CONSTRAINT fk_loan_repayment_loans
        FOREIGN KEY (loan_id) REFERENCES loans(id),
    CONSTRAINT chk_loan_repayment_method
        CHECK (payment_method IN ('bank transfer', 'card', 'cash', 'mobile money')),
    CONSTRAINT chk_loan_repayment_status
        CHECK (status IN ('paid', 'partial', 'overdue', 'missed'))
);
-- PHASE 6 — RISK
-- FRAUD ALERTS
CREATE TABLE IF NOT EXISTS fraud_alerts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id BIGINT UNSIGNED NOT NULL,
    transaction_id BIGINT UNSIGNED NOT NULL,
    alert_type VARCHAR(50),
    risk_score DECIMAL(5, 2),
    alert_status VARCHAR(20),
    resolution VARCHAR(20),
    alert_message TEXT,
    is_resolved BOOLEAN,
    created_at DATETIME,
    resolved_at DATETIME,

    CONSTRAINT fk_fraud_alert_transactions
        FOREIGN KEY (transaction_id) REFERENCES card_transactions(id),
    CONSTRAINT fk_fraud_alert_customers
        FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT chk_fraud_alert_type
        CHECK (alert_type IN ('velocity', 'unusual_location', 'suspicious_login', 'high_value_transaction', 
            'multiple_failed_logins', 'device_change', 'account_takeover')),
    CONSTRAINT chk_fraud_alert_status
        CHECK (alert_status IN ('new', 'investigating', 'confirmed', 'false_positive', 'dismissed')),
    CONSTRAINT chk_fraud_alert_resolution
        CHECK (resolution IN ('manual_review', 'auto_block', 'auto_unblock', 'no_action'))
);
-- PHASE 7 — CUSTOMER SERVICE
-- SUPPORT TICKETS
CREATE TABLE IF NOT EXISTS support_tickets (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    customer_id BIGINT UNSIGNED NOT NULL,
    transaction_id BIGINT UNSIGNED NOT NULL,
    -- subject VARCHAR(255),
    -- description TEXT,
    category VARCHAR(100),
    resolution_type VARCHAR(100),
    customer_satisfaction INT,
    status VARCHAR(20),
    priority VARCHAR(20),
    first_response_at DATETIME,
    created_at DATETIME,
    resolved_at DATETIME,

    CONSTRAINT fk_support_ticket_customers
        FOREIGN KEY (customer_id) REFERENCES customers(id),
    CONSTRAINT chk_support_ticket_status
        CHECK (status IN ('open', 'in_progress', 'resolved', 'closed')),
    CONSTRAINT chk_support_ticket_priority
        CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    CONSTRAINT chk_support_ticket_category
        CHECK (category IN ('account_issue', 'transaction_issue', 'card_issue', 'loan_issue', 
            'technical_issue', 'fraud_alert', 'general_inquiry', 'KYC_issue', 'other')),
    CONSTRAINT chk_support_ticket_resolution_type 
        CHECK (resolution_type IN ('refund', 'explanation', 'reversal', 'investigation', 'escalation', 'no_action')),
    CONSTRAINT chk_support_ticket_customer_satisfaction
        CHECK (customer_satisfaction BETWEEN 1 AND 5)
);
-- PHASE 8 — DERIVED DATA
-- DAILY ACCOUNT SNAPSHOTS
CREATE TABLE IF NOT EXISTS account_snapshots (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    account_id BIGINT UNSIGNED NOT NULL,
    snapshot_date DATE,
    opening_balance DECIMAL(18, 2),
    closing_balance DECIMAL(18, 2),
    total_debits DECIMAL(18, 2),
    total_credits DECIMAL(18, 2),
    transaction_count INT,

    CONSTRAINT fk_account_snapshot_accounts
        FOREIGN KEY (account_id) REFERENCES accounts(id)
);
