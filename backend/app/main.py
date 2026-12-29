
import os
from datetime import datetime, timedelta, timezone
from decimal import Decimal, ROUND_HALF_UP
from typing import Optional

import razorpay

from fastapi import FastAPI, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel, Field

from app.database import (
    supabase,
    admin_supabase,
    get_authenticated_supabase,
)


app = FastAPI(title="Tailored Trends Backend")
security = HTTPBearer()

# Razorpay configuration
RAZORPAY_KEY_ID = os.getenv("RAZORPAY_KEY_ID")
RAZORPAY_KEY_SECRET = os.getenv("RAZORPAY_KEY_SECRET")

razorpay_client = None

if RAZORPAY_KEY_ID and RAZORPAY_KEY_SECRET:
    razorpay_client = razorpay.Client(
        auth=(RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET)
    )


# ---------------- MODELS ----------------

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


class PaymentVerifyInput(BaseModel):
    razorpay_order_id: str
    razorpay_payment_id: str
    razorpay_signature: str


# ---------------- AUTHENTICATION ----------------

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
                detail="Invalid login session"
            )

        return user

    except HTTPException:
        raise

    except Exception:
        raise HTTPException(
            status_code=401,
            detail="Invalid or expired token"
        )


def get_user_db(
    user=Depends(get_current_user),
    credentials: HTTPAuthorizationCredentials = Depends(security)
):
    try:
        return get_authenticated_supabase(
            credentials.credentials
        ), user

    except Exception:
        raise HTTPException(
            status_code=401,
            detail="Could not authenticate request"
        )


def get_razorpay_client():
    if razorpay_client is None:
        raise HTTPException(
            status_code=503,
            detail="Razorpay is not configured on the server"
        )

    return razorpay_client


# ---------------- HOME ----------------

@app.get("/")
def home():
    return {
        "message": "Tailored Trends Backend is running!"
    }


@app.get("/health")
def health():
    return {
        "status": "ok"
    }


# ---------------- PRODUCTS ----------------

@app.get("/products")
def get_products():
    try:
        result = supabase.table("products").select("*").execute()
        return result.data

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


# ---------------- CART ----------------

@app.post("/cart")
def add_to_cart(
    item: CartItem,
    db_user=Depends(get_user_db)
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
            "data": result.data
        }

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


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
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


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
            "data": result.data
        }

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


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
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


@app.post("/addresses")
def add_address(
    address: AddressInput,
    db_user=Depends(get_user_db)
):
    db, user = db_user

    try:
        data = address.model_dump()
        data["user_id"] = user.id

        if address.is_default:
            db.table("user_addresses").update({
                "is_default": False
            }).eq("user_id", user.id).execute()

        result = db.table("user_addresses").insert(data).execute()

        return {
            "message": "Address added",
            "data": result.data
        }

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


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
            db.table("user_addresses").update({
                "is_default": False
            }).eq("user_id", user.id).execute()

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
                detail="Address not found"
            )

        return {
            "message": "Address updated",
            "data": result.data
        }

    except HTTPException:
        raise

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


@app.delete("/addresses/{address_id}")
def delete_address(
    address_id: int,
    db_user=Depends(get_user_db)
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
            "data": result.data
        }

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


@app.patch("/addresses/{address_id}/default")
def set_default_address(
    address_id: int,
    db_user=Depends(get_user_db)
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
                detail="Address not found"
            )

        db.table("user_addresses").update({
            "is_default": False
        }).eq("user_id", user.id).execute()

        result = (
            db.table("user_addresses")
            .update({"is_default": True})
            .eq("id", address_id)
            .eq("user_id", user.id)
            .execute()
        )

        return {
            "message": "Default address updated",
            "data": result.data
        }

    except HTTPException:
        raise

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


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
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


@app.post("/wishlist/{product_id}")
def add_to_wishlist(
    product_id: int,
    db_user=Depends(get_user_db)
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
            return {
                "message": "Product is already in wishlist"
            }

        result = db.table("wishlist").insert({
            "user_id": user.id,
            "product_id": product_id,
        }).execute()

        return {
            "message": "Added to wishlist",
            "data": result.data
        }

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


@app.delete("/wishlist/{product_id}")
def remove_from_wishlist(
    product_id: int,
    db_user=Depends(get_user_db)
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
            "data": result.data
        }

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


# ---------------- RAZORPAY PAYMENT ----------------

@app.post("/payments/create-order")
def create_payment_order(
    order: CheckoutInput,
    db_user=Depends(get_user_db)
):
    db, user = db_user
    client = get_razorpay_client()

    try:
        # Confirm that the address belongs to this user.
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
                detail="Delivery address not found"
            )

        # Read cart and current product prices from Supabase.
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
                detail="Your cart is empty"
            )

        total_paise = 0
        order_items = []

        for item in cart_items:
            product = item.get("products")

            if not product:
                continue

            quantity = int(item.get("quantity", 1))
            price = Decimal(str(product.get("price", 0)))

            if quantity < 1 or price <= 0:
                raise HTTPException(
                    status_code=400,
                    detail="Invalid product or quantity"
                )

            line_total_paise = int(
                (price * quantity * 100).quantize(
                    Decimal("1"),
                    rounding=ROUND_HALF_UP
                )
            )

            total_paise += line_total_paise

            order_items.append({
                "product_id": item["product_id"],
                "quantity": quantity,
                "selected_size": item.get("selected_size", "M"),
                "price": float(price),
            })

        if not order_items or total_paise <= 0:
            raise HTTPException(
                status_code=400,
                detail="No valid products in cart"
            )

        receipt = (
            f"tt_{str(user.id)[:8]}_"
            f"{datetime.now(timezone.utc).strftime('%y%m%d%H%M%S%f')}"
        )

        # Create Razorpay order.
        razorpay_order = client.order.create({
            "amount": total_paise,
            "currency": "INR",
            "receipt": receipt,
            "notes": {
                "user_id": str(user.id)
            }
        })

        # Save payment attempt using the backend-only connection.
        payment_attempt = admin_supabase.table(
            "payment_attempts"
        ).insert({
            "user_id": user.id,
            "razorpay_order_id": razorpay_order["id"],
            "amount_paise": total_paise,
            "currency": "INR",
            "delivery_address": address_result.data,
            "cart_snapshot": order_items,
            "status": "created",
        }).execute()

        if not payment_attempt.data:
            raise HTTPException(
                status_code=500,
                detail="Could not save payment attempt"
            )

        user_metadata = getattr(user, "user_metadata", {}) or {}

        return {
            "key_id": RAZORPAY_KEY_ID,
            "razorpay_order_id": razorpay_order["id"],
            "amount": total_paise,
            "currency": "INR",
            "customer": {
                "name": (
                    address_result.data.get("full_name")
                    or user_metadata.get("full_name")
                    or user_metadata.get("name")
                    or "Tailored Trends Customer"
                ),
                "email": getattr(user, "email", None),
                "contact": address_result.data.get("phone"),
            },
        }

    except HTTPException:
        raise

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


@app.post("/payments/verify")
def verify_payment(
    payment: PaymentVerifyInput,
    db_user=Depends(get_user_db)
):
    db, user = db_user
    client = get_razorpay_client()

    try:
        # Find this user's payment attempt using backend connection.
        attempt_result = (
            admin_supabase.table("payment_attempts")
            .select("*")
            .eq("razorpay_order_id", payment.razorpay_order_id)
            .eq("user_id", user.id)
            .maybe_single()
            .execute()
        )

        attempt = attempt_result.data

        if not attempt:
            raise HTTPException(
                status_code=404,
                detail="Payment attempt not found"
            )

        # Repeated successful verification returns the same order.
        if (
            attempt.get("status") == "verified"
            and attempt.get("created_order_id")
        ):
            admin_supabase.table("cart").delete().eq(
                "user_id", user.id
            ).execute()

            return {
                "message": "Payment already verified",
                "order_id": attempt["created_order_id"],
                "status": "success"
            }

        if attempt.get("status") != "created":
            raise HTTPException(
                status_code=409,
                detail="This payment attempt is already being processed or cannot be verified"
            )

        # Verify Razorpay signature.
        try:
            client.utility.verify_payment_signature({
                "razorpay_order_id": payment.razorpay_order_id,
                "razorpay_payment_id": payment.razorpay_payment_id,
                "razorpay_signature": payment.razorpay_signature,
            })

        except Exception:
            raise HTTPException(
                status_code=400,
                detail="Payment signature verification failed"
            )

        # Verify payment directly with Razorpay.
        payment_details = client.payment.fetch(
            payment.razorpay_payment_id
        )

        if payment_details.get("order_id") != payment.razorpay_order_id:
            raise HTTPException(
                status_code=400,
                detail="Payment order does not match"
            )

        if int(payment_details.get("amount", 0)) != int(
            attempt["amount_paise"]
        ):
            raise HTTPException(
                status_code=400,
                detail="Payment amount does not match"
            )

        if payment_details.get("currency") != "INR":
            raise HTTPException(
                status_code=400,
                detail="Invalid payment currency"
            )

        if payment_details.get("status") != "captured":
            raise HTTPException(
                status_code=400,
                detail="Payment has not been captured yet"
            )

        # Atomically claim this attempt to prevent duplicate processing.
        claim_result = (
            admin_supabase.table("payment_attempts")
            .update({"status": "processing"})
            .eq("id", attempt["id"])
            .eq("user_id", user.id)
            .eq("status", "created")
            .select("*")
            .execute()
        )

        if not claim_result.data:
            latest = (
                admin_supabase.table("payment_attempts")
                .select("*")
                .eq("id", attempt["id"])
                .eq("user_id", user.id)
                .maybe_single()
                .execute()
            )

            latest_attempt = latest.data or {}

            if (
                latest_attempt.get("status") == "verified"
                and latest_attempt.get("created_order_id")
            ):
                return {
                    "message": "Payment already verified",
                    "order_id": latest_attempt["created_order_id"],
                    "status": "success"
                }

            raise HTTPException(
                status_code=409,
                detail="Payment is already being processed"
            )

        created_order = None

        try:
            total_amount = float(
                Decimal(str(attempt["amount_paise"])) / Decimal("100")
            )

            tracking_number = (
                f"TT{datetime.now(timezone.utc).strftime('%y%m%d%H%M%S')}"
            )

            estimated_delivery = (
                datetime.now(timezone.utc) + timedelta(days=5)
            )

            # Create the actual order only after Razorpay verification.
            order_result = admin_supabase.table("orders").insert({
                "user_id": user.id,
                "total_amount": total_amount,
                "status": "Pending",
                "delivery_address": attempt["delivery_address"],
                "tracking_number": tracking_number,
                "estimated_delivery": estimated_delivery.isoformat(),
            }).execute()

            if not order_result.data:
                raise Exception("Could not create order")

            created_order = order_result.data[0]
            order_id = created_order["id"]

            # Insert all purchased products.
            snapshot = attempt["cart_snapshot"]

            order_items = [
                {
                    **item,
                    "order_id": order_id,
                }
                for item in snapshot
            ]

            admin_supabase.table("order_items").insert(
                order_items
            ).execute()

            # Mark the payment attempt as verified.
            update_result = (
                admin_supabase.table("payment_attempts")
                .update({
                    "razorpay_payment_id": payment.razorpay_payment_id,
                    "status": "verified",
                    "verified_at": datetime.now(
                        timezone.utc
                    ).isoformat(),
                    "created_order_id": order_id,
                })
                .eq("id", attempt["id"])
                .eq("user_id", user.id)
                .eq("status", "processing")
                .select("*")
                .execute()
            )

            if not update_result.data:
                raise Exception(
                    "Could not finalize payment verification"
                )

        except Exception:
            # Remove an incomplete order if order creation failed.
            if created_order:
                admin_supabase.table("orders").delete().eq(
                    "id", created_order["id"]
                ).eq(
                    "user_id", user.id
                ).execute()

            # Allow another verification attempt after a recoverable failure.
            admin_supabase.table("payment_attempts").update({
                "status": "created"
            }).eq(
                "id", attempt["id"]
            ).eq(
                "user_id", user.id
            ).eq(
                "status", "processing"
            ).execute()

            raise

        # Clear the cart only after successful order creation.
        admin_supabase.table("cart").delete().eq(
            "user_id", user.id
        ).execute()

        return {
            "message": "Payment verified and order placed successfully",
            "status": "success",
            "order_id": created_order["id"],
            "order": created_order,
            "total_amount": total_amount,
        }

    except HTTPException:
        raise

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


# ---------------- OLD CHECKOUT DISABLED ----------------

@app.post("/checkout")
def checkout():
    raise HTTPException(
        status_code=410,
        detail="Please use the Razorpay payment process to place an order."
    )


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
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


@app.get("/orders/{order_id}/tracking")
def track_order(
    order_id: int,
    db_user=Depends(get_user_db)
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
                detail="Order not found"
            )

        return result.data

    except HTTPException:
        raise

    except Exception as error:
        raise HTTPException(
            status_code=500,
            detail=str(error)
        )


