FROM ubuntu:24.04

ARG RUNNER_VERSION=2.330.0
ARG RUNNER_ARCH=x64

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      jq \
      gnupg \
      libicu74 \
      libkrb5-3 \
      zlib1g \
      libssl3 \
      libstdc++6 \
      tar && \
    rm -rf /var/lib/apt/lists/*

# Cypress Dependencies
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    libgtk-3-0t64 \
    libgbm-dev \
    libnotify-dev \
    libnss3 \
    libxss1 \
    libasound2t64 \
    libxtst6 \
    xauth \
    xvfb && \
    rm -rf /var/lib/apt/lists/*

# Chrome for Cypress tests
RUN curl -fsSL https://dl-ssl.google.com/linux/linux_signing_key.pub | gpg --dearmor -o /etc/apt/trusted.gpg.d/google-chrome.gpg && \
    echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list && \
    apt-get update && \
    apt-get install -y --no-install-recommends google-chrome-stable && \
    ln -sf /usr/bin/google-chrome-stable /usr/bin/google-chrome && \
    rm -rf /var/lib/apt/lists/*

RUN useradd -m runner

ENV VOLTA_HOME=/home/runner/.volta
ENV PNPM_HOME=/home/runner/.local/share/pnpm
ENV PATH="${PNPM_HOME}:${VOLTA_HOME}/bin:${PATH}"

USER runner

RUN curl -sSf https://get.volta.sh | bash && \
    volta install node@24 && \
    volta install npx@latest && \
    node -v && \
    npm -v

RUN volta install pnpm && \
    pnpm -v

USER root

WORKDIR /actions-runner

RUN curl -L -o actions-runner.tar.gz https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-${RUNNER_ARCH}-${RUNNER_VERSION}.tar.gz && \
    tar xzf actions-runner.tar.gz && \
    rm actions-runner.tar.gz && \
    ./bin/installdependencies.sh

RUN chown -R runner:runner /actions-runner

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV RUNNER_URL="" \
    RUNNER_TOKEN="" \
    RUNNER_NAME="" \
    RUNNER_WORKDIR="_work" \
    RUNNER_LABELS=""

USER runner

ENTRYPOINT ["/entrypoint.sh"]
