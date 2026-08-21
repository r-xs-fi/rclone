Container image for rclone - syncs your files to cloud storage.

## Usage

### Copy files

```shell
docker run --rm -it --volume="$(pwd)":/workspace ghcr.io/r-xs-fi/rclone copy ...
```
### Run our custom webdav-dynamic-server

```shell
docker run --rm -it --volume=$(pwd):/data --publish=80:80 --entrypoint=webdav-dynamic-server ghcr.io/r-xs-fi/rclone 
```

Tips:

- see documentation under docs/


## Supported platforms


| OS    | Architecture  | Supported | Example hardware |
|-------|---------------|-----------|-------------|
| Linux | amd64 | ✅       | Regular PCs (also known as x64-64) |
| Linux | arm64 | ✅       | Raspberry Pi with 64-bit OS, other single-board computers, Apple M1 etc. |
| Linux | arm/v7 | ✅       | Raspberry Pi with 32-bit OS, older phones |
| Linux | riscv64 | ✅       | More exotic hardware |

## How does this software get to me?

```mermaid
flowchart TD
    subgraph "Origin"
        sourcerepo["Original source repo"]
    end
    subgraph "Alpine infrastructure"
        Alpine_build[Alpine build machine]
        Alpine_package[Alpine package registry: rclone 🔗]

        click Alpine_package "https://pkgs.alpinelinux.org/package/edge/community/x86/rclone"
    end
    subgraph "Packaging build"
        rxsfi_build["r.xs.fi build (GitHub Actions)"]
    end
    subgraph "Container Registry"
        r_xs_fi_package_registry[ghcr.io/r-xs-fi/rclone 🔗]

        click r_xs_fi_package_registry "https://ghcr.io/r-xs-fi/rclone"
    end
    subgraph "user"
        docker_run[$ docker run ...]
    end
    sourcerepo -- downloads --> Alpine_build -- stores --> Alpine_package
    Alpine_package -- download --> rxsfi_build
    rxsfi_build -- push --> r_xs_fi_package_registry
    r_xs_fi_package_registry -- pull --> docker_run[$ docker run ...]

```
