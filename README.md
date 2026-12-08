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

## Screenshots

Real captures of the app running against the live API at 390x844, not mock-ups:

| Home | Curriculum | Materials | Schedule |
| --- | --- | --- | --- |
| ![Home](docs/screenshots/home.png) | ![Curriculum](docs/screenshots/curriculum.png) | ![Materials](docs/screenshots/materials.png) | ![Schedule](docs/screenshots/schedule.png) |

**Web build:** the app also compiles for web (`flutter build web`, built and tested with Flutter 3.32.8). No hosted web demo is published yet: the backend does not send CORS headers, so a browser build cannot log in until CORS is enabled on the API. The screenshots above were taken from that web build.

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
