FROM ubuntu:24.04

ARG VERSION
ARG TARGETARCH

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    gosu \
    openssh-client \
    && rm -rf /var/lib/apt/lists/*

RUN test -n "${VERSION}" || (echo "VERSION build-arg is required" && exit 1) \
    && case "${TARGETARCH}" in \
      amd64) ORCA_ARCH="x64" ;; \
      arm64) ORCA_ARCH="arm64" ;; \
      *) echo "Unsupported architecture: ${TARGETARCH}" && exit 1 ;; \
    esac \
    && mkdir -p /opt/orca \
    && curl -fsSL "https://github.com/stablyai/orca/releases/download/${VERSION}/orca-server-linux-${ORCA_ARCH}.tar.gz" \
       | tar -xz -C /opt/orca --strip-components=1 \
    && ln -sf /opt/orca/bin/orca-ide /usr/local/bin/orca-ide \
    && ln -sf /opt/orca/bin/orca-ide /usr/local/bin/orca

RUN mkdir -p /home/ubuntu/.orca /home/ubuntu/.config /workspace \
    && chown -R ubuntu:ubuntu /home/ubuntu /workspace

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENV HOME=/home/ubuntu
WORKDIR /workspace

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["serve"]
