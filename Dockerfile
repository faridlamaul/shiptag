# Base images are pinned by digest; Dependabot keeps tag and digest current.
FROM golang:1.27-alpine@sha256:f2c872bcee949b7be9c490efd02b48a8a2fbf947cdf533f1c58525ec9d8170fd AS builder
ARG VERSION=dev
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w -X main.version=${VERSION}" -o /shiptag ./cmd/shiptag

# Runs as root on purpose: GitHub Docker actions require it to access the
# workspace, and CI job images write outputs into root-owned clone directories.
FROM alpine:3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc
RUN apk add --no-cache git ca-certificates \
    && git config --system --add safe.directory '*'
COPY --from=builder /shiptag /usr/local/bin/shiptag
ENTRYPOINT ["shiptag"]
