
# System dependencies and Node.js 22
ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        gnupg; \
    curl -fsSL https://deb.nodesource.com/setup_22.x -o /tmp/nodesource_setup.sh; \
    bash /tmp/nodesource_setup.sh; \
    apt-get install -y --no-install-recommends nodejs; \
    node --version; \
    npm --version; \
    git --version; \
    rm -f /tmp/nodesource_setup.sh; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/*
