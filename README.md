# Build the Higress Docker image from source

This repository builds the Higress controller binary from the pinned
[`higress-group/higress`](https://github.com/higress-group/higress) source
tree and packages it with Higress's official runtime base image.

## Build locally

Docker Buildx is required for both amd64 and arm64 builds:

```bash
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  --build-arg HIGRESS_REF=v2.2.8 \
  --tag ghcr.io/zzg890/higress:v2.2.8 \
  .
```

To load a single-platform image into the local Docker daemon, build for the
current platform:

```bash
docker build \
  --build-arg HIGRESS_REF=v2.2.8 \
  --tag higress:v2.2.8 \
  .
```

`HIGRESS_REF` accepts an upstream Higress branch, tag, or commit.

## GitHub Actions

The `Build Higress image` workflow builds for `linux/amd64` and `linux/arm64`,
then publishes both architectures to
`ghcr.io/zzg890/higress`. It runs when the build files change on `main` and can
also be started manually with a different Higress ref.