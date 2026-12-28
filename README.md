# Tailored Trends


**A fashion e-commerce mobile application built using Flutter, FastAPI and Supabase.**

Tailored Trends is a mobile shopping application designed to make online clothing shopping simple and convenient. Users can explore products, manage their shopping cart, save delivery addresses, add products to their wishlist and place orders through an integrated payment system.

The application includes a Flutter frontend, a Python FastAPI backend and Supabase for authentication and database management. Razorpay is integrated in Test Mode to demonstrate the payment process.

## What does it do?

The main idea behind Tailored Trends is to bring the essential features of an online fashion store into one mobile application.

Users can:

- Create an account and log in using email or Google Sign-In.
- Browse available clothing products.
- Search for products.
- Add products to their shopping cart.
- Increase or decrease product quantities.
- Select product sizes.
- Add products to their wishlist.
- Add, edit and delete delivery addresses.
- Select a delivery address during checkout.
- Make test payments using Razorpay.
- View their orders and track order details.
- Manage their profile and log out.

## Screenshots

Screenshots of the application will be added here to show the actual user interface and important features.

Suggested screenshots:

- Login and signup screens
- Home screen and product listing
- Product details
- Shopping cart
- Address management
- Razorpay checkout
- My orders and order tracking
- User profile

Add your screenshots inside a `screenshots` folder and display them using Markdown image links. For example:

```md
![Home Screen](screenshots/home.png)
```

## How was it made?

The application was developed using the following technologies.

**Frontend**
- Flutter
- Dart
- Material UI components

**Backend**
- Python
- FastAPI
- Uvicorn

**Database and Authentication**
- Supabase
- PostgreSQL
- Supabase Authentication
- Row Level Security (RLS)

**Payment Integration**
- Razorpay Flutter SDK
- Razorpay Test Mode
- Backend payment verification

**Deployment and Development**
- Render for backend hosting
- Git and GitHub for version control
- Android Studio and Antigravity for development and testing

## How does the application work?

The Flutter application communicates with the FastAPI backend to retrieve products and perform backend operations.

Supabase handles user authentication and stores application data such as products, cart items, addresses, wishlists and orders.

The backend verifies authenticated requests before allowing users to access their data.

For payments, the backend creates a Razorpay order using the cart details. After the payment process, the backend verifies the payment signature and payment details before creating the final order.

## Project structure

```text
flutterapp/
│
├── android/
│
├── assets/
│
├── backend/
│   ├── app/
│   │   ├── main.py
│   │   └── database.py
│   └── requirements.txt
│
├── lib/
│   ├── screens/
│   ├── services/
│   └── main.dart
│
├── .gitignore
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## Getting started

Follow these steps to run the Flutter application on your computer.

### Prerequisites

Before starting, make sure you have installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart SDK](https://dart.dev/get-dart)
- [Android Studio](https://developer.android.com/studio)
- [Git](https://git-scm.com/)

You will also need a Supabase project for the database and authentication configuration.

### 1. Clone the repository

```bash
git clone https://github.com/rikhavshah25/flutterapp.git
cd flutterapp
```

### 2. Install Flutter dependencies

```bash
flutter pub get
```

### 3. Configure environment variables

Create a `.env` file in the root directory of the project.

Add your own Supabase configuration:

```env
SUPABASE_URL=your_supabase_project_url
SUPABASE_PUBLIC_KEY=your_supabase_public_key
```

Create another `.env` file inside the `backend` directory:

```env
SUPABASE_URL=your_supabase_project_url
SUPABASE_PUBLIC_KEY=your_supabase_public_key
```

Do not upload environment files, API secrets or private keys to GitHub.

### 4. Run the Flutter application

Connect an Android device or start an Android emulator.

Run:

```bash
flutter run
```

The application will launch on the selected device.

## Backend setup

The backend is already deployed on Render, so you do not need to run it locally to use the deployed application.

**Live backend:** https://flutterapp-pmkd.onrender.com

**API documentation:** https://flutterapp-pmkd.onrender.com/docs

If you want to run the backend locally for development:

### 1. Navigate to the backend directory

```bash
cd backend
```

### 2. Create a virtual environment

```bash
python -m venv venv
```

### 3. Activate the virtual environment

Windows:

```bash
venv\Scripts\activate
```

macOS / Linux:

```bash
source venv/bin/activate
```

### 4. Install backend dependencies

```bash
pip install -r requirements.txt
```

### 5. Configure backend environment variables

Create `backend/.env` with the required Supabase configuration and the backend's private credentials.

For payment functionality, configure these variables in your local backend environment:

```env
RAZORPAY_KEY_ID=your_razorpay_test_key_id
RAZORPAY_KEY_SECRET=your_razorpay_test_secret
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key
```

Never share or commit the Razorpay secret or Supabase service role key.

### 6. Start the backend

```bash
uvicorn app.main:app --reload
```

The local backend will be available at:

```text
http://127.0.0.1:8000
```

API documentation:

```text
http://127.0.0.1:8000/docs
```

## Payment integration

Tailored Trends uses Razorpay for its payment workflow.

The current integration uses Razorpay Test Mode, which allows the checkout process to be tested without processing real payments.

The payment workflow includes:

1. The user proceeds to checkout from the shopping cart.
2. The application sends the checkout request to the FastAPI backend.
3. The backend calculates the order amount and creates a Razorpay order.
4. Razorpay Checkout opens in the application.
5. After payment, the backend verifies the payment signature and payment details.
6. Once verification succeeds, the order is created and the cart is cleared.

**Note:** The current implementation is configured for testing. It is not a live payment setup.

## API overview

The backend provides endpoints for the following operations:

- Product listing
- Shopping cart management
- Delivery address management
- Wishlist management
- Razorpay order creation
- Payment verification
- Order history
- Order tracking

For the complete endpoint list, request formats and response details, visit the [API documentation](https://flutterapp-pmkd.onrender.com/docs).

## Building the APK

To generate an Android APK, run:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Try the application

**GitHub Repository:**  
https://github.com/rikhavshah25/flutterapp

**Backend:**  
https://flutterapp-pmkd.onrender.com

**API Documentation:**  
https://flutterapp-pmkd.onrender.com/docs

**Android APK:**  
Add your GitHub Release or APK download link here after uploading the APK.

## Challenges and learning

While developing Tailored Trends, some of the important areas involved:

- Connecting a Flutter frontend with a separately deployed FastAPI backend.
- Integrating Supabase authentication with authenticated backend requests.
- Managing cart items and user-specific application data.
- Implementing address management and checkout functionality.
- Integrating Razorpay and verifying payments on the backend.
- Handling API responses and application state.
- Testing the application and fixing issues across the frontend and backend.

Working on these features helped me understand how different parts of a mobile application communicate and work together.

## AI disclosure

AI tools were used as development assistance during this project. They helped with understanding errors, debugging, reviewing code, and working through implementation issues.

The project was developed and tested as part of my own development work. I reviewed and integrated the code, configured the services, connected the frontend and backend, and tested the implemented features.

## Future improvements

Some features that can be added in future versions include:

- Live payment gateway activation.
- Push notifications.
- Product reviews and ratings.
- Improved product filtering and sorting.
- Admin dashboard for managing products and orders.
- Better order status updates.

## Author

**Tailored Trends**

Developed as a mobile application project using Flutter, FastAPI and Supabase.

GitHub: https://github.com/rikhavshah25/flutterapp