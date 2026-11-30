# Self-hosted GitHub Actions runner on Ubuntu 24.04
FROM ubuntu:24.04

ARG RUNNER_VERSION=latest
ARG TARGETARCH
ENV DEBIAN_FRONTEND=noninteractive

# Base tools most workflows expect (add your own build tools here)
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl jq git sudo unzip zip tar gzip \
        build-essential python3 python3-pip openssh-client \
    && rm -rf /var/lib/apt/lists/*

# Non-root user: config.sh refuses to run as root
RUN useradd -m -s /bin/bash runner \
    && echo "runner ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/runner

WORKDIR /home/runner/actions-runner

# Download the runner (latest release unless RUNNER_VERSION is pinned, e.g. 2.321.0)
RUN set -eux; \
    case "${TARGETARCH:-amd64}" in amd64) ARCH=x64 ;; arm64) ARCH=arm64 ;; *) echo "unsupported arch ${TARGETARCH}"; exit 1 ;; esac; \
    if [ "$RUNNER_VERSION" = "latest" ]; then \
        RUNNER_VERSION=$(curl -fsSL https://api.github.com/repos/actions/runner/releases/latest | jq -r .tag_name | sed 's/^v//'); \
    fi; \
    echo "$RUNNER_VERSION" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || { echo "Could not resolve runner version; pass --build-arg RUNNER_VERSION=x.y.z"; exit 1; }; \
    curl -fsSL -o runner.tar.gz \
        "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/actions-runner-linux-${ARCH}-${RUNNER_VERSION}.tar.gz"; \
    tar xzf runner.tar.gz && rm runner.tar.gz; \
    ./bin/installdependencies.sh; \
    rm -rf /var/lib/apt/lists/*; \
    chown -R runner:runner /home/runner

COPY entrypoint.sh /entrypoint.sh
COPY register-runner.sh /usr/local/bin/register-runner
# Strip Windows line endings in case a file was saved with CRLF
RUN sed -i 's/\r$//' /entrypoint.sh /usr/local/bin/register-runner \
    && chmod +x /entrypoint.sh /usr/local/bin/register-runner

USER runner
ENTRYPOINT ["/entrypoint.sh"]
