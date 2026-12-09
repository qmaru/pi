FROM golang:alpine AS go

RUN CGO_ENABLED=0 go install github.com/qmaru/zstdexe@latest

FROM cgr.dev/chainguard/wolfi-base AS builder

ARG PI_VERSION=latest
ARG PI_REPO=earendil-works/pi
ARG TARGETARCH

COPY --from=go /go/bin/zstdexe /usr/local/bin/zstdexe

RUN apk add --no-cache curl

RUN case "${TARGETARCH:-amd64}" in \
        amd64) ARCH="x64" ;; \
        arm64) ARCH="arm64" ;; \
        *) echo "Unsupported arch: ${TARGETARCH}" && exit 1 ;; \
    esac \
    && ASSET="pi-linux-${ARCH}.tar.gz" \
    && if [ "${PI_VERSION}" = "latest" ]; then \
        URL="https://github.com/${PI_REPO}/releases/latest/download/${ASSET}"; \
    else \
        URL="https://github.com/${PI_REPO}/releases/download/v${PI_VERSION#v}/${ASSET}"; \
    fi \
    && mkdir -p /opt/pi \
    && curl -fsSL "${URL}" | tar -xzf - --strip-components=1 -C /opt/pi \
    && rm -rf \
        /opt/pi/docs \
        /opt/pi/examples \
        /opt/pi/CHANGELOG.md \
        /opt/pi/README.md \
    && chmod +x /opt/pi/pi \
    && zstdexe /opt/pi/pi

FROM cgr.dev/chainguard/wolfi-base AS runtime

RUN apk add --no-cache bash ca-certificates tzdata curl jq fd ripgrep

WORKDIR /workspace

ENV TZ=UTC \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

COPY --from=builder /opt/pi /opt/pi
COPY prompts/AGENTS.md prompts/README.md ./

RUN mkdir -p /usr/local/bin \
    && ln -sf /opt/pi/pi /usr/local/bin/pi

FROM runtime AS pi

ENTRYPOINT ["pi"]
