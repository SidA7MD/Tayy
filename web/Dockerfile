# The admin, built and served by Caddy, which also sends /v1 to the API and gets HTTPS certificates by itself.
# Built from the repository root: docker build -f web/Dockerfile -t thiyabi-web .

FROM node:24-alpine AS build
WORKDIR /src
COPY docs/openapi.yaml docs/openapi.yaml
COPY web/package.json web/package-lock.json web/
RUN cd web && npm ci
COPY web/ web/
RUN cd web && npm run gen && npm run build

FROM caddy:2
COPY --from=build /src/web/dist /srv/admin
COPY infra/Caddyfile /etc/caddy/Caddyfile
