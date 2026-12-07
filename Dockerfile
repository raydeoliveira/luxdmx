FROM debian:bookworm-slim
ARG LUXDMX_VERSION=0.2.1
ARG LUXDMX_LINUX_SHA256=6ca7c7164051e5b6ebb3b3387d9c8e751baa0af7df0a55dbac5d609d8a37d59e
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl libcurl4 \
    && curl -fsSL "https://github.com/raydeoliveira/luxdmx/releases/download/v${LUXDMX_VERSION}/luxdmx-${LUXDMX_VERSION}-linux-x86_64.tar.gz" -o /tmp/luxdmx.tar.gz \
    && echo "${LUXDMX_LINUX_SHA256}  /tmp/luxdmx.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/luxdmx.tar.gz -C /tmp \
    && install -m 0755 "/tmp/luxdmx-${LUXDMX_VERSION}-linux-x86_64/luxdmx" /usr/local/bin/luxdmx \
    && rm -rf /tmp/luxdmx.tar.gz "/tmp/luxdmx-${LUXDMX_VERSION}-linux-x86_64" /var/lib/apt/lists/*
USER nobody
ENTRYPOINT ["luxdmx", "mcp"]
