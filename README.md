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

## Live web demo

https://hussienelmorsy.github.io/fci-study-hub/

The demo runs entirely on sample data bundled into the build: login, departments, courses, materials, schedule and profile. There are no real students, marks or university numbers in it, and the app makes no network calls, so it works without any backend. The login screen is prefilled; any email and a password of 6 or more characters also works.

The real backend is not public. It lives at `fcihub.onrender.com`, is deployed from a teammate's account, and does not send CORS headers, so a browser build cannot reach it. The web build and its Pages workflow live on the [`web-demo`](https://github.com/hussienelmorsy/fci-study-hub/tree/web-demo) branch: `lib/core/config/demo_mode.dart` switches web builds to the sample data in `lib/data/demo/demo_data.dart`, while Android builds still call the real API.

## Screenshots

Captured from the live demo above at 390x844, not mock-ups:

| Home | Curriculum | Materials | Schedule |
| --- | --- | --- | --- |
| ![Home](docs/screenshots/home.png) | ![Curriculum](docs/screenshots/curriculum.png) | ![Materials](docs/screenshots/materials.png) | ![Schedule](docs/screenshots/schedule.png) |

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
