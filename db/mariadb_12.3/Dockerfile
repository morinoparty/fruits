FROM --platform=$TARGETOS/$TARGETARCH mariadb:12.3-noble

LABEL author="nikomaru" maintainer="nikomaru@nikomaru.dev"

LABEL org.opencontainers.image.source="https://github.com/morinoparty/fruits"

# Wings mounts the root filesystem read-only, so the default socket and pid
# directory cannot be written. Point it at the /tmp tmpfs that Wings mounts on every start.
RUN apt-get update -y \
    && apt-get install -y iproute2 \
    && rm -rf /var/lib/apt/lists/* \
    && rm -rf /run/mysqld \
    && ln -s /tmp /run/mysqld \
    && useradd -d /home/container -m container

USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

COPY ./../entrypoint.sh /entrypoint.sh
# Clear the image's docker-entrypoint.sh ENTRYPOINT; the egg's STARTUP calls it instead.
ENTRYPOINT []
CMD [ "/bin/bash", "/entrypoint.sh" ]
