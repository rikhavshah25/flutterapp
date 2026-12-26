from datetime import datetime, timedelta, timezone
from typing import Optional

from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel, Field

from app.database import supabase, get_authenticated_supabase

app = FastAPI(title="Tailored Trends Backend")
security = HTTPBearer()


class CartItem(BaseModel):
    product_id: int
    quantity: int = Field(default=1, ge=1)
    selected_size: str = "M"


class AddressInput(BaseModel):
    full_name: str
    phone: str
    address_line1: str
    address_line2: Optional[str] = None
    city: str
    state: str
    postal_code: str
    landmark: Optional[str] = None
    is_default: bool = False


class CheckoutInput(BaseModel):
    address_id: int


def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(security),
):
    token = credentials.credentials
    try:
        result = supabase.auth.get_user(token)
        user = result.user

        if user is None:
            raise HTTPException(
                status_code=401,
                detail="Invalid login session",
            )

        return user

    except HTTPException:
        raise

    except Exception:
        raise HTTPException(
            status_code=401,
            detail="Invalid or expired token",
        )


def get_user_db(
    user=Depends(get_current_user),
    credentials: HTTPAuthorizationCredentials = Depends(security),
):
    try:
        return get_authenticated_supabase(credentials.credentials), user

    except Exception:
        raise HTTPException(
            status_code=401,
            detail="Could not authenticate request",
        )


@app.get("/")
def home():
    return {"message": "Tailored Trends Backend is running!"}


@app.get("/products")
def get_products():
    try:
        result = supabase.table("products").select("*").execute()
        return result.data

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


# ---------------- CART ----------------

@app.post("/cart")
def add_to_cart(
    item: CartItem,
    db_user=Depends(get_user_db),
):
    db, user = db_user

    try:
        existing = (
            db.table("cart")
            .select("id, quantity")
            .eq("user_id", user.id)
            .eq("product_id", item.product_id)
            .eq("selected_size", item.selected_size)
            .execute()
        )

        if existing.data:
            row = existing.data[0]

            result = (
                db.table("cart")
                .update({
                    "quantity": int(row["quantity"]) + item.quantity
                })
                .eq("id", row["id"])
                .eq("user_id", user.id)
                .execute()
            )

        else:
            result = db.table("cart").insert({
                "user_id": user.id,
                "product_id": item.product_id,
                "quantity": item.quantity,
                "selected_size": item.selected_size,
            }).execute()

        return {
            "message": "Product added to cart",
            "data": result.data,
        }

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


@app.get("/cart")
def get_cart(db_user=Depends(get_user_db)):
    db, user = db_user

    try:
        result = (
            db.table("cart")
            .select("*, products(*)")
            .eq("user_id", user.id)
            .order("id", desc=True)
            .execute()
        )

        return result.data

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


@app.delete("/cart/{product_id}")
def remove_from_cart(
    product_id: int,
    selected_size: str = "M",
    db_user=Depends(get_user_db),
):
    db, user = db_user

    try:
        result = (
            db.table("cart")
            .delete()
            .eq("user_id", user.id)
            .eq("product_id", product_id)
            .eq("selected_size", selected_size)
            .execute()
        )

        return {
            "message": "Product removed from cart",
            "data": result.data,
        }

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


# ---------------- ADDRESSES ----------------

@app.get("/addresses")
def get_addresses(db_user=Depends(get_user_db)):
    db, user = db_user

    try:
        result = (
            db.table("user_addresses")
            .select("*")
            .eq("user_id", user.id)
            .order("is_default", desc=True)
            .order("created_at", desc=True)
            .execute()
        )

        return result.data

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


@app.post("/addresses")
def add_address(
    address: AddressInput,
    db_user=Depends(get_user_db),
):
    db, user = db_user

    try:
        data = address.model_dump()
        data["user_id"] = user.id

        if address.is_default:
            (
                db.table("user_addresses")
                .update({"is_default": False})
                .eq("user_id", user.id)
                .execute()
            )

        result = db.table("user_addresses").insert(data).execute()

        return {
            "message": "Address added",
            "data": result.data,
        }

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


@app.put("/addresses/{address_id}")
def update_address(
    address_id: int,
    address: AddressInput,
    db_user=Depends(get_user_db),
):
    db, user = db_user

    try:
        data = address.model_dump()
        data.pop("is_default", None)

        if address.is_default:
            (
                db.table("user_addresses")
                .update({"is_default": False})
                .eq("user_id", user.id)
                .execute()
            )

            data["is_default"] = True

        result = (
            db.table("user_addresses")
            .update(data)
            .eq("id", address_id)
            .eq("user_id", user.id)
            .execute()
        )

        if not result.data:
            raise HTTPException(
                status_code=404,
                detail="Address not found",
            )

        return {
            "message": "Address updated",
            "data": result.data,
        }

    except HTTPException:
        raise

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


@app.delete("/addresses/{address_id}")
def delete_address(
    address_id: int,
    db_user=Depends(get_user_db),
):
    db, user = db_user

    try:
        result = (
            db.table("user_addresses")
            .delete()
            .eq("id", address_id)
            .eq("user_id", user.id)
            .execute()
        )

        return {
            "message": "Address deleted",
            "data": result.data,
        }

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


@app.patch("/addresses/{address_id}/default")
def set_default_address(
    address_id: int,
    db_user=Depends(get_user_db),
):
    db, user = db_user

    try:
        address = (
            db.table("user_addresses")
            .select("id")
            .eq("id", address_id)
            .eq("user_id", user.id)
            .maybe_single()
            .execute()
        )

        if not address.data:
            raise HTTPException(
                status_code=404,
                detail="Address not found",
            )

        (
            db.table("user_addresses")
            .update({"is_default": False})
            .eq("user_id", user.id)
            .execute()
        )

        result = (
            db.table("user_addresses")
            .update({"is_default": True})
            .eq("id", address_id)
            .eq("user_id", user.id)
            .execute()
        )

        return {
            "message": "Default address updated",
            "data": result.data,
        }

    except HTTPException:
        raise

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


# ---------------- WISHLIST ----------------

@app.get("/wishlist")
def get_wishlist(db_user=Depends(get_user_db)):
    db, user = db_user

    try:
        result = (
            db.table("wishlist")
            .select("*, products(*)")
            .eq("user_id", user.id)
            .order("created_at", desc=True)
            .execute()
        )

        return result.data

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


@app.post("/wishlist/{product_id}")
def add_to_wishlist(
    product_id: int,
    db_user=Depends(get_user_db),
):
    db, user = db_user

    try:
        existing = (
            db.table("wishlist")
            .select("id")
            .eq("user_id", user.id)
            .eq("product_id", product_id)
            .execute()
        )

        if existing.data:
            return {"message": "Product is already in wishlist"}

        result = db.table("wishlist").insert({
            "user_id": user.id,
            "product_id": product_id,
        }).execute()

        return {
            "message": "Added to wishlist",
            "data": result.data,
        }

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


@app.delete("/wishlist/{product_id}")
def remove_from_wishlist(
    product_id: int,
    db_user=Depends(get_user_db),
):
    db, user = db_user

    try:
        result = (
            db.table("wishlist")
            .delete()
            .eq("user_id", user.id)
            .eq("product_id", product_id)
            .execute()
        )

        return {
            "message": "Removed from wishlist",
            "data": result.data,
        }

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


# ---------------- CHECKOUT ----------------

@app.post("/checkout")
def checkout(
    order: CheckoutInput,
    db_user=Depends(get_user_db),
):
    db, user = db_user

    try:
        address_result = (
            db.table("user_addresses")
            .select("*")
            .eq("id", order.address_id)
            .eq("user_id", user.id)
            .maybe_single()
            .execute()
        )

        if not address_result.data:
            raise HTTPException(
                status_code=404,
                detail="Delivery address not found",
            )

        cart_result = (
            db.table("cart")
            .select("*, products(*)")
            .eq("user_id", user.id)
            .execute()
        )

        cart_items = cart_result.data or []

        if not cart_items:
            raise HTTPException(
                status_code=400,
                detail="Your cart is empty",
            )

        total_amount = 0.0
        order_items = []

        for item in cart_items:
            product = item.get("products")

            if not product:
                continue

            quantity = int(item.get("quantity", 1))
            price = float(product.get("price", 0))

            total_amount += price * quantity

            order_items.append({
                "product_id": item["product_id"],
                "quantity": quantity,
                "selected_size": item.get("selected_size", "M"),
                "price": price,
            })

        if not order_items:
            raise HTTPException(
                status_code=400,
                detail="No valid products in cart",
            )

        tracking_number = (
            f"TT{datetime.now(timezone.utc).strftime('%y%m%d%H%M%S')}"
        )

        estimated_delivery = (
            datetime.now(timezone.utc) + timedelta(days=5)
        )

        order_result = db.table("orders").insert({
            "user_id": user.id,
            "total_amount": total_amount,
            "status": "Pending",
            "delivery_address": address_result.data,
            "tracking_number": tracking_number,
            "estimated_delivery": estimated_delivery.isoformat(),
        }).execute()

        if not order_result.data:
            raise HTTPException(
                status_code=500,
                detail="Could not create order",
            )

        created_order = order_result.data[0]
        order_id = created_order["id"]

        for item in order_items:
            item["order_id"] = order_id

        db.table("order_items").insert(order_items).execute()

        (
            db.table("cart")
            .delete()
            .eq("user_id", user.id)
            .execute()
        )

        return {
            "message": "Order placed successfully",
            "order_id": order_id,
            "order": created_order,
            "total_amount": total_amount,
        }

    except HTTPException:
        raise

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


# ---------------- MY ORDERS ----------------

@app.get("/orders")
def get_my_orders(db_user=Depends(get_user_db)):
    db, user = db_user

    try:
        result = (
            db.table("orders")
            .select("*, order_items(*, products(*))")
            .eq("user_id", user.id)
            .order("created_at", desc=True)
            .execute()
        )

        return result.data

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))


@app.get("/orders/{order_id}/tracking")
def track_order(
    order_id: int,
    db_user=Depends(get_user_db),
):
    db, user = db_user

    try:
        result = (
            db.table("orders")
            .select(
                "id, status, created_at, estimated_delivery, "
                "tracking_number, delivery_address"
            )
            .eq("id", order_id)
            .eq("user_id", user.id)
            .maybe_single()
            .execute()
        )

        if not result.data:
            raise HTTPException(
                status_code=404,
                detail="Order not found",
            )

        return result.data

    except HTTPException:
        raise

    except Exception as error:
        raise HTTPException(status_code=500, detail=str(error))