
from typing import Literal

from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel, Field

from app.database import supabase, get_authenticated_supabase

app = FastAPI(title="Tailored Trends Backend")

security = HTTPBearer()

SizeType = Literal["XS", "S", "M", "L", "XL"]


# Cart item details
class CartItem(BaseModel):
    product_id: int
    quantity: int = Field(default=1, gt=0)
    selected_size: SizeType = "M"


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
    try:
        response = supabase.table("products").select("*").execute()

        return {
            "products": response.data
        }
    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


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
        .eq("selected_size", item.selected_size)
        .execute()
    )

    if existing_item.data:
        new_quantity = (
            existing_item.data[0]["quantity"] + item.quantity
        )

        response = (
            user_supabase.table("cart")
            .update({"quantity": new_quantity})
            .eq("user_id", user_id)
            .eq("product_id", item.product_id)
            .eq("selected_size", item.selected_size)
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
            "quantity": item.quantity,
            "selected_size": item.selected_size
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
    selected_size: SizeType = "M",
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
        .eq("selected_size", selected_size)
        .execute()
    )

    if not existing_item.data:
        raise HTTPException(
            status_code=404,
            detail="Product not found in cart"
        )

    (
        user_supabase.table("cart")
        .delete()
        .eq("user_id", user_id)
        .eq("product_id", product_id)
        .eq("selected_size", selected_size)
        .execute()
    )

    return {
        "message": "Product removed from cart successfully"
    }


# Checkout and place an order
@app.post("/checkout")
def checkout(
    user_id: str = Depends(get_current_user),
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    user_supabase = get_authenticated_supabase(
        credentials.credentials
    )

    cart_response = (
        user_supabase.table("cart")
        .select("*, products(*)")
        .eq("user_id", user_id)
        .execute()
    )

    cart_items = cart_response.data

    if not cart_items:
        raise HTTPException(
            status_code=400,
            detail="Your cart is empty"
        )

    total_amount = 0
    order_items = []

    for item in cart_items:
        product = item.get("products")

        if not product:
            raise HTTPException(
                status_code=400,
                detail="Product details not found"
            )

        price = float(product["price"])
        quantity = item["quantity"]

        total_amount += price * quantity

        order_items.append({
            "product_id": item["product_id"],
            "quantity": quantity,
            "price": price,
            "selected_size": item["selected_size"]
        })

    order_response = (
        user_supabase.table("orders")
        .insert({
            "user_id": user_id,
            "total_amount": total_amount,
            "status": "Pending"
        })
        .execute()
    )

    if not order_response.data:
        raise HTTPException(
            status_code=500,
            detail="Could not create order"
        )

    order_id = order_response.data[0]["id"]

    for item in order_items:
        item["order_id"] = order_id

    user_supabase.table("order_items").insert(
        order_items
    ).execute()

    user_supabase.table("cart").delete().eq(
        "user_id", user_id
    ).execute()

    return {
        "message": "Order placed successfully",
        "order_id": order_id,
        "total_amount": total_amount,
        "status": "Pending"
    }


# Get all orders of the logged-in user
@app.get("/orders")
def get_my_orders(
    user_id: str = Depends(get_current_user),
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    user_supabase = get_authenticated_supabase(
        credentials.credentials
    )

    response = (
        user_supabase.table("orders")
        .select("*, order_items(*, products(*))")
        .eq("user_id", user_id)
        .order("created_at", desc=True)
        .execute()
    )

    return {
        "orders": response.data
    }
