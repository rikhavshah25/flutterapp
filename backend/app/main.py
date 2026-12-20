
from fastapi import FastAPI
from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel, Field

from app.database import supabase, get_authenticated_supabase

app = FastAPI(title="Tailored Trends Backend")

security = HTTPBearer()


# Cart item details
class CartItem(BaseModel):
    product_id: int
    quantity: int = Field(default=1, gt=0)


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
    return {
        "message": "Tailored Trends Backend is running!"
    }


# Get all products
@app.get("/products")
def get_products():
    response = supabase.table("products").select("*").execute()

    return {
        "products": response.data
    }


# Add product to cart
@app.post("/cart")
def add_to_cart(
    item: CartItem,
    user_id: str = Depends(get_current_user),
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    user_supabase = get_authenticated_supabase(
        credentials.credentials
    )

    existing_item = (
        user_supabase.table("cart")
        .select("*")
        .eq("user_id", user_id)
        .eq("product_id", item.product_id)
        .execute()
    )

    if existing_item.data:
        new_quantity = existing_item.data[0]["quantity"] + item.quantity

        response = (
            user_supabase.table("cart")
            .update({"quantity": new_quantity})
            .eq("user_id", user_id)
            .eq("product_id", item.product_id)
            .execute()
        )

        return {
            "message": "Cart quantity updated",
            "cart": response.data
        }

    response = (
        user_supabase.table("cart")
        .insert({
            "user_id": user_id,
            "product_id": item.product_id,
            "quantity": item.quantity
        })
        .execute()
    )

    return {
        "message": "Product added to cart",
        "cart": response.data
    }


# Get logged-in user's cart
@app.get("/cart")
def get_cart(
    user_id: str = Depends(get_current_user),
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    user_supabase = get_authenticated_supabase(
        credentials.credentials
    )

    response = (
        user_supabase.table("cart")
        .select("*, products(*)")
        .eq("user_id", user_id)
        .execute()
    )

    return {
        "cart": response.data
    }


# Remove product from cart
@app.delete("/cart/{product_id}")
def remove_from_cart(
    product_id: int,
    user_id: str = Depends(get_current_user),
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    user_supabase = get_authenticated_supabase(
        credentials.credentials
    )

    existing_item = (
        user_supabase.table("cart")
        .select("*")
        .eq("user_id", user_id)
        .eq("product_id", product_id)
        .execute()
    )

    if not existing_item.data:
        raise HTTPException(
            status_code=404,
            detail="Product not found in cart"
        )

    user_supabase.table("cart") \
        .delete() \
        .eq("user_id", user_id) \
        .eq("product_id", product_id) \
        .execute()

    return {
        "message": "Product removed from cart successfully"
    }


