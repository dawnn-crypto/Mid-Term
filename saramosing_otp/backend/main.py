import os
import random
import re
import resend
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from motor.motor_asyncio import AsyncIOMotorClient
from pydantic import BaseModel

app = FastAPI()

# ── Allow Flutter frontend to call this API ────────────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Configuration ──────────────────────────────────────────
# MongoDB connection — update if your MongoDB is on a different host/port
MONGO_DETAILS = os.getenv("MONGO_DETAILS", "mongodb://127.0.0.1:27017")
MONGO_DB = os.getenv("MONGO_DB", "saramosing_db")
client = AsyncIOMotorClient(MONGO_DETAILS)
db = client[MONGO_DB]
user_collection = db.user

# Resend API key + sender email from environment variables (do not hardcode)
resend.api_key = os.getenv("RESEND_API_KEY", "")
RESEND_FROM = os.getenv("RESEND_FROM", "onboarding@resend.dev")

# In-memory OTP storage  { email: otp_string }
otp_storage = {}


# ── Pydantic request models ────────────────────────────────
class LoginRequest(BaseModel):
    email: str
    password: str


class VerifyRequest(BaseModel):
    email: str
    otp_code: str


# ── Endpoints ─────────────────────────────────────────────

@app.get("/")
async def root():
    """Server health-check endpoint."""
    return {
        "status": "Server is running",
        "documentation": "Visit http://127.0.0.1:8000/docs to test the API",
    }


@app.post("/login")
async def login(request: LoginRequest):
    """
    Validates email + password against MongoDB.
    On success, generates a 6-digit OTP and sends it
    to the user's email via the Resend API.
    """
    # 1. Look up the user in MongoDB
    email = request.email.strip()
    password = request.password
    # Case-insensitive email match to reduce login mismatches
    user = await user_collection.find_one(
        {
            "email": {"$regex": f"^{re.escape(email)}$", "$options": "i"},
            "password": password,
        }
    )
    if not user:
        raise HTTPException(
            status_code=401, detail="Invalid email or password."
        )

    # 2. Generate a 6-digit OTP and store it
    otp = str(random.randint(100000, 999999))
    otp_storage[request.email] = otp

    # 3. Send OTP via Resend
    if not resend.api_key:
        raise HTTPException(
            status_code=500,
            detail="RESEND_API_KEY is not set on the backend.",
        )
    try:
        resp = resend.Emails.send(
            {
                "from": RESEND_FROM,
                "to": request.email,
                "subject": "Your Login OTP",
                "html": f"<p>Hello,</p><p>Your one-time password is: <strong>{otp}</strong></p><p>This code is valid for one use only.</p>",
                "text": f"Your one-time password is: {otp}",
            }
        )
        print(f"[INFO] Resend response: {resp}")
    except Exception as e:
        # Fallback: print OTP to server console if email fails
        print(f"[ERROR] Could not send email: {e}")
        print(f"[DEBUG] OTP for {request.email}: {otp}")

    return {
        "message": "User found. OTP sent to your email (check the console if email fails)."
    }


@app.post("/verify-otp")
async def verify_otp(request: VerifyRequest):
    """
    Validates the OTP submitted by the user.
    OTPs are single-use and deleted after successful verification.
    """
    stored_otp = otp_storage.get(request.email)

    if stored_otp and stored_otp == request.otp_code:
        del otp_storage[request.email]
        return {"message": "Login Successful!", "status": "success"}

    raise HTTPException(status_code=400, detail="Invalid or expired OTP.")
