FROM ubuntu:24.04

# Evitar prompts interactivos
ENV DEBIAN_FRONTEND=noninteractive

# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    iproute2 \
    fonts-dejavu-core \
    iputils-ping \
    tzdata \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY scripts /app/scripts
RUN chmod +x /app/scripts/*.sh

CMD ["/bin/bash"]
