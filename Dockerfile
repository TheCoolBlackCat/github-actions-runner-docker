FROM ubuntu:22.04

ARG RUNNER_VERSION=2.330.0
ARG RUNNER_ARCH=x64

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      jq \
      libicu70 \
      libkrb5-3 \
      zlib1g \
      libssl3 \
      libstdc++6 \
      tar && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /actions-runner

RUN curl -L -o actions-runner.tar.gz https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-${RUNNER_ARCH}-${RUNNER_VERSION}.tar.gz && \
    tar xzf actions-runner.tar.gz && \
    rm actions-runner.tar.gz && \
    ./bin/installdependencies.sh

RUN useradd -m runner && chown -R runner:runner /actions-runner

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV RUNNER_URL="" \
    RUNNER_TOKEN="" \
    RUNNER_NAME="" \
    RUNNER_WORKDIR="_work" \
    RUNNER_LABELS=""

USER runner

ENTRYPOINT ["/entrypoint.sh"]
