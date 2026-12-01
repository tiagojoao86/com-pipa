FROM node:22-alpine AS build
WORKDIR /src
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npx ng build --configuration production

FROM nginx:1.28-alpine
COPY nginx/ /etc/nginx/
COPY --from=build /src/dist/portal/browser /usr/share/nginx/html
EXPOSE 80
