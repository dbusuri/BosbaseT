FROM alpine:3.20
WORKDIR /pb

RUN mkdir -p /pb/pb_data
COPY ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY bosbase /pb/bosbase
RUN chmod +x /pb/bosbase

ENV GOMEMLIMIT=210MiB
ENV GOMAXPROCS=1
ENV WASM_ENABLE=false

EXPOSE 8090

CMD ["sh", "-c", "export SASSPB_POSTGRES_URL=${SASSPB_POSTGRES_URL:-$DATABASE_URL} && /pb/bosbase serve --http=0.0.0.0:${PORT:-8090}"]
