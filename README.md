# nagiyu-react

`@nagiyu/react` は、nagiyu の React を使うサービスが共通で使う hook とコンポーネントのパッケージ。

運用ルール・skill・agent・docs の正本は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。

## 入口

| specifier | 中身 | 外部依存 |
|---|---|---|
| `@nagiyu/react` | API リクエストの hook とクライアント (`useAPIRequest`・`ApiClient`)、Push 購読の hook (`usePushSubscription`)、Service Worker の登録 (`ServiceWorkerRegistration`)、Enter での送信 (`useEnterSubmit`) | `@nagiyu/common`、`@nagiyu/browser`、peer に `react` (19 以上) |

ESM (`import`) と CommonJS (`require`) の両方で読める。

各機能の振る舞いは [`docs/`](./docs/) にある。

## 開発

```sh
npm ci
npm run build          # dist/src (ESM と型) と dist/cjs (CommonJS) を作る
npm run test:coverage  # カバレッジが 80% を下回ると失敗する
npm run lint
npm run format:check
npm run check:package  # pack した tarball を、使う側と同じ形で読めるかを確かめる
```

PR では `.github/workflows/check.yml` が同じ検査を流す。

## docs のサイト

`docs/` の文書を、VitePress のサイト (`docs-site/`) で、このリポジトリの GitHub Pages に公開する。公開先は `https://nagiyu.github.io/nagiyu-react/`。

- PR では、`.github/workflows/check.yml` の `docs-site` ジョブが、サイトの lint・整形・テスト・型・ビルドを確かめる。文書が `docs/layout.json` の配置に当たらないと、ビルドが落ちる
- `develop` への push で、`.github/workflows/docs-pages-deploy.yml` が公開する
- `docs-site/` は、ルートとは別の npm プロジェクトである。サイトの依存を、配るパッケージの依存と lockfile に混ぜないためである
- 手元で見るときは、`docs-site/` で `npm ci` と `npm run dev` を実行する

## ブランチとリリース

- 既定のブランチは `develop`
- 配るもの (npm に出すパッケージの中身・依存・設定) を変える変更は、Issue のマイルストーンの版の `integration/vX.Y.Z` へ PR で入れる。その版の integration が無ければ、`develop` から作る。配るものを変えない変更 (docs、運用ルールなど) は、作業ブランチから `develop` へ PR で入れる
- 版は `package.json` の `version` に持つ。リリースするときは、`integration/vX.Y.Z` の上で版を上げ (`npm version X.Y.Z --no-git-tag-version` で `package-lock.json` もそろう)、`integration/vX.Y.Z` から `develop` へ、`develop` から `master` へ、PR で出す。`release/vX.Y.Z` は使わない
- `master` に入ると、その版が未公開なら npmjs.com へ publish される。公開済みなら何もしない
- dev 環境へデプロイする資材を持たないので、dev のロックは使わない
- 依存には、ほかのパッケージの公開済みの版だけを使う
- 考え方と進め方は nagiyu-platform の [ブランチの規約](https://github.com/nagiyu/nagiyu-platform/blob/develop/docs/platform/rules/branching.md) と [リリースの規約](https://github.com/nagiyu/nagiyu-platform/blob/develop/docs/platform/rules/release.md) にある

## ライセンス

MIT と Apache-2.0 のどちらかを選んで使える (`MIT OR Apache-2.0`)。

- [MIT License](./MIT_LICENSE)
- [Apache License 2.0](./Apache_LICENSE)
