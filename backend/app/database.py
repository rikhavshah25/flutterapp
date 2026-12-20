
from pydantic._internal._dataclasses import StandardDataclass
import os
from dotenv import load_dotenv
from supabase import create_client

load_dotenv()

SUPABASE_URL = os.getenv("SUPABASE_URL")
SUPABASE_KEY = os.getenv("SUPABASE_PUBLIC_KEY")

# Main Supabase connection
supabase = create_client(
    SUPABASE_URL,
    SUPABASE_KEY
)


# Create a connection for the logged-in user
def get_authenticated_supabase(token):
    return supabase.with_token(token)




