FROM debian:slim AS build
ARG GO_VERSION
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
    goarch=amd64
    ;;
arm64)
    goarch=arm64
    ;;
*)
    echo "unsupported TARGETARCH: ${TARGETARCH}" >&2
    exit 1
    ;;
esac

curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-${goarch}.tar.gz" -o /tmp/go.tar.gz
mkdir -p /out/usr/local/bin
tar -C /out/usr/local -xzf /tmp/go.tar.gz

ln -s /usr/local/go/bin/go /out/usr/local/bin/go
ln -s /usr/local/go/bin/gofmt /out/usr/local/bin/gofmt
EOF

FROM scratch
COPY --from=build /out/ /
