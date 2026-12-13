FROM bosbase/bosbase:latest

ENV GOMEMLIMIT=210MiB
ENV GOMAXPROCS=1
ENV WASM_ENABLE=false

CMD ["sh", "-c", "export SASSPB_POSTGRES_URL=${SASSPB_POSTGRES_URL:-$DATABASE_URL} && if [ -n \"$ADMIN_EMAIL\" ] && [ -n \"$ADMIN_PASSWORD\" ]; then /pb/bosbase superuser upsert \"$ADMIN_EMAIL\" \"$ADMIN_PASSWORD\"; fi && /pb/bosbase serve --http=0.0.0.0:${PORT:-8090}"]