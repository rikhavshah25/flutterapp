# Tailored Trends

Tailored Trends is a Flutter-based e-commerce application designed to provide a smooth and convenient online shopping experience. Users can browse products, view product details, manage their cart and wishlist, save delivery addresses, make test payments through Razorpay, and track their orders.

The application uses Flutter for the frontend, FastAPI for the backend, and Supabase for authentication and database management.

## Features

### User Authentication
- User registration and login using Supabase Authentication.
- Google Sign-In integration.
- Secure session management.
- User profile displaying account details.

### Product Browsing
- Fetch products from the backend.
- View product images, descriptions, prices, and details.
- Search and browse products.
- Product category filtering.

### Shopping Cart
- Add products to the cart.
- Increase or decrease product quantities.
- Remove products from the cart.
- Calculate cart subtotal and total.

### Wishlist
- Add products to the wishlist.
- Remove products from the wishlist.
- Manage saved products.

### Address Management
- Add new delivery addresses.
- Edit and delete saved addresses.
- Set a default delivery address.
- Select an address during checkout.

### Payment Integration
- Razorpay payment gateway integration.
- Razorpay Test Mode for payment testing.
- Backend order creation.
- Payment signature verification.
- Payment status validation before order creation.

### Order Management
- View placed orders.
- Check order details and status.
- Track order progress.

### User Profile
- View registered name and email.
- Access profile information.
- Secure logout functionality.

## Download APK

The Android application can be downloaded from the GitHub Releases page.

**[Download Tailored Trends v1.0.0](https://github.com/rikhavshah25/flutterapp/releases/tag/v1.0.0)**

Download `app-release.apk` from the release assets and install it on your Android device.

**Note:** Payments are currently configured in Razorpay Test Mode.

## Screenshots

### Login
![Login Screen](Screenshots/login.png)

### Home
![Home Screen](Screenshots/home.png)

### Product Details
![Product Details](Screenshots/product_details.png)

### Shopping Cart
![Shopping Cart](Screenshots/cart.png)

### Address Management
![Addresses](Screenshots/addresses.png)

### Razorpay Payment
![Razorpay Payment](Screenshots/razorpay_payment.png)

### My Orders
![My Orders](Screenshots/my_orders.png)

### Track Order
![Track Order](Screenshots/track_order.png)

### User Profile
![Profile](Screenshots/profile.png)

## Technology Stack

### Frontend
- Flutter
- Dart
- Material UI Components

### Backend
- Python
- FastAPI
- Uvicorn

### Database and Authentication
- Supabase
- PostgreSQL
- Supabase Authentication
- Row Level Security (RLS)
- Supabase Storage

### Payment Gateway
- Razorpay
- Razorpay Flutter SDK
- Razorpay Test Mode

### Deployment and Development Tools
- Render
- Git
- GitHub
- Android Studio
- Antigravity

## Application Architecture

The application follows a frontend-backend architecture.

1. The Flutter application provides the user interface.
2. Supabase Authentication manages user authentication.
3. The Flutter application communicates with the FastAPI backend through API requests.
4. FastAPI handles product data, cart operations, addresses, orders, and payment-related operations.
5. Supabase PostgreSQL stores application data.
6. Razorpay handles the payment checkout process.
7. The backend verifies payment details before confirming an order.

## Project Structure

```text
flutterapp/
│
├── android/
├── assets/
├── backend/
│   ├── app/
│   │   ├── main.py
│   │   └── database.py
│   ├── requirements.txt
│   └── .env
│
├── lib/
│   ├── main.dart
│   ├── screens/
│   └── services/
│
├── Screenshots/
│   ├── addresses.png
│   ├── cart.png
│   ├── home.png
│   ├── login.png
│   ├── my_orders.png
│   ├── product_details.png
│   ├── profile.png
│   ├── razorpay_payment.png
│   └── track_order.png
│
├── .env
├── .gitignore
├── pubspec.yaml
└── README.md
```

## Getting Started

### Prerequisites

Make sure the following tools are installed:

- Flutter SDK
- Dart SDK
- Python
- Android Studio
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/rikhavshah25/flutterapp.git
```

Navigate to the project directory:

```bash
cd flutterapp
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

### 3. Configure Frontend Environment Variables

Create a `.env` file in the root directory and add:

```env
SUPABASE_URL=your_supabase_project_url
SUPABASE_PUBLIC_KEY=your_supabase_public_key
```

Replace the placeholder values with your own Supabase project credentials.

### 4. Configure Backend Environment Variables

Create a `.env` file inside the `backend` directory:

```env
SUPABASE_URL=your_supabase_project_url
SUPABASE_PUBLIC_KEY=your_supabase_public_key
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key

RAZORPAY_KEY_ID=your_razorpay_test_key_id
RAZORPAY_KEY_SECRET=your_razorpay_test_key_secret
```

Never upload environment files or private credentials to GitHub.

### 5. Set Up the Backend

Navigate to the backend directory:

```bash
cd backend
```

Create a virtual environment:

```bash
python -m venv venv
```

Activate it on Windows:

```bash
venv\Scripts\activate
```

Install the required packages:

```bash
pip install -r requirements.txt
```

Start the FastAPI server:

```bash
uvicorn app.main:app --reload
```

The backend API documentation can be accessed at:

https://flutterapp-pmkd.onrender.com/docs

### 6. Run the Flutter Application

Open another terminal in the project root and run:

```bash
flutter run
```

Make sure the backend URL configured in the application points to the correct backend deployment or local server.

## Backend Deployment

The FastAPI backend is deployed on Render.

Backend URL:

https://flutterapp-pmkd.onrender.com

API Documentation:

https://flutterapp-pmkd.onrender.com/docs

## Razorpay Integration

Tailored Trends uses Razorpay for payment processing.

The payment workflow includes:

1. The user selects a delivery address.
2. The application requests a payment order from the backend.
3. The backend calculates the cart total and creates a Razorpay order.
4. Razorpay Checkout opens in the Flutter application.
5. After payment, the application sends payment details to the backend.
6. The backend verifies the payment signature and payment status.
7. After successful verification, the order is created and the cart is cleared.

The current integration uses Razorpay Test Mode. No real money is charged.

## Testing and Validation

The project was tested using:

- Flutter dependency installation.
- Flutter static analysis.
- Debug APK build.
- Python backend compilation.
- Python dependency checks.
- Backend API testing.
- Supabase connectivity testing.
- Razorpay Test Mode payment flow.

## Challenges and Learning

During development, I worked on integrating multiple technologies into a single application. Some of the major learning areas included:

- Connecting Flutter with a FastAPI backend.
- Managing authentication using Supabase.
- Working with database tables and Row Level Security.
- Implementing cart and address management.
- Integrating a third-party payment gateway.
- Handling payment verification on the backend.
- Deploying a backend application using Render.
- Managing application configuration and environment variables.

## Future Improvements

- Push notifications for order updates.
- Improved product recommendations.
- Product reviews and ratings.
- Enhanced order tracking.
- Production payment gateway configuration.
- Additional product categories and features.

## AI Assistance

AI tools were used during development for debugging, understanding errors, improving code, and assisting with implementation. The application logic, integration, testing, and project configuration were carried out as part of the development process.

## Author

**Rikhav Shah**

GitHub: https://github.com/rikhavshah25/flutterapp

Project: Tailored Trends