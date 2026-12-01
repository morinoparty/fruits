FROM --platform=$TARGETOS/$TARGETARCH valkey/valkey:9-trixie

LABEL author="nikomaru" maintainer="nikomaru@nikomaru.dev"

LABEL org.opencontainers.image.source="https://github.com/morinoparty/fruits"

RUN apt-get update -y \
    && apt-get install -y iproute2 \
    && rm -rf /var/lib/apt/lists/* \
    && useradd -d /home/container -m container

COPY ./valkey_9/fruits-valkey /usr/local/bin/fruits-valkey

USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

COPY ./../entrypoint.sh /entrypoint.sh
# Clear the image's docker-entrypoint.sh ENTRYPOINT; the egg's STARTUP runs fruits-valkey.
ENTRYPOINT []
CMD [ "/bin/bash", "/entrypoint.sh" ]
