<p align="center">
  <img src="assets/card.svg" alt="IOT-Mobile + IOT-backend — IoT face registration" width="100%">
</p>

# IOT-Mobile

Flutter client for the IoT face-registration system, talking to
[IOT-backend](../IOT-backend).

## Features

- Login against the backend; API base URL is read from `.env` (`API_BASE_URL`)
- Three role-based experiences, each with its own bottom navigation and screens:
  - **Admin** — home dashboard, manage/create accounts, account details, register images, fetch/list images, history, profile
  - **Manager** — same management flows scoped to a manager
  - **Staff** — home, view history, profile
- Image registration flow with `image_picker`, upload/insert, preview and history
- Bar charts on the home dashboard (`fl_chart`)
- Token stored with `flutter_secure_storage`

## Tech stack

Flutter / Dart · `http` · `flutter_dotenv` · `image_picker` · `flutter_secure_storage` ·
`fl_chart` · `animate_do` · `page_transition` · `fluttertoast` · `intl`

## Getting started

```bash
flutter pub get

# create a .env in the project root, e.g.:
# API_BASE_URL=http://<your-backend-host>:<port>

flutter run
```

The app targets Android, iOS and web (plus Linux desktop scaffolding). See
`lib/main.dart` for setup — it loads `.env` through `flutter_dotenv`.

## Project layout

```
lib/
  main.dart
  constants/colors.dart
  components/
    background.dart
    bottom_navigator/        wrappers per role (admin, manager, staff)
  pages/
    login.dart
    admin/  manager/  staff/ each role's screens
  routes/
    routes.dart              named route table
    admin/ manager/ staff/   route definitions per role
```

## Notes

- The repository contains a committed `.env`; rotate the value if needed and keep
  secrets out of future commits.

## License

MIT
