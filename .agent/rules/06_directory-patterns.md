## ディレクトリ配置規則

- `java/<Javaのメジャーバージョン>-<ディストリビューション>/Dockerfile` に各イメージの Dockerfile を配置します。
  ディストリビューション名は既存の `temurin` / `azul_zulu` / `graalvm_jdk` に合わせます (例: `java/25-azul_zulu/Dockerfile`)。
  このディレクトリ名がそのまま CI の `matrix.tag` とイメージタグ (`java_<ディレクトリ名>`) になります。
- `java/entrypoint.sh` は全イメージ共通のエントリーポイントです。イメージごとに複製しないでください。
- `db/<タグ>/Dockerfile` にデータベースのイメージの Dockerfile を配置します (例: `db/postgres_19/Dockerfile`)。
  タグは `<ソフトウェア名>_<メジャーバージョン>` (MariaDB は `mariadb_12.3` のように LTS の系列) で、ディレクトリ名がそのまま CI の `matrix.tag` とイメージタグになります。
  `db/entrypoint.sh` はデータベースのイメージ共通のエントリーポイントです。
- `node/<メジャーバージョン>/Dockerfile` に Node.js のイメージの Dockerfile を配置します。イメージタグは `node_<メジャーバージョン>` です。
- `eggs/<ソフトウェア名>/egg-fruits-<ソフトウェア名>.yaml` に egg を配置します (例: `eggs/velocity/egg-fruits-velocity.yaml`)。
- `.github/workflows/` に GitHub Actions のワークフローを配置します。
- ドキュメントはルートの `README.md` と、`docs/content/docs/` (docs サイト) に書きます。
