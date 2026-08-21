# Python imports
from functools import cache
import random
from datetime import date
from decimal import Decimal

## Data/ Data science/AI imports
from faker import Faker

# 3rd Party Imports

# Local imports
from .schema import Customer, Bank, Merchant
from .constraints import (Gender, CustomerSegment, StatusEnum, AcquisitionChannel, 
    BankType, MerchantType, MerchantTier, BusinessCategory, KYCVerificationStatus, 
    KYCVerificationMethod, AccountType, Currency, AccountStatus, DeviceType, 
    TransferStatus, TransferType,
    CardType, CardNetwork, CardStatus)
from .schema import KYCProfile, Account, Device, Transfer, Card


@cache
def get_faker_instance():
    """Returns a singleton instance of Faker."""
    if not hasattr(get_faker_instance, "_faker"):
        get_faker_instance._faker = Faker()
    return get_faker_instance._faker

def generate_synthetic_customers(count: int = 10) -> list[Customer]:
    fake = get_faker_instance()
    customers = []
    for _ in range(count):
        customer = Customer(
            first_name=fake.first_name(),
            last_name=fake.last_name(),
            email=fake.unique.email(),
            phone_number=fake.phone_number()[:20],
            date_of_birth=fake.date_of_birth(minimum_age=18, maximum_age=70),
            gender=random.choice(list(Gender)),
            state=fake.state(),
            city=fake.city(),
            occupation=fake.job()[:100],
            monthly_income=Decimal(str(random.randint(50000, 2000500))),
            customer_segment=random.choice(list(CustomerSegment)),
            signup_date=fake.date_between(start_date="-3y", end_date="today"),
            status=random.choice(list(StatusEnum)),
            acquisition_channel=random.choice(list(AcquisitionChannel))
        )
        customers.append(customer)
    return customers

def generate_synthetic_banks(count: int = 5) -> list[Bank]:
    """Generates a list of synthetic Bank model instances."""
    fake = get_faker_instance()
    banks = []
    # Use a set to keep track of bank names to maintain the UNIQUE constraint
    used_bank_names = set()
    
    for _ in range(count):
        while True:
            bank_name = f"{fake.company()} Bank"[:50]
            if bank_name not in used_bank_names:
                used_bank_names.add(bank_name)
                break
                
        bank = Bank(
            bank_name=bank_name,
            bank_type=random.choice(list(BankType))
        )
        banks.append(bank)
    return banks

def generate_synthetic_merchants(count: int = 10) -> list[Merchant]:
    """Generates a list of synthetic Merchant model instances."""
    fake = get_faker_instance()
    merchants = []
    used_merchant_names = set()
    
    for _ in range(count):
        while True:
            merchant_name = fake.company()[:50]
            if merchant_name not in used_merchant_names:
                used_merchant_names.add(merchant_name)
                break
                
        merchant = Merchant(
            merchant_name=merchant_name,
            merchant_type=random.choice(list(MerchantType)),
            merchant_tier=random.choice(list(MerchantTier)),
            business_category=random.choice(list(BusinessCategory)),
            state=fake.state()[:50],
            city=fake.city()[:50],
            onboarding_date=fake.date_between(start_date="-3y", end_date="today"),
            status=random.choice(list(StatusEnum)),
            # Generates a random commission rate like 0.0150 (between 0% and 5%)
            commission_rate=Decimal(str(round(random.uniform(0.0010, 0.0500), 4)))
        )
        merchants.append(merchant)
    return merchants

def generate_synthetic_kyc_profiles(customer_ids: list[int]) -> list[KYCProfile]:
    """Generates a KYC profile for each provided customer ID."""
    fake = get_faker_instance()
    kyc_profiles = []
    for cust_id in customer_ids:
        status = random.choice(list(KYCVerificationStatus))
        verified = status == KYCVerificationStatus.VERIFIED
        
        kyc = KYCProfile(
            customer_id=cust_id,
            kyc_level=random.randint(1, 3),
            bvn_verified=verified or random.choice([True, False]),
            nin_verified=verified or random.choice([True, False]),
            identity_verified_at=fake.date_time_between(start_date="-2y", end_date="now") if verified else None,
            verification_status=status,
            verification_method=random.choice(list(KYCVerificationMethod)),
            failure_reason=fake.sentence() if status == KYCVerificationStatus.FAILED else None,
            updated_at=fake.date_time_between(start_date="-1y", end_date="now")
        )
        kyc_profiles.append(kyc)
    return kyc_profiles

def generate_synthetic_accounts(customer_ids: list[int], accounts_per_customer: int = 1) -> list[Account]:
    """Generates synthetic accounts ensuring unique 10-digit account numbers."""
    fake = get_faker_instance()
    accounts = []
    used_account_numbers = set()
    
    for cust_id in customer_ids:
        for _ in range(accounts_per_customer):
            while True:
                acc_num = "".join([str(random.randint(0, 9)) for _ in range(10)])
                if acc_num not in used_account_numbers:
                    used_account_numbers.add(acc_num)
                    break
            
            status = random.choice(list(AccountStatus))
            opened_date = fake.date_time_between(start_date="-3y", end_date="-1m")
            
            account = Account(
                customer_id=cust_id,
                account_number=acc_num,
                account_type=random.choice(list(AccountType)),
                currency=random.choice(list(Currency)),
                opened_at=opened_date,
                closed_at=fake.date_time_between(start_date=opened_date, end_date="now") if status == AccountStatus.CLOSED else None,
                status=status,
                current_balance=Decimal(str(round(random.uniform(500.0, 1500000.0), 2)))
            )
            accounts.append(account)
    return accounts

def generate_synthetic_devices(customer_ids: list[int]) -> list[Device]:
    """Generates synthetic device records linked to customers."""
    fake = get_faker_instance()
    devices = []
    device_models = {
        DeviceType.MOBILE: ["iPhone 13", "Samsung Galaxy S22", "Tecno Camon 19", "Redmi Note 11"],
        DeviceType.TABLET: ["iPad Pro", "Samsung Galaxy Tab", "Lenovo Tab M10"],
        DeviceType.DESKTOP: ["Windows PC", "MacBook Pro", "Dell Inspiron"]
    }
    
    for cust_id in customer_ids:
        # Give each customer 1 to 2 devices
        for _ in range(random.randint(1, 2)):
            dtype = random.choice(list(DeviceType))
            first_seen = fake.date_time_between(start_date="-2y", end_date="-30d")
            
            device = Device(
                customer_id=cust_id,
                device_type=dtype,
                device_model=random.choice(device_models[dtype]),
                os_version=fake.numerify(text="iOS #.#.#") if dtype == DeviceType.MOBILE else fake.numerify(text="v#.##"),
                is_trusted=random.choice([True, False]),
                is_active=random.choice([True, True, False]), # Weighted towards active
                first_seen_at=first_seen,
                last_seen_at=fake.date_time_between(start_date=first_seen, end_date="now")
            )
            devices.append(device)
    return devices

def generate_synthetic_transfers(
    accounts_data: list[dict], bank_ids: list[int], count: int = 10
) -> list[Transfer]:
    """Generates synthetic transfers using active account mapping records."""
    fake = get_faker_instance()
    transfers = []
    for _ in range(count):
        sender = random.choice(accounts_data)
        receiver = random.choice(accounts_data)
        
        status = random.choice(list(TransferStatus))
        initiated = fake.date_time_between(start_date="-1y", end_date="now")
        
        transfer = Transfer(
            customer_id=sender["customer_id"],
            sender_account_number=sender["account_number"],
            receiver_account_number=receiver["account_number"],
            sender_bank_id=random.choice(bank_ids),
            receiver_bank_id=random.choice(bank_ids),
            sender_account_id=sender["account_id"],
            receiver_account_id=receiver["account_id"],
            amount=Decimal(str(round(random.uniform(1000.0, 500000.0), 2))),
            fee=Decimal("10.00") if random.choice([True, False]) else Decimal("0.00"),
            currency=sender["currency"],
            transfer_type=TransferType.INTERNAL if sender["customer_id"] == receiver["customer_id"] else TransferType.INTERBANK,
            status=status,
            initiated_at=initiated,
            completed_at=fake.date_time_between(start_date=initiated, end_date="now") if status == TransferStatus.SUCCESSFUL else None
        )
        transfers.append(transfer)
    return transfers

def generate_synthetic_cards(
    accounts_data: list[dict], cards_per_account: int = 1
) -> list[Card]:
    """Generates synthetic payment cards mapped to specific accounts."""
    fake = get_faker_instance()
    cards = []
    used_card_numbers = set()
    
    for acc in accounts_data:
        for _ in range(cards_per_account):
            while True:
                card_num = "".join([str(random.randint(0, 9)) for _ in range(16)])
                if card_num not in used_card_numbers:
                    used_card_numbers.add(card_num)
                    break
            
            status = random.choice(list(CardStatus))
            issued = fake.date_time_between(start_date="-2y", end_date="-1m")
            
            card = Card(
                customer_id=acc["customer_id"],
                account_id=acc["account_id"],
                card_number=card_num,
                card_type=random.choice(list(CardType)),
                card_network=random.choice(list(CardNetwork)),
                is_virtual=random.choice([True, False]),
                expiration_date=fake.credit_card_expire(start="now", end="+4y"),
                cvv=str(random.randint(100, 999)),
                last_four_digits=card_num[-4:],
                status=status,
                issued_at=issued,
                activated_at=fake.date_time_between(start_date=issued, end_date="now") if status != CardStatus.INACTIVE else None,
                deactivated_at=fake.date_time_between(start_date=issued, end_date="now") if status in [CardStatus.BLOCKED, CardStatus.EXPIRED] else None
            )
            cards.append(card)
    return cards

