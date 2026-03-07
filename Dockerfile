FROM ubuntu:24.04

# Evitar prompts interactivos
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg=7:4.4.2-0ubuntu0.22.04.1 \
    iproute2=5.15.0-1ubuntu2 \
    fonts-dejavu-core=2.37-2build1 \
    iputils-ping=3:20211215-1 \
    tzdata=2022a-0ubuntu1 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY scripts /app/scripts
RUN chmod +x /app/scripts/*.sh

CMD ["/bin/bash"]
