
from fastapi import FastAPI
from app.database import supabase

app = FastAPI(title="Tailored Trends Backend")


@app.get("/")
def home():
    return {"message": "Tailored Trends Backend is running!"}


@app.get("/products")
def get_products():
    response = supabase.table("products").select("*").execute()

    return {
        "products": response.data
    }
