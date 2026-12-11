FROM debian:trixie-slim AS build
ARG RUST_VERSION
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
    rust_target=x86_64-unknown-linux-gnu
    ;;
arm64)
    rust_target=aarch64-unknown-linux-gnu
    ;;
*)
    echo "unsupported TARGETARCH: ${TARGETARCH}" >&2
    exit 1
    ;;
esac

export RUSTUP_HOME=/out/usr/local/rustup
export CARGO_HOME=/out/usr/local/cargo

curl -fsSL https://sh.rustup.rs -o /tmp/rustup-init.sh
sh /tmp/rustup-init.sh \
    -y \
    --no-modify-path \
    --profile default \
    --default-host "${rust_target}" \
    --default-toolchain "${RUST_VERSION}"

chmod -R a+w "${RUSTUP_HOME}" "${CARGO_HOME}"
EOF

FROM scratch
ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
COPY --from=build /out/ /
