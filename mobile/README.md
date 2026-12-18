# PantryPal

A Flutter mobile app for tracking the food in your kitchen and using it before it expires.
Built for CI6330 Mobile Application Development (Coursework 2, project area: Food and Drink).

## Features
- Register and log in (JWT authentication)
- Dashboard with fresh, expiring-soon and expired counts, and a "use these first" list
- Pantry list with search, location filters and expiry filters
- Add, edit and delete items with validation (full CRUD through a REST API)
- Item details with quick quantity updates
- Works offline: changes are saved on the device and synced automatically when the connection returns
- Conflict detection when an item was changed on another device
- Custom animated expiry ring component

## Tech stack
| Layer | Technology |
|---|---|
| Mobile app | Flutter, Dart |
| Architecture | MVVM (Views, ViewModels, Repositories, Data sources) |
| State management | Provider |
| HTTP client | Dio |
| Offline storage | Hive |
| Backend | Node.js, Express (MVC) |
| Database | MongoDB Atlas |

## Project structure
```
backend/   Express REST API
mobile/    Flutter app
```

## Running the backend
```bash
cd backend
npm install
# create backend/.env with PORT, MONGO_URI and JWT_SECRET
npm run dev
```

## Running the app
```bash
cd mobile
flutter pub get
flutter run
```
Set the API address in `mobile/lib/core/constants/app_constants.dart`.

## API endpoints
| Method | Endpoint | Description |
|---|---|---|
| POST | /api/auth/register | Create an account |
| POST | /api/auth/login | Log in |
| GET | /api/auth/me | Current user |
| GET | /api/items | List items (search and filters) |
| GET | /api/items/summary | Dashboard counts |
| GET | /api/items/:id | One item |
| POST | /api/items | Create an item |
| PUT | /api/items/:id | Update an item |
| DELETE | /api/items/:id | Delete an item |
