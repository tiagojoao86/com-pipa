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

FROM nginx:1.28-alpine
COPY nginx/ /etc/nginx/
COPY --from=build /src/dist/portal/browser /usr/share/nginx/html
COPY --from=pictos /out/ /usr/share/nginx/html/image-bank/
# App web em /app/ (sem os PNGs do banco: na web ele usa os WebP de /image-bank/)
COPY --from=appweb . /usr/share/nginx/html/app/
RUN rm -rf /usr/share/nginx/html/app/assets/assets/image-bank
EXPOSE 80
