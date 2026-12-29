# syntax=docker/dockerfile:1

ARG HIGRESS_BASE_REGISTRY=higress-registry.cn-hangzhou.cr.aliyuncs.com/higress
ARG HIGRESS_BASE_VERSION=2023-07-20T20-50-43

FROM --platform=$BUILDPLATFORM golang:1.26.10-bookworm AS builder

ARG TARGETARCH
ARG TARGETOS
ARG HIGRESS_REF=v2.2.8

RUN apt-get update \
    && apt-get install --no-install-recommends -y ca-certificates git make \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git init higress \
    && cd higress \
    && git remote add origin https://github.com/higress-group/higress.git \
    && git fetch --depth 1 origin "${HIGRESS_REF}" \
    && git checkout --detach FETCH_HEAD \
    && git submodule update --init --recursive --depth 1 \
    && make build-linux \
      BUILD_WITH_CONTAINER=0 \
      TARGET_OS="${TARGETOS}" \
      TARGET_ARCH="${TARGETARCH}" \
      GOPROXY="https://proxy.golang.org,direct"

FROM ${HIGRESS_BASE_REGISTRY}/base:${HIGRESS_BASE_VERSION}-${TARGETARCH}

ARG TARGETARCH
ARG HIGRESS_REF=v2.2.8

LABEL org.opencontainers.image.source="https://github.com/higress-group/higress" \
      org.opencontainers.image.version="${HIGRESS_REF}" \
      org.opencontainers.image.title="Higress controller"

COPY --from=builder /src/higress/out/linux_${TARGETARCH}/higress /usr/local/bin/higress

USER 1337:1337
ENTRYPOINT ["/usr/local/bin/higress"]
