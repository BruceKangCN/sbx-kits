FROM debian:trixie-slim AS build
ARG NODE_VERSION
ARG PNPM_VERSION
ARG TARGETARCH

RUN <<EOF
apt-get update
apt-get install -y --no-install-recommends ca-certificates curl
rm -rf /var/lib/apt/lists/*
EOF

RUN <<EOF
set -eux

case "${TARGETARCH}" in
amd64)
    node_arch=x64
    ;;
arm64)
    node_arch=arm64
    ;;
*)
    echo "unsupported TARGETARCH: ${TARGETARCH}" >&2
    exit 1
    ;;
esac

node="node-v${NODE_VERSION}-linux-${node_arch}"
curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/${node}.tar.gz" \
    -o /tmp/node.tar.gz

mkdir -p /out/usr/local
tar -C /out/usr/local --strip-components=1 -xzf /tmp/node.tar.gz

export PATH="/out/usr/local/bin:${PATH}"
npm install -g "pnpm@${PNPM_VERSION}" --prefix /out/usr/local
EOF

FROM scratch
COPY --from=build /out/ /
