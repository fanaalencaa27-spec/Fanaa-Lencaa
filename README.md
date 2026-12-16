# BetX Ethiopia

A Flutter + Node.js/Express demo sports betting companion for Ethiopia.

This is a demonstration app only. It uses demo currency and does not accept deposits or place real wagers.

## Stack
- Flutter mobile app
- Node.js + Express REST API
- JWT authentication
- In-memory demo data

## Run backend
```bash
cd backend
npm install
npm start
```

The API runs at `http://localhost:3000/api`.

## Run Flutter
```bash
cd mobile
flutter pub get
flutter run
```

For a physical Android device, change `mobile/lib/core/api.dart` to use the development computer's LAN IP.

## Demo account
- Username: `demo`
- Password: `demo123`
