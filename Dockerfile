FROM debian:bookworm-slim AS runtime

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --uid 1000 --user-group --create-home ducter

FROM runtime AS download

ARG DUCTER_VERSION
ARG TARGETARCH

RUN apt-get update && apt-get install -y --no-install-recommends curl

RUN set -eu; \
    case "$TARGETARCH" in \
        amd64) upstream_arch=x64 ;; \
        arm64) upstream_arch=arm64 ;; \
        *) echo "Unsupported Ducter architecture: $TARGETARCH" >&2; exit 1 ;; \
    esac; \
    printf '%s\n' "$DUCTER_VERSION" | grep -Eq '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'; \
    name="ducter-${DUCTER_VERSION}-linux-${upstream_arch}"; \
    archive="${name}.tar.gz"; \
    release="https://github.com/wey-gu/ducter/releases/download/v${DUCTER_VERSION}"; \
    cd /tmp; \
    curl -fsSL --retry 3 --connect-timeout 30 -o "$archive" "$release/$archive"; \
    curl -fsSL --retry 3 --connect-timeout 30 -o SHA256SUMS.txt "$release/SHA256SUMS.txt"; \
    awk -v archive="$archive" '$2 == archive {print; matches++} END {exit matches != 1}' SHA256SUMS.txt > selected.sha256; \
    sha256sum --strict -c selected.sha256; \
    tar -xzf "$archive" "${name}/ducter"; \
    test -f "${name}/ducter"; \
    test ! -L "${name}/ducter"; \
    test -x "${name}/ducter"; \
    install -m 0755 "${name}/ducter" /usr/local/bin/ducter

FROM runtime

ARG DUCTER_VERSION
LABEL org.opencontainers.image.title="Ducter" \
      org.opencontainers.image.source="https://github.com/dockers-x/ducter" \
      org.opencontainers.image.url="https://github.com/wey-gu/ducter" \
      org.opencontainers.image.licenses="Apache-2.0" \
      org.opencontainers.image.version="${DUCTER_VERSION}"

COPY --from=download /usr/local/bin/ducter /usr/local/bin/ducter
COPY --chmod=0755 start-ducter.sh /usr/local/bin/start-ducter
COPY LICENSE /usr/share/licenses/ducter/LICENSE

ENV HOME=/home/ducter DUCTER_PORT=8080 DUCTER_HOST=0.0.0.0
USER 1000:1000
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/start-ducter"]
