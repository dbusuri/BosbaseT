# Stage 1: Download BosBase source snapshot & compile static linux/amd64 binary
FROM golang:1.27-alpine AS builder
WORKDIR /src

ENV GOTOOLCHAIN=auto
ENV BOSBASE_COMMIT=194a963e25be

# Fetch exact BosBase snapshot directly into ./bosbase (bypasses bosbase-enterprise module-path mismatch)
RUN wget -qO /tmp/bosbase.tar.gz "https://github.com/bosbase/bosbase/archive/${BOSBASE_COMMIT}.tar.gz" \
 && mkdir -p /src/bosbase \
 && tar -xzf /tmp/bosbase.tar.gz --strip-components=1 -C /src/bosbase \
 && rm /tmp/bosbase.tar.gz

COPY go.mod main.go ./
RUN go mod tidy
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o /out/bosbase .

# Stage 2: Minimal runtime image — zero apk wait, zero source code
FROM alpine:3.20
WORKDIR /pb

RUN mkdir -p /pb/pb_data
COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=builder /out/bosbase /pb/bosbase

ENV GOMEMLIMIT=210MiB
ENV GOMAXPROCS=1
ENV WASM_ENABLE=false

EXPOSE 8090

CMD ["sh", "-c", "export SASSPB_POSTGRES_URL=${SASSPB_POSTGRES_URL:-$DATABASE_URL} && /pb/bosbase serve --http=0.0.0.0:${PORT:-8090}"]
