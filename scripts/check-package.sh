#!/usr/bin/env bash
# pack した tarball を別のディレクトリに入れ、使う側と同じ形で読めるかを確かめる。
# files や exports、ビルドの書き損じは、リポジトリの中のファイルを直接見ても気づけず、publish してから表に出るため、tarball で見る
set -euo pipefail

repo_dir=$(cd "$(dirname "$0")/.." && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

# npm pack は prepack でビルドするので、publish と同じ中身になる
tarball=$(cd "$repo_dir" && npm pack --silent --pack-destination "$work_dir" | tail -n 1)

consumer="$work_dir/consumer"
mkdir -p "$consumer"
cd "$consumer"
# package.json に type を書かず、既定の CommonJS の使う側にする。ESM の確認は .mjs で行う
npm init -y >/dev/null
# 依存の @nagiyu/common と @nagiyu/browser も一緒に入る (npm から取れる公開済みの版)
npm install --silent --no-save --no-package-lock "$work_dir/$tarball" \
  react@19 typescript@6 @types/node@26 @types/react@19

# exports の入口を、require と import の両方で読む。
# CJS 版は dist/cjs の {"type": "commonjs"} が無いと ESM として読まれて壊れるので、require で見る。
# ESM 版は相対 import に拡張子が無いと Node が解決できないので、バンドラーを通さない素の Node の import で見る
cat > check.cjs <<'CJS'
const react = require('@nagiyu/react');
for (const name of ['useAPIRequest', 'usePushSubscription', 'useEnterSubmit', 'ServiceWorkerRegistration', 'ApiClient', 'APIError']) {
  if (typeof react[name] !== 'function') throw new Error(`require: @nagiyu/react の ${name} が読めない`);
}
CJS
cat > check.mjs <<'MJS'
import * as react from '@nagiyu/react';
for (const name of ['useAPIRequest', 'usePushSubscription', 'useEnterSubmit', 'ServiceWorkerRegistration', 'ApiClient', 'APIError']) {
  if (typeof react[name] !== 'function') throw new Error(`import: @nagiyu/react の ${name} が読めない`);
}
MJS
node check.cjs
node check.mjs

# 配った型で検査されていることを、間違った型の引数が型エラーになることで見る。型が any に落ちると、ここで気づける
cat > types-check.ts <<'TYPES'
import { useEnterSubmit } from '@nagiyu/react';

useEnterSubmit(() => undefined, { disabled: true });
// @ts-expect-error 関数でない onSubmit は型エラーになる
useEnterSubmit('submit');
TYPES
# 型は @nagiyu/browser を通して DOM の型 (PushSubscription など) を使うので、lib に dom を足す
npx --no-install tsc --noEmit --strict --module nodenext --moduleResolution nodenext --lib es2022,dom --types node types-check.ts

echo "ok: @nagiyu/react"
