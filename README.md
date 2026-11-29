# nagiyu-react

`@nagiyu/react` は、nagiyu の React を使うサービスが共通で使う hook とコンポーネントのパッケージ。

運用ルール・skill・agent・docs の正本は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。

## 入口

| specifier | 中身 | 外部依存 |
|---|---|---|
| `@nagiyu/react` | API リクエストの hook とクライアント (`useAPIRequest`・`ApiClient`)、Push 購読の hook (`usePushSubscription`)、Service Worker の登録 (`ServiceWorkerRegistration`)、Enter での送信 (`useEnterSubmit`) | `@nagiyu/common`、`@nagiyu/browser`、peer に `react` (19 以上) |

ESM (`import`) と CommonJS (`require`) の両方を同梱している。ESM 版は、拡張子の無い import と `.jsx` を含むので、Next.js などのバンドラを通して読む。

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

## 作った直後にやること

<!-- やり終えたら、この節は消す -->

### GitHub の設定

- Settings → General
  - Default branch を `develop` にする
  - Pull Requests → Automatically delete head branches を ON にする

### npmjs.com の設定

このパッケージは nagiyu-platform から npmjs.com へ公開済みなので、初回のトークンは要らない。

1. npmjs.com の `@nagiyu/react` の Settings → Trusted Publisher に、GitHub Actions として次を追加で登録する (nagiyu-platform 向けの登録は残る)
   - Organization or user: `nagiyu`
   - Repository: `nagiyu-react`
   - Workflow filename: `publish.yml`
   - allowed actions に `npm publish` を付ける。付けないと publish が 403 になる
2. 登録から 2 日以内に、最初の publish を成功させる。成功しないと登録が失効する

## ブランチとリリース

- 既定のブランチは `develop`。作業ブランチから `develop` へ PR で入れる
- リリースするときは、`develop` から `release/vX.Y.Z` を切って `package.json` の `version` を上げ (`npm version X.Y.Z --no-git-tag-version` で `package-lock.json` もそろう)、`master` へ PR を出す
- `master` に入ると、その版が未公開なら npmjs.com へ publish される。公開済みなら何もしない
- 依存には、ほかのパッケージの公開済みの版だけを使う
- 考え方は nagiyu-platform の [ブランチの規約](https://github.com/nagiyu/nagiyu-platform/blob/develop/docs/platform/rules/branching.md) と同じ

## ライセンス

MIT と Apache-2.0 のどちらかを選んで使える (`MIT OR Apache-2.0`)。

- [MIT License](./MIT_LICENSE)
- [Apache License 2.0](./Apache_LICENSE)
