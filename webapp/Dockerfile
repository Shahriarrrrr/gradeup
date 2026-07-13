# --- Stage 1: build the React app -------------------------------------------
FROM node:20-alpine AS build

WORKDIR /app

# Install dependencies first so this layer survives source-only changes.
COPY package.json package-lock.json* ./
RUN npm ci --no-audit --no-fund 2>/dev/null || npm install --no-audit --no-fund

COPY . .

# Where the app looks for the API. The default is a same-origin path that nginx
# proxies to the backend container; override to point at a hosted API.
ARG VITE_API_BASE_URL=/api
ENV VITE_API_BASE_URL=${VITE_API_BASE_URL}
RUN npm run build

# --- Stage 2: serve it --------------------------------------------------------
FROM nginx:1.27-alpine

COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

# 127.0.0.1, not localhost: localhost resolves to ::1 first and nginx listens on
# IPv4 only, which would fail the check while the site is perfectly healthy.
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -qO- http://127.0.0.1/ >/dev/null || exit 1

CMD ["nginx", "-g", "daemon off;"]
