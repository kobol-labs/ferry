# Stage 1: Build binary
FROM rust:alpine AS builder
RUN apk add --no-cache musl-dev cmake
WORKDIR /app
COPY Cargo.toml Cargo.lock ./
COPY src ./src
RUN cargo build --release --locked

# Stage 2: Minimal runtime image (<20MB)
FROM alpine:3.20
RUN apk add --no-cache ca-certificates tzdata && adduser -D -u 10001 ferry
WORKDIR /app
COPY --from=builder /app/target/release/ferry /usr/local/bin/ferry
COPY ferry.example.toml /app/ferry.toml

USER ferry
EXPOSE 4000
ENV FERRY_CONFIG=/app/ferry.toml
ENV FERRY_BIND=0.0.0.0:4000
CMD ["ferry"]
