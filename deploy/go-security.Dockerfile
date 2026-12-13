# Build-only Go image with the same base and OS upgrades as Caddy and PostgreSQL.
FROM golang:1.26.12-alpine3.24
RUN apk upgrade --no-cache
