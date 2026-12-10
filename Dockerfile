FROM golang:1.27.0 AS builder
WORKDIR /build
COPY go.mod .
COPY go.sum .
RUN go mod download

# Build
COPY . .
RUN git rev-parse --short HEAD
RUN GIT_COMMIT=$(git rev-parse --short HEAD) && \
    CGO_ENABLED=0 go build -o prometheus-envoy-exporter -ldflags "-X main.GitCommit=${GIT_COMMIT}"

# Pinned (not :latest) so .github/dependabot.yml can bump it.
FROM alpine:3.25
RUN apk update && apk add ca-certificates && rm -rf /var/cache/apk/*
WORKDIR /app
COPY --from=builder /build/prometheus-envoy-exporter /app
EXPOSE 8899
CMD ["/app/prometheus-envoy-exporter"]
