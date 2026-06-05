ARG NODE_IMAGE=node:24.16.0-slim
ARG BASE_IMAGE=python:3.12.13-slim-bookworm

FROM ${NODE_IMAGE} AS node_bin

FROM ${BASE_IMAGE}

ENV DEBIAN_FRONTEND=noninteractive

SHELL [ "/bin/bash", "-c" ]

COPY --from=node_bin /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
COPY --from=node_bin /usr/local/bin/node /usr/local/bin/node

RUN ln -s /usr/local/bin/node /usr/local/bin/nodejs && \
    ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && \
    ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        sudo \
        bubblewrap \
        ca-certificates \
        openssh-client \
        openssl \
        curl \
        git \
        jq \
        ripgrep \
        sed \
        gawk \
        vim && \
    groupadd --gid 1000 dev && \
    useradd --uid 1000 --gid dev --shell /bin/bash --create-home dev && \
    npm install -g \
        @openai/codex && \
    mkdir -p /workspace && chown -R dev:dev /workspace && \
    mkdir -p /home/dev/.codex && chown -R dev:dev /home/dev/.codex && \
    mkdir -p /home/dev/.ssh && chown -R dev:dev /home/dev/.ssh && \
    mkdir -p /home/dev/.config/gh && chown -R dev:dev /home/dev/.config && \
    echo "dev ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN test "$(python --version)" = "Python 3.12.13" && \
    test "$(python3 --version)" = "Python 3.12.13"

ENV TZ=Asia/Tokyo

WORKDIR /workspace

USER dev
