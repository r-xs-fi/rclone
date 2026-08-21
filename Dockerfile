FROM alpine:latest

RUN apk add --no-cache jq rclone \
    && mkdir /data

COPY --chmod=0755 webdav-dynamic-server webdav-auth-proxy /usr/local/bin/

WORKDIR /workspace

ENTRYPOINT ["rclone"]

# run as unprivileged user
USER 1000:1000
