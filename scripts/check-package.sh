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
# package.json に type を書かず、既定の CommonJS の使う側にする
npm init -y >/dev/null
# esbuild は ESM 版を読む確認にだけ使う。パッケージの依存には足さない
npm install --silent --no-save --no-package-lock "$work_dir/$tarball" \
  react@19 typescript@6 @types/node@26 @types/react@19 esbuild@0

# CJS 版は dist/cjs の {"type": "commonjs"} が無いと ESM として読まれて壊れるので、require で見る
cat > check.cjs <<'CJS'
const react = require('@nagiyu/react');
for (const name of ['useAPIRequest', 'usePushSubscription', 'useEnterSubmit', 'ServiceWorkerRegistration', 'ApiClient', 'APIError']) {
  if (typeof react[name] !== 'function') throw new Error(`require: @nagiyu/react の ${name} が読めない`);
}
CJS
node check.cjs

# ESM 版は拡張子の無い import と .jsx を含み、素の Node では読めない。使う側 (Next.js など) と同じく、バンドラに exports の import 側を解決させて見る
cat > check.mjs <<'MJS'
import * as react from '@nagiyu/react';
for (const name of ['useAPIRequest', 'usePushSubscription', 'useEnterSubmit', 'ServiceWorkerRegistration', 'ApiClient', 'APIError']) {
  if (typeof react[name] !== 'function') throw new Error(`import: @nagiyu/react の ${name} が読めない`);
}
MJS
npx --no-install esbuild check.mjs --bundle --platform=node --format=esm --log-level=warning \
  --metafile=meta.json --outfile=bundle.mjs
# import 側ではなく require 側 (dist/cjs) を拾っていても束ねられてしまうので、どちらを読んだかを見る
node -e '
const inputs = Object.keys(require("./meta.json").inputs).filter((p) => p.includes("@nagiyu/react/"));
if (!inputs.some((p) => p.includes("@nagiyu/react/dist/src/"))) throw new Error("import: dist/src が読まれていない");
if (inputs.some((p) => p.includes("@nagiyu/react/dist/cjs/"))) throw new Error("import: dist/cjs が読まれている");
'
node bundle.mjs

# 配った型で検査されていることを、間違った型の引数が型エラーになることで見る。型が any に落ちると、ここで気づける
cat > types-check.ts <<'TYPES'
import { useEnterSubmit } from '@nagiyu/react';

useEnterSubmit(() => undefined, { disabled: true });
// @ts-expect-error 関数でない onSubmit は型エラーになる
useEnterSubmit('submit');
TYPES
npx --no-install tsc --noEmit --strict --module esnext --moduleResolution bundler --types node types-check.ts

echo "ok: @nagiyu/react"
