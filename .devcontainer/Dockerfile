# Use the official Node.js image as the source of the Node.js toolchain.
FROM node:22-bookworm-slim AS node-runtime

# Keep the .NET SDK as the primary development environment.
FROM mcr.microsoft.com/dotnet/sdk:11.0.101

# Copy Node.js, npm, and npx from the official Node.js distribution.
COPY --from=node-runtime /usr/local/ /usr/local/

ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        git; \
    dotnet --version; \
    node --version; \
    npm --version; \
    npx --version; \
    git --version; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /workspaces/Vsc
