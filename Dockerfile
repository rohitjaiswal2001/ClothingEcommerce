# ---------------------------------------------------------------------------
# Stage 1 — build the Flutter Web bundle
# Pinned Flutter version for reproducible builds.
# ---------------------------------------------------------------------------
FROM ghcr.io/cirruslabs/flutter:3.44.0 AS build

WORKDIR /app

# Resolve dependencies first: this layer is cached until the pubspec changes,
# so code-only edits skip the (slow) pub get on rebuilds.
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# Then copy sources and build the release web bundle.
COPY . .
RUN flutter build web --release

# ---------------------------------------------------------------------------
# Stage 2 — serve the static bundle with a lightweight NGINX image
# Final image contains only nginx + the compiled web assets (~50 MB).
# ---------------------------------------------------------------------------
FROM nginx:1.27-alpine

COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
