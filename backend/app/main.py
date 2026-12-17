from fastapi import FastAPI
app = FastAPI(title = "Tailored Trends Backend")

@app.get ("/")
def home():
    return {
        "message": "Welcome to Tailored Trends Backend"
    }

@app.get("/products")
def get_products():
    return{
        "message": "Products API is working ",
        "products":[]
    }