from fastapi import FastAPI
from app.database import supabase

app = FastAPI(title="Tailored Trends Backend")


@app.get("/")
def home():
    return {"message": "Tailored Trends Backend is running!"}


@app.get("/test-db")
def test_database():
    try:
        response = supabase.table("products").select("*").limit(1).execute()

        return {
            "status": "success",
            "message": "Supabase connected successfully!"
        }

    except Exception as e:
        return {
            "status": "error",
            "message": str(e)
        }
