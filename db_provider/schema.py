# Python imports
from datetime import date, datetime
from decimal import Decimal
from typing import Optional

## Data/ Data science/AI imports
from pydantic import BaseModel, Field, EmailStr, ConfigDict
from pydantic.alias_generators import to_snake

# 3rd Party Imports

# Local imports
from .constraints import (BankType, CardTransactionChannel, CardTransactionType, CardTransactionType, MerchantType, MerchantTier, Gender,
    BusinessCategory, StatusEnum, CustomerSegment, KYCVerificationStatus, KYCVerificationMethod,
    AccountType, Currency, AccountStatus, DeviceType, AcquisitionChannel, 
    TransactionType, TransferStatus, TransferType, TransactionDirection, TransactionChannel,
    CardType, CardNetwork, CardStatus, )

class BaseDBModel(BaseModel):
    model_config = ConfigDict(
        use_enum_values=True,  # Serialize Enums to their string values automatically
        arbitrary_types_allowed=True,
    )

    def to_sql_insert(self, db_conn=None) -> tuple[str, tuple]:
        """Returns the SQL INSERT statement and corresponding values tuple."""
        data = self.model_dump(exclude={"id"}, exclude_none=True)
        columns = ", ".join(data.keys())
        placeholders = ", ".join(["%s"] * len(data))
        table_name = self.__class__.__name__.lower() + "s"
        sql = f"INSERT INTO {table_name} ({columns}) VALUES ({placeholders})"
        sql_params = tuple(data.values())
        if db_conn:
            with db_conn.cursor() as cursor:
                cursor.execute(sql, sql_params)
                db_conn.commit()
                # Retrieve the auto-incremented ID assigned by DB
                self.id = cursor.lastrowid
                sql_params = tuple(data.values())
        return sql, sql_params

# --- BANK MODEL ---
class Bank(BaseDBModel):
    id: Optional[int] = None
    bank_name: str = Field(..., max_length=50)
    bank_type: Optional[BankType] = None

# --- MERCHANT MODEL ---
class Merchant(BaseDBModel):
    id: Optional[int] = None
    merchant_name: str = Field(..., max_length=50)
    merchant_type: Optional[MerchantType] = None
    merchant_tier: Optional[MerchantTier] = None
    business_category: Optional[BusinessCategory] = None
    state: Optional[str] = Field(None, max_length=50)
    city: Optional[str] = Field(None, max_length=50)
    onboarding_date: Optional[date] = None
    status: Optional[StatusEnum] = None
    commission_rate: Optional[Decimal] = Field(None, ge=Decimal("0.0000"), le=Decimal("1.0000"))

# --- CUSTOMER MODEL ---
class Customer(BaseDBModel):
    id: Optional[int] = None
    first_name: str = Field(..., max_length=50)
    last_name: str = Field(..., max_length=50)
    email: EmailStr
    phone_number: Optional[str] = Field(None, max_length=20)
    date_of_birth: Optional[date] = None
    gender: Optional[Gender] = None
    state: Optional[str] = Field(None, max_length=50)
    city: Optional[str] = Field(None, max_length=50)
    occupation: Optional[str] = Field(None, max_length=100)
    monthly_income: Optional[Decimal] = Field(None, ge=Decimal("0.00"))
    customer_segment: Optional[CustomerSegment] = None
    signup_date: Optional[date] = None
    status: Optional[StatusEnum] = None
    acquisition_channel: Optional[AcquisitionChannel] = None

# --- KYC PROFILE MODEL ---
class KYCProfile(BaseDBModel):
    id: Optional[int] = None
    customer_id: int  # Foreign key reference to customer ID
    kyc_level: Optional[int] = Field(None, ge=1, le=3)
    bvn_verified: Optional[bool] = None
    nin_verified: Optional[bool] = None
    identity_verified_at: Optional[datetime] = None
    verification_status: Optional[KYCVerificationStatus] = None
    verification_method: Optional[KYCVerificationMethod] = None
    failure_reason: Optional[str] = Field(None, max_length=255)
    updated_at: Optional[datetime] = None

# --- ACCOUNT MODEL ---
class Account(BaseDBModel):
    id: Optional[int] = None
    customer_id: int
    account_number: str = Field(..., max_length=10)
    account_type: Optional[AccountType] = None
    currency: Optional[Currency] = None
    opened_at: Optional[datetime] = None
    closed_at: Optional[datetime] = None
    status: Optional[AccountStatus] = None
    current_balance: Optional[Decimal] = Field(None, ge=Decimal("0.00"))

# --- DEVICE MODEL ---
class Device(BaseDBModel):
    id: Optional[int] = None
    customer_id: int
    device_type: Optional[DeviceType] = None
    device_model: Optional[str] = Field(None, max_length=100)
    os_version: Optional[str] = Field(None, max_length=50)
    is_trusted: Optional[bool] = None
    is_active: Optional[bool] = None
    first_seen_at: Optional[datetime] = None
    last_seen_at: Optional[datetime] = None

# --- TRANSFER MODEL ---
class Transfer(BaseDBModel):
    id: Optional[int] = None
    customer_id: int
    sender_account_number: str = Field(..., max_length=10)
    receiver_account_number: str = Field(..., max_length=10)
    sender_bank_id: int
    receiver_bank_id: int
    sender_account_id: Optional[int] = None
    receiver_account_id: Optional[int] = None
    amount: Optional[Decimal] = Field(None, ge=Decimal("0.00"))
    fee: Optional[Decimal] = Field(None, ge=Decimal("0.00"))
    currency: Optional[Currency] = None
    transfer_type: Optional[TransferType] = None
    status: Optional[TransferStatus] = None
    initiated_at: Optional[datetime] = None
    completed_at: Optional[datetime] = None

# --- TRANSACTION MODEL ---
class Transaction(BaseDBModel):
    id: Optional[int] = None
    customer_id: int
    account_id: int
    transfer_id: int
    merchant_id: Optional[int] = None
    device_id: Optional[int] = None
    transaction_type: Optional[TransactionType] = None
    direction: Optional[TransactionDirection] = None
    amount: Optional[Decimal] = Field(None, ge=Decimal("0.00"))
    fee: Optional[Decimal] = Field(None, ge=Decimal("0.00"))
    currency: Optional[Currency] = None
    status: Optional[TransferStatus] = None  # Shares same statuses
    channel: Optional[TransactionChannel] = None
    transaction_reference: Optional[str] = Field(None, max_length=100)
    failure_reason: Optional[str] = Field(None, max_length=255)
    ip_address: Optional[str] = Field(None, max_length=45)
    transaction_timestamp: Optional[datetime] = None

# --- CARD MODEL ---
class Card(BaseDBModel):
    id: Optional[int] = None
    customer_id: int
    account_id: int
    card_number: str = Field(..., max_length=16)
    card_type: Optional[CardType] = None
    card_network: Optional[CardNetwork] = None
    is_virtual: Optional[bool] = None
    expiration_date: Optional[date] = None
    cvv: Optional[str] = Field(None, max_length=4)
    last_four_digits: Optional[str] = Field(None, max_length=4)
    status: Optional[CardStatus] = None
    issued_at: Optional[datetime] = None
    activated_at: Optional[datetime] = None
    deactivated_at: Optional[datetime] = None

# --- CARD TRANSACTION MODEL ---
class CardTransaction(BaseDBModel):
    id: Optional[int] = None
    card_id: int
    transaction_id: int
    merchant_id: Optional[int] = None
    amount: Optional[Decimal] = Field(None, ge=Decimal("0.00"))
    currency: Optional[Currency] = None
    is_international: Optional[bool] = None
    location_state: Optional[str] = Field(None, max_length=50)
    transaction_type: Optional[CardTransactionType] = None
    channel: Optional[CardTransactionChannel] = None
    status: Optional[TransferStatus] = None
    transaction_timestamp: Optional[datetime] = None


