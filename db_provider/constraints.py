# Python imports
from enum import Enum

## Data/ Data science/AI imports

# 3rd Party Imports

# Local imports


# --- BANKS ENUMS ---
class BankType(str, Enum):
    COMMERCIAL = "commercial_bank"
    MICROFINANCE = "microfinance_bank"
    PAYMENT_SERVICE = "payment_service_bank"
    MERCHANT = "merchant_bank"
    ISLAMIC = "islamic_bank"

# --- MERCHANTS ENUMS ---
class MerchantType(str, Enum):
    RETAIL = "retail"
    WHOLESALE = "wholesale"
    ONLINE = "online"
    PHYSICAL = "physical"

class MerchantTier(str, Enum):
    TIER_1 = "tier_1"
    TIER_2 = "tier_2"
    TIER_3 = "tier_3"

class BusinessCategory(str, Enum):
    ELECTRONICS = "electronics"
    FASHION = "fashion"
    GROCERY = "grocery"
    HEALTHCARE = "healthcare"
    ENTERTAINMENT = "entertainment"
    EDUCATION = "education"
    TRANSPORTATION = "transportation"
    HOSPITALITY = "hospitality"
    REAL_ESTATE = "real_estate"
    FINANCE = "finance"
    OTHER = "other"

class StatusEnum(str, Enum):
    ACTIVE = "active"
    INACTIVE = "inactive"
    SUSPENDED = "suspended"
    CLOSED = "closed"

# --- CUSTOMERS ENUMS ---
class Gender(str, Enum):
    MALE = "Male"
    FEMALE = "Female"
    OTHER = "Other"

class CustomerSegment(str, Enum):
    MASS_MARKET = "mass_market"
    AFFLUENT = "affluent"

class AcquisitionChannel(str, Enum):
    REFERRAL = "referral"
    SOCIAL = "social"
    AGENT = "agent"
    ORGANIC = "organic"

# --- KYC ENUMS ---
class KYCVerificationStatus(str, Enum):
    PENDING = "pending"
    VERIFIED = "verified"
    FAILED = "failed"

class KYCVerificationMethod(str, Enum):
    BVN = "BVN"
    NIN = "NIN"
    NATIONAL_ID = "National ID"
    PASSPORT = "Passport"
    DRIVER_LICENSE = "Driver License"

# --- ACCOUNT ENUMS ---
class AccountType(str, Enum):
    SAVINGS = "savings"
    CURRENT = "current"
    WALLET = "wallet"

class Currency(str, Enum):
    NGN = "NGN"
    USD = "USD"
    GBP = "GBP"

class AccountStatus(str, Enum):
    ACTIVE = "active"
    FROZEN = "frozen"
    CLOSED = "closed"

# --- DEVICE ENUMS ---
class DeviceType(str, Enum):
    MOBILE = "mobile"
    TABLET = "tablet"
    DESKTOP = "desktop"

# --- TRANSFER ENUMS ---
class TransferType(str, Enum):
    INTERNAL = "internal"
    INTERBANK = "interbank"

class TransferStatus(str, Enum):
    SUCCESSFUL = "successful"
    FAILED = "failed"
    REVERSED = "reversed"
    PENDING = "pending"

# --- TRANSACTION ENUMS ---
class TransactionType(str, Enum):
    DEPOSIT = "deposit"
    WITHDRAWAL = "withdrawal"
    TRANSFER = "transfer"
    PAYMENT = "payment"
    AIRTIME = "airtime"
    BILL_PAYMENT = "bill_payment"

class TransactionDirection(str, Enum):
    CREDIT = "credit"
    DEBIT = "debit"

class TransactionChannel(str, Enum):
    APP = "app"
    USSD = "USSD"
    WEB = "web"
    POS = "POS"
    ATM = "ATM"
    AGENT = "agent"

# --- CARD ENUMS ---
class CardType(str, Enum):
    DEBIT = "debit"
    CREDIT = "credit"
    PREPAID = "prepaid"

class CardNetwork(str, Enum):
    VISA = "Visa"
    MASTERCARD = "MasterCard"
    VERVE = "Verve"

class CardStatus(str, Enum):
    ACTIVE = "active"
    INACTIVE = "inactive"
    BLOCKED = "blocked"
    EXPIRED = "expired"

# --- CARD TRANSACTION ENUMS ---
class CardTransactionType(str, Enum):
    PURCHASE = "purchase"
    WITHDRAWAL = "withdrawal"
    REFUND = "refund"

class CardTransactionChannel(str, Enum):
    POS = "POS"
    ATM = "ATM"
    ONLINE = "online"
    CONTACTLESS = "contactless"

