FROM bosbase/bosbase:latest

ENV GOMEMLIMIT=210MiB
ENV GOMAXPROCS=1
ENV WASM_ENABLE=false

COPY pb_hooks /pb/pb_hooks

CMD ["sh", "-c", "export SASSPB_POSTGRES_URL=${SASSPB_POSTGRES_URL:-$DATABASE_URL} && /pb/bosbase serve --http=0.0.0.0:${PORT:-8090} --hooksDir=/pb/pb_hooks"]
