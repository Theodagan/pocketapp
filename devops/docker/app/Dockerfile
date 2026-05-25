FROM oven/bun:1.3.10-alpine AS build

WORKDIR /app

COPY frontend/package.json frontend/bun.lock ./
RUN bun install --frozen-lockfile

COPY frontend/. .
RUN bun run build

FROM nginx:1.27-alpine

COPY --from=build /app/dist/angular-pocketbase-template/browser /usr/share/nginx/html
COPY devops/docker/app/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
