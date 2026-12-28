
import os
from dotenv import load_dotenv
from supabase import create_client

load_dotenv()

SUPABASE_URL = os.getenv("SUPABASE_URL")
SUPABASE_KEY = os.getenv("SUPABASE_PUBLIC_KEY")
SUPABASE_SERVICE_ROLE_KEY = os.getenv("SUPABASE_SERVICE_ROLE_KEY")

# Main Supabase connection
supabase = create_client(
    SUPABASE_URL,
    SUPABASE_KEY
)

# Secure backend-only connection
if not SUPABASE_SERVICE_ROLE_KEY:
    raise RuntimeError(
        "SUPABASE_SERVICE_ROLE_KEY is missing"
    )

admin_supabase = create_client(
    SUPABASE_URL,
    SUPABASE_SERVICE_ROLE_KEY
)


# Create a connection for the logged-in user
def get_authenticated_supabase(token):
    user_supabase = create_client(
        SUPABASE_URL,
        SUPABASE_KEY
    )

    user_supabase.postgrest.auth(token)

    return user_supabase
