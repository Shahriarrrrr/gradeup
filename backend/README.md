# GradeUp Backend

Django + Django REST Framework API for the GradeUp Flutter app.

## Stack

- Django 5.1 + Django REST Framework
- Postgres (in Docker) / SQLite (local dev fallback)
- Gunicorn + WhiteNoise
- django-cors-headers (so the Flutter client can call it cross-origin)

## Run with Docker (recommended)

```bash
cd backend
docker compose up --build
```

This starts Postgres and the API, runs migrations, and seeds demo data. The API
is then available at:

- API root:        http://localhost:8000/api/
- Browsable API:   open any endpoint in a browser
- Django admin:    http://localhost:8000/admin/  (create a user first, see below)

Create an admin user:

```bash
docker compose exec backend python manage.py createsuperuser
```

## Run locally without Docker (SQLite)

```bash
cd backend
python -m venv .venv
# Windows:  .venv\Scripts\activate
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py seed
python manage.py runserver 0.0.0.0:8000
```

## Authentication

Token auth. Everything except `/health/` and `/auth/login/` requires
`Authorization: Token <key>`.

```bash
curl -X POST http://localhost:8000/api/auth/login/ \
  -H 'Content-Type: application/json' \
  -d '{"username": "011213045", "password": "Student@123"}'
# -> {"token": "...", "user": {"role": "student", "name": "Tanvir Hasan", ...}}

curl http://localhost:8000/api/profile/ -H 'Authorization: Token <key>'
```

Students sign in with their **student ID** as the username; faculty and admins
with theirs. See `CREDENTIALS.md` at the repository root for the demo accounts.

`user.role` is `student`, `teacher` or `admin`, and is what the app uses to pick
a home screen.

**Every student-facing endpoint is scoped to the caller.** `/courses/`,
`/assignments/`, `/notifications/` and the rest only ever return the logged-in
student's rows; a request for another student's object 404s. Teacher endpoints
403 for students.

## API endpoints

Base path: `/api`

| Method                     | Path                          | Description                                             |
| -------------------------- | ----------------------------- | ------------------------------------------------------- |
| GET                        | `/health/`                    | Health check (`{"status":"ok"}`) — public               |
| POST                       | `/auth/login/`                | `{username, password}` → `{token, user}` — public       |
| POST                       | `/auth/logout/`               | Invalidates the caller's token                          |
| GET                        | `/auth/me/`                   | The current user and their role                         |
| GET / PUT / PATCH          | `/profile/`                   | Profile, GPA/credits, streaks, rank, notification prefs |
| GET / POST / PATCH / DELETE| `/courses/`                   | The student's **enrolments** (grade + trimester)        |
| GET                        | `/catalog/`                   | Shared course catalogue (`?department=CSE`)             |
| GET                        | `/teacher/courses/`           | Courses the logged-in teacher teaches                   |
| GET                        | `/teacher/courses/{id}/students/` | That course's roster                                |
| PATCH                      | `/teacher/enrollments/{id}/grade/` | Post a grade → notifies the student                |
| GET / POST / PATCH / DELETE| `/assignments/`               | Assignments                                             |
| GET / POST                 | `/moods/`                     | Mood entries                                            |
| GET / POST / DELETE        | `/resources/`                 | Resources — see filters below                           |
| POST                       | `/resources/{id}/bookmark/`   | Toggle bookmark                                         |
| POST                       | `/resources/{id}/download/`   | Toggle downloaded                                       |
| POST                       | `/resources/{id}/open/`       | Stamp "last opened" (feeds Recent + activity)           |
| GET / POST                 | `/achievements/`              | Achievements                                            |
| GET / POST                 | `/schedule/`                  | Weekly class schedule                                   |
| GET / POST                 | `/activities/`                | Recent activity feed (`?limit=`)                        |
| GET / POST                 | `/semesters/`                 | Semester history (drives the GPA trend charts)          |
| GET / PATCH                | `/notifications/`             | Notifications (unread count = badge)                    |
| POST                       | `/notifications/mark-all-read/` | Mark every notification read                          |
| GET                        | `/chat/messages/`             | Chat history                                            |
| POST                       | `/chat/messages/`             | Send `{ "text": "..." }`, get the AI reply              |

`/resources/` accepts `?subject=`, `?search=` (title/description/subject/type),
`?bookmarked=1`, `?downloaded=1` and `?recent=1`.

All list endpoints return plain JSON arrays (no pagination wrapper). JSON keys
use the same camelCase the Flutter models expect (e.g. `currentGPA`, `dueDate`,
`isUser`).

### Side effects worth knowing

- Changing a course grade — by the student or by their teacher — writes an
  `Activity` row and (if the student has `pushNotifications` and `gradeUpdates`
  on) raises a `Notification`.
- Creating an assignment raises a `Notification`; changing its status writes an
  `Activity`.
- Notification preferences on the profile are honoured server-side, so the
  switches in the app's settings sheet actually suppress notifications.

### Data model

`Course` is a shared catalogue entry owned by a `Department` and taught by a
`Teacher`. A student's grade does not live there — it lives on `Enrollment`
(student × course × trimester), which is what the app calls a "course".
Similarly `Resource` is a shared library and `ResourceState` holds one student's
bookmark/download/opened state for it. Everything else (`Assignment`,
`MoodEntry`, `Achievement`, `Activity`, `SemesterRecord`, `Notification`,
`ChatMessage`) hangs off `StudentProfile` directly.

## Seeding

```bash
python manage.py seed --flush
```

Wipes **every** table (including user accounts) and rebuilds 5 departments,
7 faculty, 18 courses, 8 students with their enrolments, grades, assignments,
GPA history, moods and notifications. Deterministic — the same command always
produces the same data. Credentials land in `CREDENTIALS.md`.

### Chat response shape

`POST /api/chat/messages/` with body `{ "text": "How is my GPA?" }` returns:

```json
{
  "userMessage": { "id": 2, "text": "How is my GPA?", "isUser": true,  "timestamp": "..." },
  "aiMessage":   { "id": 3, "text": "Your current GPA is 3.65...",      "isUser": false, "timestamp": "..." }
}
```

The reply logic lives in `api/chat.py` — swap it for a real LLM call when ready.

## Connecting the Flutter app

The Flutter client reads its base URL from a compile-time define
(`lib/core/api_config.dart`), defaulting to `http://localhost:8000/api`.

Override it per platform:

```bash
# Android emulator (host machine is 10.0.2.2)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api

# Physical device on the same LAN
flutter run --dart-define=API_BASE_URL=http://<your-machine-ip>:8000/api

# Web / Windows / iOS simulator (localhost works)
flutter run --dart-define=API_BASE_URL=http://localhost:8000/api
```

When the backend is unreachable the app no longer substitutes demo data — it
shows an "can't reach the server" banner with a Retry button, so a broken
connection can't be mistaken for real (but empty) data.

## Running the whole stack

The repository root has a compose file that runs Postgres, this API and the
Flutter web app behind nginx:

```bash
docker compose up --build      # from the repository root
```

See the root `README.md`.
