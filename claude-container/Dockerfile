FROM debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git procps \
 && rm -rf /var/lib/apt/lists/* \
 && useradd -m -u 1000 -s /bin/bash claude
USER claude
ENV PATH=/home/claude/.local/bin:$PATH
RUN curl -fsSL https://claude.ai/install.sh | bash && claude --version
ENV CLAUDE_CONFIG_DIR=/claude-config
ENV DISABLE_AUTOUPDATER=1
WORKDIR /work
CMD ["claude"]
