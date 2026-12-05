# FCI Study Hub

An educational app for students of the Faculty of Computers and Information at Suez Canal University. It gives students their curriculum, course materials and external training courses in one place.

## Features

- Curriculum organized by year, major and course
- External courses to build technical and soft skills
- Lecture materials, PDFs and videos
- Lecture schedule and events
- Chat between users
- Login and registration for students and admins

## Tech stack

- Flutter and Dart
- **Backend:** a REST API hosted at `fcihub.onrender.com`. Login, registration and password reset go through it, using Dio.
- **Firebase:** Firebase Auth and Cloud Firestore are used for the chat feature.
- **State management:** GetX (controllers and navigation) and Provider (settings and documents)
- The auth token is kept in the platform keystore with flutter_secure_storage
- Rive for animations

## Project status

Graduation project (2025), rated Excellent.

## Getting started

1. Clone the repo:
   ```bash
   git clone https://github.com/hussienelmorsy/fci-study-hub.git
   cd fci-study-hub
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app:
   ```bash
   flutter run
   ```
