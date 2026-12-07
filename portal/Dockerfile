FROM node:22-alpine AS build
WORKDIR /src
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npx ng build --configuration production

# Banco de imagens do app: 1024px PNG -> 384px WebP (bem menor para a web)
FROM alpine:3.22 AS pictos
RUN apk add --no-cache libwebp-tools
COPY --from=imagebank . /in/
RUN mkdir /out && for f in /in/*.png; do \
      cwebp -quiet -q 80 -resize 384 0 "$f" -o "/out/$(basename "${f%.png}").webp"; \
    done

# App Flutter compilado para web (aberto dentro do portal em /app/).
# Flutter na versão exata do projeto (não há imagem pronta da 3.44.1)
FROM debian:bookworm-slim AS flutter
RUN apt-get update && apt-get install -y --no-install-recommends \
      git curl unzip xz-utils ca-certificates \
    && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch 3.44.1 https://github.com/flutter/flutter.git /opt/flutter
ENV PATH=/opt/flutter/bin:$PATH
RUN flutter config --no-analytics --no-cli-animations && flutter precache --web

FROM flutter AS appweb
WORKDIR /app
COPY --from=app pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY --from=app . .
# Segredos do app não podem entrar aqui (app/.dockerignore)
RUN test ! -e .dart_defines.json
RUN ./tool/build_web.sh

FROM nginx:1.28-alpine
COPY nginx/ /etc/nginx/
COPY --from=build /src/dist/portal/browser /usr/share/nginx/html
COPY --from=pictos /out/ /usr/share/nginx/html/image-bank/
# App web em /app/ (sem os PNGs do banco: na web ele usa os WebP de /image-bank/)
COPY --from=appweb /app/build/web/ /usr/share/nginx/html/app/
RUN rm -rf /usr/share/nginx/html/app/assets/assets/image-bank
EXPOSE 80
