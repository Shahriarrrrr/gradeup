# --- Stage 1: compile the Flutter web app -----------------------------------
# Pinned to the Flutter release that ships Dart 3.5.x, matching the SDK
# constraint in pubspec.yaml (sdk: ^3.5.4).
FROM ghcr.io/cirruslabs/flutter:3.24.5 AS build

WORKDIR /app

# Resolve dependencies first so this layer is cached across source changes.
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .

# Where the app looks for the API. Defaults to a same-origin path, which nginx
# proxies to the backend container; override to point at a hosted API.
ARG API_BASE_URL=/api
RUN flutter build web --release --dart-define=API_BASE_URL=${API_BASE_URL}

# --- Stage 2: serve it --------------------------------------------------------
FROM nginx:1.27-alpine

COPY --from=build /app/build/web /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

# 127.0.0.1, not localhost: localhost resolves to ::1 first and nginx listens on
# IPv4 only, which would fail the check while the site is perfectly healthy.
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -qO- http://127.0.0.1/ >/dev/null || exit 1

CMD ["nginx", "-g", "daemon off;"]
