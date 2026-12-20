
from fastapi import FastAPI
from app.database import supabase
from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel

app = FastAPI(title="Tailored Trends Backend")

security = HTTPBearer()


# Cart item details
class CartItem(BaseModel):
    product_id: int
    quantity: int = 1


# Check the logged-in user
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

    except HTTPException:
        raise

    except Exception:
        raise HTTPException(
            status_code=401,
            detail="Authentication failed"
        )


# Home route
@app.get("/")
def home():
    return {"message": "Tailored Trends Backend is running!"}


# Get all products
@app.get("/products")
def get_products():
    response = supabase.table("products").select("*").execute()

    return {
        "products": response.data
    }
