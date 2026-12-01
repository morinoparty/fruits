FROM --platform=$TARGETOS/$TARGETARCH postgres:19-trixie

LABEL author="nikomaru" maintainer="nikomaru@nikomaru.dev"

LABEL org.opencontainers.image.source="https://github.com/morinoparty/fruits"

# Wings mounts the root filesystem read-only, so the default socket directory
# cannot be written. Point it at the /tmp tmpfs that Wings mounts on every start.
RUN apt-get update -y \
    && apt-get install -y iproute2 \
    && rm -rf /var/lib/apt/lists/* \
    && rm -rf /var/run/postgresql \
    && ln -s /tmp /var/run/postgresql \
    && useradd -d /home/container -m container

# Keep the cluster in the server's directory. The image's VOLUME is recreated
# with the container, so anything left there would be lost.
ENV PGDATA=/home/container/postgres_db

USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

COPY ./../entrypoint.sh /entrypoint.sh
# Clear the image's docker-entrypoint.sh ENTRYPOINT; the egg's STARTUP calls it instead.
ENTRYPOINT []
CMD [ "/bin/bash", "/entrypoint.sh" ]
