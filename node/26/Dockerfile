FROM --platform=$TARGETOS/$TARGETARCH node:26-trixie-slim

LABEL author="nikomaru" maintainer="nikomaru@nikomaru.dev"

LABEL org.opencontainers.image.source="https://github.com/morinoparty/fruits"

RUN apt-get update -y \
    && apt-get install -y ca-certificates iproute2 tzdata \
    && rm -rf /var/lib/apt/lists/* \
    && useradd -d /home/container -m container

USER container
ENV USER=container HOME=/home/container
WORKDIR /home/container

COPY ./../entrypoint.sh /entrypoint.sh
# Clear the image's docker-entrypoint.sh ENTRYPOINT; entrypoint.sh runs the egg's STARTUP.
ENTRYPOINT []
CMD [ "/bin/bash", "/entrypoint.sh" ]
