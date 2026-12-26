# syntax=docker/dockerfile:1
# check=skip=InvalidDefaultArgInFrom
ARG UPSTREAM_IMAGE
ARG UPSTREAM_TAG_SHA

FROM ${UPSTREAM_IMAGE}:${UPSTREAM_TAG_SHA}
EXPOSE 8096
ARG IMAGE_STATS
ENV IMAGE_STATS=${IMAGE_STATS} WEBUI_PORTS="8096/tcp" MALLOC_TRIM_THRESHOLD_=131072

ARG DEBIAN_FRONTEND="noninteractive"
# install jellyfin
ARG VERSION
RUN apt update && \
    apt install -y --no-install-recommends --no-install-suggests \
        gnupg && \
    curl -fsSL "https://repo.jellyfin.org/ubuntu/jellyfin_team.gpg.key" | gpg --dearmor -o /etc/apt/keyrings/jellyfin_team.gpg && \
    echo "deb [arch=arm64 signed-by=/etc/apt/keyrings/jellyfin_team.gpg] https://repo.jellyfin.org/ubuntu resolute main" | tee /etc/apt/sources.list.d/jellyfin.list && \
    echo "deb [arch=arm64 signed-by=/etc/apt/keyrings/jellyfin_team.gpg] https://repo.jellyfin.org/ubuntu resolute unstable" | tee -a /etc/apt/sources.list.d/jellyfin.list && \
    apt update && \
    apt install -y --no-install-recommends --no-install-suggests \
        libjemalloc2 && \
    mkdir -p /usr/lib/jellyfin && ln -s /usr/lib/aarch64-linux-gnu/libjemalloc.so.2 /usr/lib/jellyfin/libjemalloc.so.2 && \
    apt install -y --no-install-recommends --no-install-suggests \
        jellyfin-server=${VERSION}+ubu2604 \
        jellyfin-web=${VERSION}+ubu2604 \
        jellyfin-ffmpeg8 && \
# clean up
    apt purge -y gnupg && \
    apt autoremove -y && \
    apt clean && \
    rm -rf /tmp/* /var/lib/apt/lists/* /var/tmp/*

ENV LD_PRELOAD="/usr/lib/jellyfin/libjemalloc.so.2"

COPY root/ /
RUN find /etc/s6-overlay/s6-rc.d -name "run*" -execdir chmod +x {} +
