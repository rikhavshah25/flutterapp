
from fastapi import FastAPI
from app.database import supabase
from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
app = FastAPI(title="Tailored Trends Backend")
security = HTTPBearer()

def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    token = credentials.credentials

    try:
        response = supabase.auth.get_user(token)

        if response.user is None:
            raise HTTPException(
                status_code=401,
                detail="Invalid authentication token"
            )

        return response.user.id

    except Exception:
        raise HTTPException(
            status_code=401,
            detail="Authentication failed"
        )

        
@app.get("/")
def home():
    return {"message": "Tailored Trends Backend is running!"}


@app.get("/products")
def get_products():
    response = supabase.table("products").select("*").execute()

    return {
        "products": response.data
    }






