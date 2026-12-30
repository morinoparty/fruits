## このリポジトリの概要
「fruits」という、Minecraft サーバー向けの Java コンテナイメージと、Pelican (および Pterodactyl) 用の egg をまとめたリポジトリです。
プラグインが使うデータベース (PostgreSQL / MariaDB / Valkey) のイメージと egg も含みます。
リポジトリ名は `fruits` です。アプリケーションのソースコードはありません。パッケージマネージャーを使うのは docs サイト (`docs/`、pnpm) だけです。

## 目的
morinoparty の Minecraft サーバーを [Pelican](https://pelican.dev/) パネルで動かすための実行環境を提供します。

- **Java コンテナイメージ** - LTS の Java 25 は 3 種類、非 LTS の Java 27 は 2 種類 (Temurin / Zulu) の JVM ディストリビューションのイメージを作ります。
  どのイメージも Pelican 標準の `entrypoint.sh` を実行し、パネルの `STARTUP` 変数を展開するので、Java イメージを前提とする任意の egg から利用できます。
- **Paper egg** (`eggs/paper/egg-fruits-paper.yaml`) - Paper 用の Pelican egg (`PLCN_v3`)。pelican-eggs の egg をベースに、イメージと起動コマンドをこのリポジトリ向けにしています。
- **Velocity egg** (`eggs/velocity/egg-fruits-velocity.yaml`) - Velocity プロキシ用の Pelican egg (`PLCN_v3`)。インストールスクリプトは Paper egg のものを元に書き直しています。

### イメージ一覧
GitHub Container Registry (GHCR) に `linux/amd64` のみで公開します。

| タグ | JDK | ベース |
|------|-----|--------|
| `ghcr.io/morinoparty/fruits:java_25-temurin` | Eclipse Temurin 25.0.5.1+2 | `ubuntu:26.04` + Adoptium の tarball |
| `ghcr.io/morinoparty/fruits:java_25-azul_zulu` | Azul Zulu 25.38.201 (JDK 25.0.5.1) | `ubuntu:26.04` + Azul の tarball |
| `ghcr.io/morinoparty/fruits:java_25-graalvm_jdk` | GraalVM Community 25.0.5.0.3 | `ubuntu:26.04` + 公式 tarball |
| `ghcr.io/morinoparty/fruits:java_27-temurin` | Eclipse Temurin 27.0.1.1+4 | `ubuntu:26.04` + Adoptium の tarball |
| `ghcr.io/morinoparty/fruits:java_27-azul_zulu` | Azul Zulu 27.30.201 (JDK 27.0.1.1) | `ubuntu:26.04` + Azul の tarball |

- すべてのイメージで JDK を tarball から入れ、URL と sha256 を `Dockerfile` に固定しています。JDK を上げるときは `Dockerfile` を編集します。
- CVE-2026-114938 (Java4Shell) の修正版 (25.0.5.1 / 27.0.1.1) が `eclipse-temurin` / `azul/zulu-openjdk` の Docker イメージにまだ入っていなかったため、上流イメージをやめて tarball に切り替えました。
- GraalVM Community には CVE-2026-114938 の修正版がまだ無いため、`java_25-graalvm_jdk` は未修正です (egg には載せていません)。

### egg の前提知識
- egg が提供するイメージは Temurin と Azul Zulu のみです (README の Runtime comparison で実測して最速だったため)。GraalVM はビルドはしますが egg の選択肢には入れません。
- OpenJ9 のイメージは作りません。Paperclip の bzip2 パッチ処理が OpenJ9 で断続的に `java.io.IOException: block overrun` で失敗する上流バグ (PaperMC/Paperclip#68) があり、また G1GC が無く未知の `-XX:` オプションを黙って無視するため Aikar's flags が効きません。
- Aikar's flags の `-XX:+UnlockExperimentalVMOptions` は必須です (`G1NewSizePercent` などが Java 25 でも experimental のため)。
- `-XX:+ParallelRefProcEnabled` は意図的に外しています。Java 25 ではデフォルトで有効で、Java 27 では削除済み (`Ignoring option` の警告が出る) のためです。Aikar's flags に合わせて戻さないでください。
- `-XX:InitiatingHeapOccupancyPercent` は Java 27 で非推奨 (`G1IHOP` に置き換え) ですが、`G1IHOP` は Java 25 で Unrecognized になります。そのため `Default` は Java 25 向けのまま残し、Java 27 では非推奨の警告が 1 行出ることを許容しています。警告の出ない Java 27 用として `Java 27 - G1GC` を用意しています。
- compact object headers (`-XX:+UseCompactObjectHeaders`) は Java 27 のデフォルトなので、G1GC に compact headers を足しただけの起動コマンドは置きません。使いたい場合は Java 27 のイメージを選んでもらいます。
- ヒープは `-Xms{{JVM_HEAP_MB}}M -Xmx{{JVM_HEAP_MB}}M` と固定 MB で指定します (Paper のデフォルト 2048、Velocity のデフォルト 512)。`-XX:MaxRAMPercentage` は、Wings がコンテナに上乗せした余裕を食いつぶし、メモリ無制限のサーバーではホストの RAM 基準になるため使いません。
- `SERVER_JARFILE` のデフォルトはワイルドカード (`paper-*.jar` / `velocity-*.jar`) です。複数の jar にマッチすると JVM は最初の 1 つを黙って起動するため、インストールスクリプトは既存の jar を `.jar.old` にリネームしてから新しい jar を保存します。
- Velocity egg の `VELOCITY_VERSION=latest` は、`-SNAPSHOT` を含まない最新リリースを指します (Fill API の先頭は SNAPSHOT のことがあり、channel でも区別できないため)。
- Velocity egg のインストーラーは、`velocity.toml` が無いときだけ jar 内の `default-velocity.toml` を展開します (パネルが `bind = ` 行を書き換えてポートを設定するため)。既存の設定は上書きしません。
- すべての Java イメージで `ENV MALLOC_ARENA_MAX=2` を設定し、Paper / Velocity の egg にも同名の変数 (デフォルト `2`) を置いています。glibc はデフォルトで CPU コア数 × 8 個までアリーナを増やすため、スレッドが約 430 本ある本番の Paper で、ヒープ外の RSS が 1GB 以上増えていたためです。パネルの環境変数がイメージの `ENV` より優先されるので、サーバーごとに変更できます。
- `WARNING: A terminally deprecated method in sun.misc.Unsafe has been called` は Java 25 で常に出ますが、上流への移行シグナルとして意図的に隠していません。

### データベースのイメージと egg
| タグ | サーバー | ベース |
|------|----------|--------|
| `ghcr.io/morinoparty/fruits:postgres_19` | PostgreSQL 19 | `postgres:19-trixie` |
| `ghcr.io/morinoparty/fruits:mariadb_12.3` | MariaDB 12.3 LTS | `mariadb:12.3-noble` |
| `ghcr.io/morinoparty/fruits:valkey_9` | Valkey 9 | `valkey/valkey:9-trixie` |

- egg は `eggs/postgres/`、`eggs/mariadb/`、`eggs/valkey/` にあります。
- 新規の用途は PostgreSQL を使います。MariaDB は MySQL / MariaDB にしか対応していないプラグイン (CoreProtect など) のためのもので、MySQL は作りません。Redis はライセンスの都合で Valkey (BSD) にしています。
- Wings はコンテナを Wings の uid で、ルートファイルシステムを読み取り専用にして動かし、起動のたびにコンテナを作り直します。書き込めるのは `/home/container` と tmpfs の `/tmp` だけです。そのため次のようにしています。
  - データはサーバーのディレクトリ (`postgres_db/`、`mariadb/`、`dump.rdb`) に置きます。ベースイメージの VOLUME はコンテナと一緒に消えるため使いません。
  - ソケットのディレクトリ (`/var/run/postgresql`、`/run/mysqld`) は `/tmp` へのシンボリックリンクにしています。
  - 初期化は egg のインストールスクリプトではなく、初回起動時に公式イメージの `docker-entrypoint.sh` で行います (`STARTUP` から呼びます)。`initdb` は root で動かず、データディレクトリは Wings の uid の所有である必要があるためです。
- PostgreSQL は `POSTGRES_INITDB_ARGS` で UTF-8 / builtin `C.UTF-8` として初期化します。glibc の更新で照合順序が変わり、テキストのインデックスが壊れるのを避けるためです。初回の `initdb` でだけ使われ、既存のクラスターには影響しません。
- PostgreSQL は `fruits-postgres` で起動します。`postgres` は標準入力を読まないため、サーバーを裏で動かし、パネルのコンソールに `psql` をつなぎます。停止シグナルはスクリプトが SIGINT に変えてサーバーへ渡します (SIGTERM のままだと、コンソールの接続が切れるのを待ち続けるため)。
- パスワードは `STARTUP` に入れず、環境変数で渡します (`entrypoint.sh` が展開後のコマンドをコンソールに表示するため)。Valkey にはパスワードの環境変数が無いので、`fruits-valkey` が標準入力から `requirepass` を渡します。
- 停止は PostgreSQL が `^C` (SIGINT、fast shutdown)、MariaDB と Valkey が `^SIGTERM` です。Wings は `C` / `SIGINT` / `SIGTERM` / `SIGABRT` 以外のシグナルを SIGKILL として扱うので、これ以外を指定しないでください。また、停止シグナルから 10 秒で終わらなければ SIGKILL されます。
- タグにはメジャーバージョン (MariaDB は LTS の系列) を含めます。メジャー更新はデータディレクトリの移行が必要なため、既存のタグを上げずに新しいタグのイメージとして追加します。

### Node.js のイメージと egg
- `ghcr.io/morinoparty/fruits:node_26` (`node:26-trixie-slim` ベース) と `eggs/node/` は、Discord Bot など、ビルド済みのアプリを動かすためのものです。
- 起動時に `npm install` をしません。`node_modules` の残りやレジストリの都合で起動できなくなるためです。依存はビルドに含めてもらいます。
- 起動の判定には、`node/entrypoint.sh` が出す `Starting application` を使います。変更するときは egg の `done` も合わせてください。

実測値と検証方法は `README.md` に書かれています。egg や起動コマンドを変更する前に必ず読んでください。

## 主な技術スタック
- Docker (Dockerfile によるイメージ定義)
- GitHub Actions (`docker/build-push-action` によるビルドと GHCR への push)
- GitHub Container Registry (イメージの公開先)
- Pelican / Pterodactyl (ゲームサーバーパネル。egg は `PLCN_v3` 形式の YAML)
- PaperMC Fill v3 API (egg のインストールスクリプトが Paper / Velocity のバージョンとビルドを解決する)
- Bash / ash (`java/entrypoint.sh` とインストールスクリプト。インストールコンテナは `ghcr.io/pelican-eggs/installers:alpine`)

## 構成
- `java/` - イメージのビルドコンテキスト。`<Javaのメジャーバージョン>-<ディストリビューション>/Dockerfile` と共通の `entrypoint.sh`
- `db/` - データベースのイメージのビルドコンテキスト。`<タグ>/Dockerfile` と共通の `entrypoint.sh`
- `node/` - Node.js のイメージのビルドコンテキスト。`<メジャーバージョン>/Dockerfile` と共通の `entrypoint.sh`
- `eggs/` - Pelican egg (`paper/`, `velocity/`, `postgres/`, `mariadb/`, `valkey/`, `node/`)
- `.github/workflows/build.yaml` - Java イメージのビルドと push
- `.github/workflows/build-db.yaml` - データベースのイメージのビルドと push
- `.github/workflows/build-node.yaml` - Node.js のイメージのビルドと push
- `docs/` - docs サイト (<https://fruits.plugin.morino.party/>)
- `.github/workflows/check-docs.yaml` / `deploy-docs.yaml` - docs サイトの検証と公開
- `README.md` - イメージ・egg の説明、検証方法、ランタイム比較
