FROM docker:cli AS docker-cli
FROM node:26-slim AS node
FROM ubuntu:26.04

COPY --from=docker-cli /usr/local/bin/docker /usr/local/bin/docker
RUN docker --version

ENV DEBIAN_FRONTEND=noninteractive
ENV PATH="/usr/local/bin:/usr/bin:/bin"
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        curl \
        git \
        jq \
        kitty-terminfo \
        libatomic1 \
        libstdc++6 \
        ncurses-term \
        openssh-client \
        openssl \
        python3 \
        python3-pip \
    && rm -rf /var/lib/apt/lists/*

COPY --from=node /usr/local/bin/node /usr/bin/node
RUN ln -s node /usr/bin/nodejs \
    && node --version

# Install Mike Farah's yq from its official GitHub releases.
RUN yq_arch="$(dpkg --print-architecture)" \
    && case "$yq_arch" in \
        armhf) yq_arch=arm ;; \
        ppc64el) yq_arch=ppc64le ;; \
    esac \
    && curl -fsSL "https://github.com/mikefarah/yq/releases/latest/download/yq_linux_${yq_arch}" \
        -o /usr/local/bin/yq \
    && chmod 755 /usr/local/bin/yq \
    && yq --version

# Install the latest Helm 4 release using the official, checksum-verifying installer.
RUN curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4 \
        -o /tmp/get-helm-4 \
    && bash /tmp/get-helm-4 --no-sudo \
    && rm /tmp/get-helm-4 \
    && helm version --short

# Install gh from GitHub's official apt repo so the CLI stays up to date
# (Ubuntu's bundled package can lag well behind upstream).
RUN mkdir -p -m 755 /etc/apt/keyrings \
    && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
        -o /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
        > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends gh \
    && rm -rf /var/lib/apt/lists/*

RUN curl -LsSf https://astral.sh/uv/install.sh | env UV_INSTALL_DIR=/usr/local/bin sh

RUN set -e; \
    versions="3.11 3.12 3.13 3.14 3.15"; \
    UV_PYTHON_INSTALL_DIR=/opt/uv-python UV_PYTHON_BIN_DIR=/usr/local/bin \
        uv python install --no-cache $versions; \
    for version in $versions; do \
        "python$version" --version; \
    done

RUN UV_TOOL_DIR=/opt/uv-tools UV_TOOL_BIN_DIR=/usr/local/bin /usr/local/bin/uv tool install ruff \
    && ruff --version

RUN curl -fsSL https://chatgpt.com/codex/install.sh \
    | env CODEX_INSTALL_DIR=/usr/local/bin CODEX_HOME=/opt/codex CODEX_NON_INTERACTIVE=1 sh \
    && codex --version

# ntfy.sh notification hooks. The topic is provided at *runtime* via the
# CODEX_NTFY_TOPIC environment variable (see the codex-container wrapper),
# so the image itself stays generic and shareable. When the variable is empty,
# both scripts are a no-op.
RUN mkdir -p /usr/local/bin/codex-hooks \
    && printf '%s\n' \
        '#!/usr/bin/env bash' \
        '[ -z "${CODEX_NTFY_TOPIC:-}" ] && exit 0' \
        'curl --max-time 5 -fsS -d "Codex is waiting for me" "https://ntfy.sh/${CODEX_NTFY_TOPIC}" >/dev/null' \
        > /usr/local/bin/codex-hooks/notify-waiting.sh \
    && printf '%s\n' \
        '#!/usr/bin/env bash' \
        '[ -z "${CODEX_NTFY_TOPIC:-}" ] && exit 0' \
        'curl --max-time 5 -fsS -d "Codex is done" "https://ntfy.sh/${CODEX_NTFY_TOPIC}" >/dev/null' \
        > /usr/local/bin/codex-hooks/notify-done.sh \
    && chmod +x /usr/local/bin/codex-hooks/notify-waiting.sh /usr/local/bin/codex-hooks/notify-done.sh

WORKDIR /workspace
CMD ["bash"]
