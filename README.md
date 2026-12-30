# fruits

Java container images for Minecraft servers on [Pelican](https://pelican.dev/) (and Pterodactyl), plus Paper and Velocity eggs tuned for them. Each image runs the standard Pelican `entrypoint.sh`, expanding the panel's `STARTUP` variable, so any egg expecting a Java image can use them.

It also provides PostgreSQL, MariaDB and Valkey images with eggs, for the databases those servers' plugins use. See [Database images](#database-images).

A Node.js image and egg run prebuilt applications such as Discord bots. See [Node.js image](#nodejs-image).

Guides for using the eggs, in Japanese, are at **https://fruits.plugin.morino.party/** (source in `docs/`).

## Images

Published to GitHub Container Registry, `linux/amd64` only. Rebuilt monthly and on every push to `java/`.

| Image | JDK | Base |
|-------|-----|------|
| `ghcr.io/morinoparty/fruits:java_25-temurin` | Eclipse Temurin 25.0.5.1+2 | `ubuntu:26.04` + Adoptium tarball |
| `ghcr.io/morinoparty/fruits:java_25-azul_zulu` | Azul Zulu 25.38.201 (JDK 25.0.5.1) | `ubuntu:26.04` + Azul tarball |
| `ghcr.io/morinoparty/fruits:java_25-graalvm_jdk` | GraalVM Community 25.0.5.0.3 | `ubuntu:26.04` + upstream tarball |
| `ghcr.io/morinoparty/fruits:java_27-temurin` | Eclipse Temurin 27.0.1.1+4 | `ubuntu:26.04` + Adoptium tarball |
| `ghcr.io/morinoparty/fruits:java_27-azul_zulu` | Azul Zulu 27.30.201 (JDK 27.0.1.1) | `ubuntu:26.04` + Azul tarball |

Every image installs its JDK from the vendor tarball, pinned by URL and SHA-256 in its `Dockerfile`, so a JDK update means editing that file. The tarballs are used because, when [CVE-2026-114938](https://app.opencve.io/cve/CVE-2026-114938) (Java4Shell) was fixed in 25.0.5.1 and 27.0.1.1, the `eclipse-temurin` and `azul/zulu-openjdk` Docker images had not caught up yet. Monthly rebuilds still pick up Ubuntu package updates.

The Temurin and Zulu images include the CVE-2026-114938 fix. The GraalVM image does **not**: no GraalVM Community build with the fix had been released, so it stays on the newest available build until one is.

Java 27 is a non-LTS release supported until Java 28 ships in March 2027. Java 25 is the LTS line.

## Paper egg

`eggs/paper/egg-fruits-paper.yaml` is a Pelican egg for [Paper](https://papermc.io/), derived from the [pelican-eggs](https://github.com/pelican-eggs/minecraft) egg. It offers the Temurin and Azul Zulu images for Java 25 and Java 27; GraalVM can still be used by editing a server's image.

### Import

In the panel: **Admin → Eggs → Import Egg → From URL**:

```
https://raw.githubusercontent.com/morinoparty/fruits/refs/heads/main/eggs/paper/egg-fruits-paper.yaml
```

That URL is also the egg's `update_url`, so **Update Egg** in the panel pulls changes from this repository.

### Startup commands

| Startup command | Notes |
|-----------------|-------|
| `Default` | [Aikar's flags](https://docs.papermc.io/paper/aikars-flags/) (G1GC). |
| `Generational ZGC` | Sub-millisecond pauses at the cost of throughput; worth trying on large heaps (16GB+). Also enables compact object headers ([JEP 519](https://openjdk.org/jeps/519)). |
| `Java 27 - G1GC` | Aikar's flags for Java 27 images: `-XX:InitiatingHeapOccupancyPercent` is deprecated in 27 in favour of `-XX:G1IHOP`, which Java 25 does not recognise. |

`Default` and `Generational ZGC` start on both Java 25 and Java 27; `Java 27 - G1GC` starts on Java 27 only. On a Java 27 image, `Default` prints a one-line deprecation warning for `InitiatingHeapOccupancyPercent`, which `Java 27 - G1GC` avoids. `-XX:+ParallelRefProcEnabled` was dropped from Aikar's flags: it is already the default on Java 25 and is removed (ignored with a warning) on Java 27.

Compact object headers ([JEP 519](https://openjdk.org/jeps/519)) shrink object headers from 12 to 8 bytes. They are the default on Java 27, so there is no separate G1GC command with `-XX:+UseCompactObjectHeaders`: choose a Java 27 image to get them.

The `sun.misc.Unsafe` warning on Java 25 is harmless and comes from Paper and its dependencies.

Every image sets `MALLOC_ARENA_MAX=2`. By default glibc allows up to 8 malloc arenas per CPU core, and on a production Paper server with about 430 threads, arenas of 30-65MB each added over 1GB of RSS outside the Java heap. The eggs expose the same variable, so it can be changed per server; an environment variable set by the panel overrides the image's value.

### Variables

- `SERVER_JARFILE`: Defaults to `paper-*.jar`. The installer renames old jars to `.jar.old` so the wildcard matches one file. A literal name such as `server.jar` also works.
- `JVM_HEAP_MB`: Default `2048`. This is the heap alone (`-Xms` and `-Xmx`), so it must be lower than the server's allocation to leave room for non-heap usage. Setting too large a heap makes the container exit 137 with no Java-side error. The default fits a server with roughly 3GB or more allocated; below that, follow the table.
- `MALLOC_ARENA_MAX`: Default `2`, between 1 and 64. Caps glibc malloc arenas for native allocations outside the heap (see [Images](#images)). Try `4` only if native allocation contention shows up.

| Allocation | Suggested `JVM_HEAP_MB` |
|------------|-------------------------|
| 2GB | 1024 |
| 4GB | 3072 |
| 8GB | 7168 |
| 16GB | 15360 |

## Velocity egg

`eggs/velocity/egg-fruits-velocity.yaml` is a Pelican egg for the [Velocity](https://papermc.io/software/velocity) proxy, modelled on the [pelican-eggs](https://github.com/pelican-eggs/minecraft) Velocity egg. It offers the Temurin and Azul Zulu images for Java 25 and Java 27; GraalVM can still be used by editing a server's image.

### Import

In the panel: **Admin → Eggs → Import Egg → From URL**:

```
https://raw.githubusercontent.com/morinoparty/fruits/refs/heads/main/eggs/velocity/egg-fruits-velocity.yaml
```

That URL is also the egg's `update_url`, so **Update Egg** in the panel pulls changes from this repository.

### Startup commands

| Startup command | Notes |
|-----------------|-------|
| `Default` | Flags from Velocity's [tuning guide](https://docs.papermc.io/velocity/tuning/) (G1GC). |

`Default` runs on the Java 25 and Java 27 images without warnings. Compact object headers are the default on Java 27, so choose a Java 27 image to get them. `-XX:+ParallelRefProcEnabled` was dropped because it is the default on Java 25 and removed on Java 27.

### Variables

- `SERVER_JARFILE`: Defaults to `velocity-*.jar`. The installer renames old jars to `.jar.old` so the wildcard matches one file; a literal name such as `server.jar` also works.
- `JVM_HEAP_MB`: Default `512`. It sets the heap alone, so it must be lower than the server's allocation; 512 fits a 1GB allocation, and 1024 on a 2GB allocation is plenty for most networks.
- `MALLOC_ARENA_MAX`: Default `2`, as in the Paper egg.
- `VELOCITY_VERSION`: Selects which version to install.

| Value | Installs |
|-------|----------|
| `latest` | Newest release |
| `snapshot` | Newest version of any kind, `-SNAPSHOT` included |
| Exact version, e.g. `4.2.1-SNAPSHOT` | That version; unlisted versions fall back to `latest` |

### Configuration

When no `velocity.toml` exists, the installer extracts the default config from the downloaded jar so the panel can set the port, and an existing config is never overwritten.

## Database images

Built from the official images and published alongside the Java images, `linux/amd64` only. Rebuilt monthly, to pick up the base images' patch releases, and on every push to `db/`.

| Image | Server | Base |
|-------|--------|------|
| `ghcr.io/morinoparty/fruits:postgres_19` | PostgreSQL 19 | `postgres:19-trixie` |
| `ghcr.io/morinoparty/fruits:mariadb_12.3` | MariaDB 12.3 LTS | `mariadb:12.3-noble` |
| `ghcr.io/morinoparty/fruits:valkey_9` | Valkey 9 | `valkey/valkey:9-trixie` |

The tag carries the major version (and the LTS series for MariaDB) because moving a data directory to a new major version needs a migration, such as `pg_upgrade` or a dump and restore. A new major version is added as a new image rather than replacing an existing tag.

Wings runs the container as its own uid with a read-only root filesystem, so only `/home/container` and a tmpfs `/tmp` are writable, and the container is recreated on every start. The images therefore:

- keep the data in the server directory (`postgres_db/`, `mariadb/`, `dump.rdb`), not in the base images' volumes, which do not survive the container;
- point the socket directories (`/var/run/postgresql`, `/run/mysqld`) at `/tmp`;
- initialise the database on the first start, inside the runtime container, by calling the official images' `docker-entrypoint.sh` from `STARTUP` (for PostgreSQL, through `fruits-postgres`). It works under any uid and reads the `POSTGRES_*` and `MARIADB_*` variables. Initialising in the egg's install script would not work: `initdb` refuses to run as root, and the data directory has to belong to the uid Wings runs the server as.

The PostgreSQL image initialises the cluster as UTF-8 with the builtin `C.UTF-8` locale (`POSTGRES_INITDB_ARGS`). It does not depend on glibc, so a base image update cannot change the sort order and corrupt text indexes. Text sorts by code point; add a collation such as `COLLATE "ja-x-icu"` to a query that needs a language's own order. A cluster initialised before this setting keeps its `en_US.utf8` locale, and moving it over takes a dump and restore.

Passwords are passed as environment variables, never through `STARTUP`, so they are not printed to the console. Valkey has no password variable, so its image starts it through `fruits-valkey`, which gives `valkey-server` the password on stdin.

### Which database

PostgreSQL is the default choice for new work. MariaDB is there for plugins whose only external database is MySQL / MariaDB, such as CoreProtect; MySQL itself is not provided, since MariaDB covers those plugins. Valkey is the BSD-licensed fork of Redis and works with Redis clients such as Jedis and Lettuce, for plugins that use Redis for caching or messaging between servers.

### Eggs

Import each from URL in **Admin → Eggs → Import Egg → From URL**:

```
https://raw.githubusercontent.com/morinoparty/fruits/refs/heads/main/eggs/postgres/egg-fruits-postgres.yaml
https://raw.githubusercontent.com/morinoparty/fruits/refs/heads/main/eggs/mariadb/egg-fruits-mariadb.yaml
https://raw.githubusercontent.com/morinoparty/fruits/refs/heads/main/eggs/valkey/egg-fruits-valkey.yaml
```

The install scripts only create the server directory; there is nothing to download.

| Egg | Variables | Stop |
|-----|-----------|------|
| PostgreSQL | `POSTGRES_USER` (default `postgres`), `POSTGRES_PASSWORD` (required), `POSTGRES_DB` (defaults to the user name) | `^C`: SIGINT, a fast shutdown |
| MariaDB | `MARIADB_ROOT_PASSWORD` (required; root may log in from any host), and optionally `MARIADB_DATABASE`, `MARIADB_USER` and `MARIADB_PASSWORD` | `^SIGTERM` |
| Valkey | `VALKEY_PASSWORD` (required), `VALKEY_MAXMEMORY_MB` (default `256`) | `^SIGTERM`, which writes `dump.rdb` before exiting |

- The PostgreSQL and MariaDB variables are read only when the database is initialised. Changing them later has no effect, so they are not editable by the server's users; change a password with `ALTER USER` from a client.
- The PostgreSQL startup command, `fruits-postgres`, runs the server with `psql` attached to the panel's console, so SQL and `psql` commands such as `\l` can be typed there. The session is the superuser, connected to the `postgres` database without a password; switch with `\c <database>`. Anyone allowed to send console commands therefore has full access to the server's databases. The panel records console commands in its activity log, so set passwords from a separate client.
- A PostgreSQL server created before `fruits-postgres` keeps its old startup command, which still works but has no SQL console. Change its startup command to `fruits-postgres` to get one.
- Passwords must be at least 16 characters, and no default is set: generate one per server.
- `VALKEY_MAXMEMORY_MB` is applied on every start. Keep it below the server's allocation, leaving room for Valkey's overhead and for the fork that writes `dump.rdb`. When the limit is reached, writes fail with an OOM error (the default `noeviction` policy) instead of the container being killed.
- Valkey saves with its default snapshot schedule (after 1 hour with 1 change, 5 minutes with 100, 1 minute with 10000) and on stop, so a crash loses the writes since the last snapshot.
- Wings sends SIGKILL if the server has not exited 10 seconds after the stop signal. PostgreSQL and MariaDB recover from their logs on the next start. Valkey writes `dump.rdb` to a temporary file and renames it, so a killed save keeps the previous snapshot but loses the writes since then.
- MariaDB keeps its temporary files (large sorts, `ALTER TABLE` rebuilds) in `/tmp`, the tmpfs Wings mounts with a default size of 100MB (`docker.tmpfs_size` in the Wings config), which also counts against the container's memory. Raise it there if large CoreProtect lookups or purges fail with a full temporary directory.
- On the first start of PostgreSQL and MariaDB, the official entrypoint runs a temporary server to create the users and prints the ready line once for it, so the panel shows the server as running a few seconds before the real server is up.

## Node.js image

`ghcr.io/morinoparty/fruits:node_26` is Node.js 26 on `node:26-trixie-slim`, `linux/amd64` only. It is rebuilt monthly and on every push to `node/`. A new major version is added as a new tag.

`eggs/node/egg-fruits-node.yaml` runs an application that was built elsewhere. Import it from URL:

```
https://raw.githubusercontent.com/morinoparty/fruits/refs/heads/main/eggs/node/egg-fruits-node.yaml
```

- The startup command is `node --env-file-if-exists=.env {{MAIN_FILE}}`. `MAIN_FILE` defaults to `dist/index.js`.
- Nothing runs `npm install`. Resolving dependencies on every start makes the server depend on the registry and on whatever `node_modules` was left behind, and a conflict keeps the application down. Bundle the dependencies into the build and upload that.
- The install script only creates the server directory; the application is uploaded, for example by its CI.
- The panel shows the server as running once Node.js is launched, since the egg cannot know what each application prints when it is ready.
- The stop signal is SIGTERM. Node.js runs as PID 1, where an unhandled SIGTERM is ignored, so the application has to handle it; otherwise Wings kills it after 10 seconds.

## Runtime comparison

| Runtime | Java 25 |
|---------|---------|
| Eclipse Temurin | 15.1s |
| Azul Zulu | 14.8s |
| GraalVM Community | 16.4s |

Measured on Paper 1.21.11 with the same seed and flags, generating a fresh world at `view-distance=16` in a 3GB container (median of 3 runs of Paper's `Done (...)` timing on a 16-core host). Temurin and Zulu are indistinguishable, and this workload says nothing about steady-state tick throughput or GC pauses.

## Verification

Each startup command was checked flag by flag, then as a combined string, then with a real boot through `entrypoint.sh` with `STARTUP` set as the panel would. Boots reached `Done (...)` on Paper 26.2 and Velocity 4.2.0 on the Java 25 images. After the move to tarball-installed JDKs, every startup command was booted again on the Temurin and Zulu images for Java 25 and Java 27 (`Java 27 - G1GC` on Java 27 only), reaching `Done (...)` on Paper 26.3 and Velocity 4.3.1, and each image's `java -version` was checked against the CVE-2026-114938 fixed versions (25.0.5.1 / 27.0.1.1). The install scripts were run against the real API, including a reinstall.

`MALLOC_ARENA_MAX` was checked on every Java image through `entrypoint.sh`: it is `2` by default and `4` when the container is given `MALLOC_ARENA_MAX=4`, as the panel does. Its effect was measured on the Java 25 Temurin and Java 27 Zulu images on a 16-core host with a probe that starts 400 threads, has each allocate and free 50 `Deflater`s (native memory from malloc), and then counts the 64MB malloc heaps in `/proc/self/maps` and reads `VmRSS` while the threads are still alive. With glibc's default (`MALLOC_ARENA_MAX=0`) there were 124 heaps and 1.1-1.2GB of RSS; with `2` there were 2 heaps and 0.42-0.47GB; with `4`, 3-4 heaps and 0.40-0.48GB.

The database images were built with the same command as CI and run the way Wings runs them: as uid 988 (not a user in the image) with a read-only root filesystem, a tmpfs `/tmp`, Wings' dropped capabilities, `no-new-privileges`, a TTY, and `STARTUP` set to each egg's startup command. Each first start initialised the database from the egg's variables, with every password set to one containing `$`, `"`, `\` and spaces. From a separate client container, logins through the published port succeeded with that password (PostgreSQL superuser; MariaDB root and the created user; Valkey) and were refused with a wrong one, and Valkey refused commands without a password. Each server shut down cleanly on the egg's stop signal (PostgreSQL on SIGINT, MariaDB and Valkey on SIGTERM, each within a second on small data sets). After removing the container and starting a new one on the same directory, the data was still there and the databases were not initialised again. `fruits-valkey` refused to start with an empty `VALKEY_PASSWORD`. With `VALKEY_MAXMEMORY_MB=16`, writing 40 values of 1MB stored 13 and rejected the rest with `OOM command not allowed`, and the container kept running.

`fruits-postgres` was run the same way, typing into the container's terminal: creating a role, setting its password with `\password`, creating a database and selecting Japanese text all worked, and `\q` opened a new session. The new role could log in over TCP. The server exited with 0 within a second on both SIGINT and SIGTERM with the console connected, and the data was there after recreating the container. Without a terminal it runs the server alone, and it exits with an error when the server is killed. The previous startup command was also booted on the same image.

The Node.js image was built with the same command as CI and run as uid 988 with a read-only root filesystem, a tmpfs `/tmp`, all capabilities dropped, `no-new-privileges`, a TTY, and `STARTUP` set to the egg's startup command. A test application started with and without a `.env` file, read its variables, ran as PID 1, and exited with 0 on SIGTERM. A bundled Discord bot without `node_modules` started up to its login, which was rejected because the token was a dummy.

## License

Written in 2025-2026 by Morinoparty developer team. No Rights Reserved.

To the extent possible under law, morinoparty has waived all copyright and related or neighboring rights to fruits. This work is published from: Japan.

You should have received a copy of the CC0 Public Domain Dedication along with this software. If not, see http://creativecommons.org/publicdomain/zero/1.0/.

This CC0 dedication applies to the source code only. Non-code assets (images, icons, logos, and other media) are **not** covered and remain under their respective rights unless stated otherwise.
