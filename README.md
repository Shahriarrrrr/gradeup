# GradeUp

Academic performance tracking app for university students: a Flutter client and
a Django REST API.

```
Gradeup/
├── backend/            Django + DRF API (Postgres in Docker, SQLite locally)
├── gradeUp/            Flutter app (mobile + web)
└── docker-compose.yml  Full stack: db + api + web
```

## Run the whole stack

```bash
docker compose up --build
```

| What          | Where                          |
| ------------- | ------------------------------ |
| App           | http://localhost:8080          |
| API           | http://localhost:8080/api/     |
| Django admin  | http://localhost:8080/admin/   |
| API (direct)  | http://localhost:8000/api/     |

The web container serves the compiled Flutter app and proxies `/api` to the
backend, so the browser only ever talks to one origin — no CORS in the request
path. The API container waits for Postgres, migrates and seeds demo data on
boot.

## Signing in

The app opens on a login screen. **Students use their student ID as the
username**; faculty and admins use theirs.

| Role    | Username    | Password       | Lands on                        |
| ------- | ----------- | -------------- | ------------------------------- |
| Student | `011213045` | `Student@123`  | Their dashboard                 |
| Teacher | `t.nasima`  | `Teacher@123`  | Their courses + gradebook       |
| Admin   | `admin`     | `Admin@123`    | Pointer to the Django admin     |

All 8 students, 7 faculty and the admin are listed in **[CREDENTIALS.md](CREDENTIALS.md)**.

A student ID encodes department, intake year and trimester:

```
011 21 3 045
│   │  │  └── serial
│   │  └───── trimester (1 Spring, 2 Summer, 3 Fall)
│   └──────── intake year (2021)
└──────────── department (011 CSE, 012 EEE, 013 CE, 021 BBA, 031 ECO)
```

Reset the demo data (wipes every table, including users):

```bash
docker compose exec backend python manage.py seed --flush
```

## Develop the app against the API

Run the backend (Docker or `python manage.py runserver`), then point the Flutter
app at it. The base URL is a compile-time define, so it changes per platform:

```bash
cd gradeUp

# Web / desktop / iOS simulator
flutter run --dart-define=API_BASE_URL=http://localhost:8000/api

# Android emulator (the host is 10.0.2.2 from inside the emulator)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api

# Physical device on the same network
flutter run --dart-define=API_BASE_URL=http://<your-lan-ip>:8000/api
```

Without the define it defaults to `http://localhost:8000/api`
(`lib/core/api_config.dart`). In the Docker image the app is built with
`API_BASE_URL=/api`, which nginx proxies.

## Architecture notes

**Auth** is a DRF token, persisted in `SharedPreferences` and carried on every
request. `AuthGate` (in `app.dart`) decides what to render: a splash while the
saved token is checked, the login screen when signed out, and a role-appropriate
home when signed in. The data providers are created *below* the gate and keyed on
the token, so signing in as someone else builds a fresh set — one user's data can
never be left on screen for the next.

**Tenancy is enforced by the API, not the UI.** Every student endpoint filters by
the caller, so asking for another student's assignment returns 404 rather than
their data.

**State** lives in `ChangeNotifier` providers, one per slice, all sharing a
single token-carrying `ApiService`:

| Provider               | Owns                                                  |
| ---------------------- | ----------------------------------------------------- |
| `AuthProvider`         | the session token, the current user, their role        |
| `StudentProvider`      | profile, enrolments, assignments, semester history     |
| `DashboardProvider`    | weekly schedule, activity feed, achievements           |
| `NotificationProvider` | notifications + the unread badge count                 |
| `ResourceProvider`     | resource library, search, bookmarks/downloads/recent   |
| `MoodProvider`         | mood history                                           |
| `ChatProvider`         | chat history (AI reply comes from the backend)         |
| `TeacherProvider`      | a teacher's courses and gradebooks                     |
| `LanguageProvider`     | English/Bangla toggle (also persisted on the profile)  |

**No demo-data fallbacks.** Every screen renders what the API returned. If the
API is unreachable the home screen shows an offline banner with a Retry button,
rather than silently displaying plausible-looking fake numbers.

**Search and filtering happen server-side** (`?search=`, `?subject=`,
`?bookmarked=1`, …), so a filtered list is never computed from a stale local
copy.

The GPA prediction card on the Performance screen is the one remaining
placeholder — it is the AI feature, and is intentionally not wired to data yet.
The rule-based chat reply lives in `backend/api/chat.py`; swap it for a real LLM
call when you're ready.
