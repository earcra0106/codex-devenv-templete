ARG BASE_IMAGE=ubuntu:24.04
FROM ${BASE_IMAGE}

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash-completion \
    ca-certificates \
    curl \
    git \
    gnupg \
    iproute2 \
    jq \
    less \
    locales \
    openssh-client \
    rsync \
    sudo \
    tree \
    unzip \
    vim \
    zip \
    && locale-gen en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

RUN existing_user="$(getent passwd "${USER_UID}" | cut -d: -f1 || true)" \
    && if [ -n "$existing_user" ] && [ "$existing_user" != "$USERNAME" ]; then \
      userdel -r "$existing_user" 2>/dev/null || userdel "$existing_user"; \
    fi \
    && if getent group "${USER_GID}" >/dev/null; then \
      group_name="$(getent group "${USER_GID}" | cut -d: -f1)"; \
    else \
      groupadd --gid "${USER_GID}" "${USERNAME}"; \
      group_name="${USERNAME}"; \
    fi \
    && if ! id -u "${USERNAME}" >/dev/null 2>&1; then \
      useradd --uid "${USER_UID}" --gid "${USER_GID}" -m -s /bin/bash "${USERNAME}"; \
    fi \
    && usermod -aG sudo "${USERNAME}" \
    && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}" \
    && chmod 0440 "/etc/sudoers.d/${USERNAME}" \
    && mkdir -p /workspaces \
    && chown -R "${USERNAME}:${group_name}" /workspaces

RUN echo 'alias ll="ls -al"' >> "/home/${USERNAME}/.bashrc" \
    && echo "PS1='\\[\\e[1;35m\\]\\u@\\h\\[\\e[0m\\]:\\[\\e[1;34m\\]\\w\\[\\e[0m\\]\\$ '" >> "/home/${USERNAME}/.bashrc"

ENV PATH="/home/${USERNAME}/.local/bin:/home/${USERNAME}/.codex/bin:${PATH}"

RUN su "${USERNAME}" -c 'curl -fsSL https://chatgpt.com/codex/install.sh | sh'

WORKDIR /workspaces
