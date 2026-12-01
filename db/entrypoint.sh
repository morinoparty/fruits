#!/bin/bash
#
# Shared entrypoint for the database images.
#
# Wings starts the container as its own uid:gid with a read-only root filesystem,
# so only /home/container and the /tmp tmpfs are writable. First-boot setup is
# left to the official images' docker-entrypoint.sh, which the egg's STARTUP calls.

# Default the TZ environment variable to UTC.
TZ=${TZ:-UTC}
export TZ

# Set environment variable that holds the Internal Docker IP
INTERNAL_IP=$(ip route get 1 | awk '{print $(NF-2);exit}')
export INTERNAL_IP

# Switch to the container's working directory
cd /home/container || exit 1

# Convert all of the "{{VARIABLE}}" parts of the command into the expected shell
# variable format of "${VARIABLE}" before evaluating the string and automatically
# replacing the values. Passwords are passed as environment variables rather than
# through STARTUP, so the printed command never contains them.
PARSED=$(echo "${STARTUP}" | sed -e 's/{{/${/g' -e 's/}}/}/g' | eval echo "$(cat -)")

printf "\033[1m\033[33mcontainer@pterodactyl~ \033[0m%s\n" "$PARSED"
# exec keeps the database server as PID 1, so the stop signal Wings sends reaches it.
# shellcheck disable=SC2086
exec env ${PARSED}
