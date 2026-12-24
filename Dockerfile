# Stage 1: Compile BosBase + eSuuq FCM push hooks (source is NOT kept in final image)
FROM golang:1.27-alpine AS builder
WORKDIR /src

ENV GOTOOLCHAIN=auto
RUN apk add --no-cache ca-certificates

COPY go.mod main.go ./
RUN go get github.com/bosbase/bosbase@latest && go mod tidy
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/bosbase .

# Stage 2: Minimal runtime image matching your existing AletCloud BosBase setup
FROM alpine:3.20
WORKDIR /pb

RUN apk add --no-cache ca-certificates tzdata && mkdir -p /pb/pb_data
COPY --from=builder /out/bosbase /pb/bosbase

ENV GOMEMLIMIT=210MiB
ENV GOMAXPROCS=1
ENV WASM_ENABLE=false

EXPOSE 8090

CMD ["sh", "-c", "export SASSPB_POSTGRES_URL=${SASSPB_POSTGRES_URL:-$DATABASE_URL} && /pb/bosbase serve --http=0.0.0.0:${PORT:-8090}"]
