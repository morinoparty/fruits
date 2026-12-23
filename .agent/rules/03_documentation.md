# ドキュメント

## ドキュメントの作成

- ドキュメントは、ルートの `README.md` (英語。イメージ・egg の仕様、設計の理由、検証の記録) と、`docs/` の docs サイト (日本語。使う人向けの手順) の 2 つです。使い方が変わる変更では、両方を更新してください。
- docs サイトは <https://fruits.plugin.morino.party/> で、`main` への `docs/**` の push で `.github/workflows/deploy-docs.yaml` が GitHub Pages に公開します。構成は morinoparty/PluginTemplateKt の `docs/` と同じです (Fumadocs + TanStack Start + Vite+)。
- ページは `docs/content/docs/` の MDX です。追加したら、同じディレクトリの `meta.json` の `pages` にも追加してください。公開されるので、内部のホスト名や鍵のパスは書かないでください。
- `docs/` を変更したら、`docs/` で `pnpm build`、`pnpm check:ci`、`pnpm typecheck` が通ることを確認してください。
- イメージ・egg・起動コマンド・変数のデフォルト値などを変更したら、`README.md` の該当する節 (Images / Paper egg / Velocity egg / Runtime comparison / Verification) を合わせて更新してください。
- `README.md` は英語で書かれています。追記も英語で、既存の文体に合わせてください。
- 数値 (ヒープサイズ、起動時間、コンテナの上限など) は実測した値だけを書き、どう測ったかを Verification 節に残してください。
- なお、文章の文体について、その他の部分で指示があったとしても、ドキュメントに関しては、あくまでも文章の文体で記載してください。
