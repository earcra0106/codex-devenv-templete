# DevContainer Overview

## 概要

`echo $REMOTE_CONTAINERS` の出力が `true` の場合、この環境はdevcontainerです。
docker compose によってほかのコンテナとともに実行されています。
`container_ls` コマンドが独自に定義されており、実行することで同じ docker compose で実行されているコンテナの一覧を取得できます。

## コンテナ構成

このプロジェクトは、 node/pnpm で構築された web コンテナと api コンテナおよび、python で構築された worker コンテナで構成されています。

```
project
├── dev (当該devcontainer)
├── api - Express + TypeScript
├── web - Next.js + React + Tailwind CSS + TypeScript
└── worker - FastAPI + uvicorn + Python
```

devcontainer 起動中、これらのコンテナも起動しており、それぞれ以下のコマンドをPID1 として実行しています。
```
api: pnpm --filter @repo/api dev
web: pnpm --filter @repo/web dev
worker: uvicorn main:app --reload
```

## コマンド実行について

devcontainer 内には node と python がインストールされています。
これらはAIエージェントの一時コードの実行のために使用し、このプロジェクト内コードの実行確認には用いないでください。

実行確認は、 `container_ls` コマンドの出力があることを前提に、以下のように行います。

```bash
docker exec <container_name> <command>
```

また実行ログは以下のコマンドで確認できます。

```bash
docker logs <container_name>
```

### api コンテナを対象に行う場合
api コンテナのワークスペースディレクトリに、本プロジェクトの `apps` ディレクトリがマウントされています。

```bash
# lintを実行する
docker exec <api_container_name> pnpm --filter @repo/api lint 

# testを実行する
docker exec <api_container_name> pnpm --filter @repo/api test
```

### web コンテナを対象に行う場合
web コンテナのワークスペースディレクトリに、本プロジェクトの `apps` ディレクトリがマウントされています。

```bash
# lintを実行する
docker exec <web_container_name> pnpm --filter @repo/web lint

# testを実行する
docker exec <web_container_name> pnpm --filter @repo/web test
```

### worker コンテナを対象に行う場合
worker コンテナのワークスペースディレクトリに、本プロジェクトの `worker` ディレクトリがマウントされています。

```bash
# testを実行する
docker exec <worker_container_name> uv run pytest

# 構文チェックを実行する
docker exec <worker_container_name> uv run python -m py_compile
```

## pnpm 運用について
web と api アプリは、 pnpm workspace と turborepo で管理されています。

`pnpm install` は api コンテナで行ってください。
api コンテナと web コンテナの pnpm store は同じボリュームで共有されているため、ワークスペースルートで `pnpm install` を実行すると、両方のコンテナで共有された依存関係がインストールされます。
なお、 重いパッケージ、または速度が予測できないパッケージをインストールしたい場合、直接インストールせず、ユーザにインストールを依頼してください。
各パッケージは開発時点での最新版を利用します。新しいパッケージを追加する場合は `package.json` を直接変更するのではなく、 `pnpm add` コマンドを使用してください。

```bash
# pnpm installを実行する
docker exec <api_container_name> pnpm install
docker exec <api_container_name> pnpm --filter @repo/api add <package_name>
docker exec <api_container_name> pnpm --filter @repo/web add <package_name>
```

## uv 運用について
worker コンテナでは、uv を使用して Python の依存関係を管理しています。
Dockerfile で `uv sync` を実行しているため、依存関係のインストールはコンテナ起動時に自動的に行われます。
実装中に新しいパッケージをインストールしたい場合は以下のコマンドを実行してください。
なお、 **PyTorch** のような重いパッケージ、または速度が予測できないパッケージをインストールしたい場合、直接インストールせず、ユーザにインストールを依頼してください。

```bash
docker exec <worker_container_name> uv add <package_name>
```
