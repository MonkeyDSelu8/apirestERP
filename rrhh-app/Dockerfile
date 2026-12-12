# rrhh-app: Flutter compilado a web y servido con nginx (apartado 4.8 del enunciado)

# 1) Compilar la web con Flutter
FROM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app
# URL de la API que ve el navegador del usuario (se puede cambiar al construir)
ARG API_BASE_URL=http://localhost:8085/api
COPY . .
RUN flutter pub get && \
    flutter build web --release --dart-define=API_BASE_URL=${API_BASE_URL}

# 2) Servir los ficheros estaticos
FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
