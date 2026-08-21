# Dynamic WebDAV server

`webdav-dynamic-server` starts an rclone WebDAV server on port 80 with
per-user authentication and storage roots. It is included in the image as an
optional entrypoint; the image's default entrypoint remains `rclone`.

## Data layout

Each user needs a directory and a plaintext password file under `/data`:

```text
/data/
|-- alice.password
`-- alice/
    `-- document.txt
```

The password file contains the password for the corresponding user. A final
newline in the file is ignored, so it can be created with `printf`:

```sh
mkdir -p data/alice
printf '%s\n' 'change-me' > data/alice.password
```

When `alice` authenticates successfully, rclone serves `/data/alice/` as the
root of her WebDAV share. Authentication fails if the directory or password
file does not exist, or if the supplied password does not match.

Usernames may contain ASCII letters, digits, `.`, `_`, and `-`. Empty
usernames, `.` and `..` are rejected to prevent paths from escaping `/data`.

## Authentication flow

For an uncached username and password combination, rclone invokes the auth
proxy as a subprocess. The proxy receives credentials as JSON on standard
input and returns the authenticated user's local backend as JSON on standard
output.

```mermaid
sequenceDiagram
    participant Client as WebDAV client
    participant Rclone as rclone WebDAV server
    participant Proxy as webdav-auth-proxy
    participant Data as /data filesystem

    Client->>Rclone: Request with HTTP Basic credentials
    Rclone->>Proxy: {"user":"alice","pass":"..."} on stdin
    Proxy->>Data: Check alice.password and alice/
    alt Credentials and directory are valid
        Data-->>Proxy: Password and directory match
        Proxy-->>Rclone: {"type":"local","_root":"/data/alice"}
        Rclone->>Data: Access files below /data/alice/
        Data-->>Rclone: File operation result
        Rclone-->>Client: WebDAV response
    else Authentication fails
        Data-->>Proxy: Missing or mismatched data
        Proxy--xRclone: Exit with non-zero status
        Rclone-->>Client: 401 Unauthorized
    end
```

## Build and run

Build the image:

```sh
docker build -t ghcr.io/r-xs-fi/rclone .
```

Start the dynamic server by replacing the default entrypoint:

```sh
docker run --rm \
  --entrypoint webdav-dynamic-server \
  -p 80:80 \
  -v "$PWD/data:/data" \
  ghcr.io/r-xs-fi/rclone
```

Connect with a WebDAV client using the credentials from the password file. For
example, to list the share with rclone:

```sh
rclone lsf \
  --webdav-url http://localhost/ \
  --webdav-user alice \
  --webdav-pass "$(rclone obscure 'change-me')" \
  :webdav:
```

## Additional options

Arguments given after the image name are passed to `rclone serve webdav`.
This can be used to configure logging, VFS caching, TLS, or other WebDAV
server options:

```sh
docker run --rm \
  --entrypoint webdav-dynamic-server \
  -p 80:80 \
  -v "$PWD/data:/data" \
  ghcr.io/r-xs-fi/rclone \
  --read-only \
  --log-level INFO
```

The script always configures `--addr :80` and the included authentication
proxy. Do not provide a remote path: the proxy creates a local backend rooted
at the authenticated user's directory.

## Security

Password files contain plaintext credentials. Restrict their host permissions
and ensure only trusted administrators can modify `/data` outside the users'
WebDAV shares.

The server uses unencrypted HTTP by default. Terminate TLS in a trusted reverse
proxy or pass rclone's `--cert` and `--key` options when exposing it outside a
trusted network.
