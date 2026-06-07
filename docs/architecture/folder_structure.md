# フォルダ詳細構成・設計書

本書は、本プロジェクトにおけるワークスペース全体の詳細なディレクトリ構造と、それぞれのフォルダが持つ責務について定義します。

## 1. ワークスペース全体（ルート階層）

```text
.
├── .devcontainer/
│   ├── devcontainer.json
│   └── docker-compose.yml
├── .docker/
│   ├── api/
│   │   └── Dockerfile
│   ├── web/
│   │   └── Dockerfile
│   └── worker/
│       └── Dockerfile
├── .codex/
│   ├── rules/
│   └── skills/
├── docs/
│   ├── architecture/
│   │   └── folder_structure.md
│   ├── devcontainer-overview.md
│   └── directory-structure.md
├── apps/
│   ├── api/
│   ├── web/
│   ├── config/
│   ├── packages/
│   ├── package.json
│   ├── pnpm-lock.yaml
│   ├── pnpm-workspace.yaml
│   └── turbo.json
├── worker/
│   ├── app/
│   ├── tests/
│   ├── pyproject.toml
│   └── uv.lock
├── .gitignore
├── AGENTS.md
├── docker-compose.yml
└── README.md
```

- **`/.devcontainer`**: devcontainer 起動用の設定を配置します。Node/pnpm を使う `apps` と Python/uv を使う `worker` を同一開発環境で扱うため、サービス定義、マウント、ポート、初期化コマンドを集約します。
- **`/.docker`**: 各実行単位の Dockerfile を配置します。`web`、`api`、`worker` のランタイム差分を分離し、ビルドキャッシュや本番向けイメージ設計を個別に最適化できるようにします。
- **`/.codex`**: Codex 向けのルール、スキル、作業補助ファイルを配置します。アプリケーションコードとは分離し、開発支援の変更が実装レイヤーへ混ざらないようにします。
- **`/docs`**: プロジェクト構成、設計判断、運用手順、アーキテクチャ文書を管理します。実装者がディレクトリ責務や開発環境を確認するための一次情報を置きます。
- **`/docs/architecture`**: システム構成、フォルダ設計、依存関係、境界設計などの長期的に参照する設計文書を配置します。
- **`/apps`**: pnpm workspace と Turborepo で管理する TypeScript 系モノレポ領域です。Next.js の Web、Fastify の API、共通設定、共有パッケージを含めます。
- **`/worker`**: FastAPI による非同期処理、重いタスク、外部 API 連携、バックグラウンドジョブを実行する Python サービスです。Node 側とは責務を分離し、uv で依存管理します。
- **`/.gitignore`**: `node_modules`、`.next`、`dist`、`.venv`、キャッシュ、ログ、環境変数ファイルなど、リポジトリ管理対象外のファイルを定義します。
- **`/docker-compose.yml`**: ローカル開発や統合検証で `web`、`api`、`worker`、DB、キューなどをまとめて起動するためのルート compose ファイルです。
- **`/AGENTS.md`**: エージェント作業時のプロジェクト固有ルールを定義します。
- **`/README.md`**: セットアップ、起動方法、主要コマンド、プロジェクト概要をまとめる入口ドキュメントです。

---

## 2. Webアプリケーション層 (`/apps/web`)

```text
/apps/web
├── public/
│   ├── images/
│   └── favicon.ico
├── src/
│   ├── app/
│   │   ├── (auth)/
│   │   │   ├── login/
│   │   │   │   └── page.tsx
│   │   │   └── layout.tsx
│   │   ├── (dashboard)/
│   │   │   ├── dashboard/
│   │   │   │   ├── page.tsx
│   │   │   │   └── loading.tsx
│   │   │   └── layout.tsx
│   │   ├── api/
│   │   │   └── health/
│   │   │       └── route.ts
│   │   ├── globals.css
│   │   ├── layout.tsx
│   │   ├── not-found.tsx
│   │   └── page.tsx
│   ├── components/
│   │   ├── ui/
│   │   │   ├── button.tsx
│   │   │   └── dialog.tsx
│   │   ├── layout/
│   │   │   ├── app-header.tsx
│   │   │   └── sidebar.tsx
│   │   └── feedback/
│   │       ├── error-message.tsx
│   │       └── loading-indicator.tsx
│   ├── features/
│   │   ├── auth/
│   │   │   ├── components/
│   │   │   │   └── login-form.tsx
│   │   │   ├── hooks/
│   │   │   │   └── use-login.ts
│   │   │   ├── services/
│   │   │   │   └── auth-client.ts
│   │   │   ├── schemas/
│   │   │   │   └── login-schema.ts
│   │   │   └── types.ts
│   │   └── dashboard/
│   │       ├── components/
│   │       ├── hooks/
│   │       ├── services/
│   │       └── types.ts
│   ├── lib/
│   │   ├── api/
│   │   │   ├── client.ts
│   │   │   └── errors.ts
│   │   ├── env.ts
│   │   ├── logger.ts
│   │   └── utils.ts
│   ├── providers/
│   │   ├── app-provider.tsx
│   │   └── query-provider.tsx
│   ├── styles/
│   │   └── tokens.css
│   └── types/
│       ├── global.d.ts
│       └── next-auth.d.ts
├── tests/
│   ├── e2e/
│   │   └── auth.spec.ts
│   └── unit/
│       └── components/
├── next.config.ts
├── package.json
├── postcss.config.js
├── tailwind.config.ts
└── tsconfig.json
```

- **`/public`**: 静的ファイルを配置します。画像、favicon、OGP 画像など、ビルド処理を通さず配信するアセットを管理します。
- **`/src/app`**: Next.js App Router のルート、レイアウト、ページ、Route Handler を配置します。URL 構造とレンダリング境界を表現する場所であり、機能ロジックはできるだけ `features` や `lib` に委譲します。
- **`/src/app/(auth)`**: 認証関連画面をルートグループとしてまとめます。URL に影響しない UI 境界を作り、ログイン前後のレイアウトを分離します。
- **`/src/app/(dashboard)`**: 認証後の業務画面をまとめます。共通サイドバーやヘッダーを持つダッシュボード系レイアウトを閉じ込めます。
- **`/src/app/api`**: Next.js 側で必要な軽量 Route Handler を配置します。基本的な業務 API は `apps/api` に置き、ここにはヘルスチェック、Webhook 受信補助、BFF 的な薄い処理のみを置きます。
- **`/src/components`**: 複数機能で再利用する UI コンポーネントを配置します。業務ドメイン固有の状態や API 呼び出しは持たせず、見た目と基本的な振る舞いに責務を限定します。
- **`/src/components/ui`**: Button、Dialog、Input などのプリミティブ UI を配置します。デザインシステムの基礎となるため、依存先は最小限にします。
- **`/src/components/layout`**: アプリケーション全体で使うヘッダー、ナビゲーション、サイドバーなどの構造コンポーネントを配置します。
- **`/src/features`**: 認証、ダッシュボード、設定などの機能単位で UI、hooks、サービス、スキーマ、型をカプセル化します。機能ごとの変更範囲を閉じ、スケール時の見通しを保つために導入します。
- **`/src/features/*/components`**: その機能でのみ使う画面部品を配置します。共有化が必要になった場合だけ `src/components` へ昇格します。
- **`/src/features/*/hooks`**: その機能固有の React hooks を配置します。フォーム状態、クエリ状態、UI 状態などを機能内に閉じます。
- **`/src/features/*/services`**: API クライアント呼び出しやユースケース寄りの処理を配置します。UI から通信処理を分離し、テストしやすくします。
- **`/src/features/*/schemas`**: Zod などによるフォーム入力、検索条件、API レスポンスの検証スキーマを配置します。
- **`/src/lib`**: アプリ全体で使う非 UI の基盤処理を配置します。API クライアント、環境変数、ロガー、日付処理、汎用ユーティリティなどを管理します。
- **`/src/providers`**: React Context、Query Client、認証セッションなど、アプリ全体へ注入する provider を配置します。
- **`/src/styles`**: Tailwind の拡張、CSS 変数、デザイントークンなど、グローバルなスタイル定義を配置します。
- **`/src/types`**: Next.js や外部ライブラリ拡張を含む、Web アプリ固有の型定義を配置します。共通型は `apps/packages/types` に置きます。
- **`/tests`**: Web 層のユニットテスト、コンポーネントテスト、E2E テストを配置します。ユーザー操作やページ遷移の検証をアプリ単位で管理します。

---

## 3. バックエンドAPI層 (`/apps/api`)

```text
/apps/api
├── src/
│   ├── app.ts
│   ├── server.ts
│   ├── config/
│   │   ├── env.ts
│   │   └── server-config.ts
│   ├── plugins/
│   │   ├── cors.ts
│   │   ├── jwt.ts
│   │   ├── prisma.ts
│   │   └── sensible.ts
│   ├── routes/
│   │   ├── index.ts
│   │   ├── health/
│   │   │   ├── health.controller.ts
│   │   │   ├── health.routes.ts
│   │   │   └── health.schema.ts
│   │   └── users/
│   │       ├── users.controller.ts
│   │       ├── users.routes.ts
│   │       └── users.schema.ts
│   ├── controllers/
│   │   └── base-controller.ts
│   ├── services/
│   │   ├── auth.service.ts
│   │   └── users.service.ts
│   ├── repositories/
│   │   └── users.repository.ts
│   ├── schemas/
│   │   ├── error.schema.ts
│   │   └── pagination.schema.ts
│   ├── hooks/
│   │   ├── auth-hook.ts
│   │   └── request-context-hook.ts
│   ├── lib/
│   │   ├── errors.ts
│   │   ├── logger.ts
│   │   └── response.ts
│   └── types/
│       ├── fastify.d.ts
│       └── request-context.ts
├── tests/
│   ├── integration/
│   │   └── users.routes.test.ts
│   └── unit/
│       └── users.service.test.ts
├── package.json
└── tsconfig.json
```

- **`/src/app.ts`**: Fastify インスタンスの生成、プラグイン登録、ルート登録を行います。テストからも import しやすいよう、listen 処理は `server.ts` に分離します。
- **`/src/server.ts`**: 実際に HTTP サーバーを起動するエントリーポイントです。環境変数を読み込み、ポートやホストを決定します。
- **`/src/config`**: API サーバー固有の設定を配置します。共通環境変数定義は `apps/config` を参照し、この層では Fastify 起動に必要な設定へ変換します。
- **`/src/plugins`**: Fastify plugin を配置します。CORS、JWT、Prisma、ロギング、エラーハンドリングなど、アプリ全体に差し込む横断的な機能を管理します。
- **`/src/routes`**: HTTP ルート定義を配置します。バージョニングやドメイン単位でディレクトリを分け、各 route ファイルは controller と schema を結び付ける薄い責務にします。
- **`/src/routes/*/*.controller.ts`**: リクエストから入力を取り出し、service を呼び出し、HTTP レスポンスへ変換します。業務ロジックは持たせません。
- **`/src/routes/*/*.schema.ts`**: Fastify の request/response schema を配置します。OpenAPI 生成や入力検証に使えるよう、ルートに近い場所で契約を定義します。
- **`/src/controllers`**: 複数 route で共通化する controller 基盤やレスポンス変換を配置します。機能固有 controller は原則として `routes` 配下に置きます。
- **`/src/services`**: ユースケースと業務ロジックを配置します。controller、repository、外部クライアントの間を調整し、トランザクションや権限判断などの中核処理を担います。
- **`/src/repositories`**: DB アクセスを抽象化します。Prisma Client への直接依存を閉じ込め、service が永続化の詳細を意識しないようにします。
- **`/src/schemas`**: ページネーション、エラー、共通レスポンスなど、複数 route で使う schema を配置します。
- **`/src/hooks`**: Fastify hook を配置します。認証、認可、リクエストコンテキスト、監査ログなど、リクエストライフサイクルに関わる処理を管理します。
- **`/src/lib`**: API 層で使う共通処理を配置します。エラー型、ロガー、レスポンス整形、外部サービスの薄いクライアントなどを管理します。
- **`/src/types`**: Fastify の型拡張、リクエストコンテキスト、API 層固有の型を配置します。フロントや worker と共有すべき契約型は `apps/packages/types` に置きます。
- **`/tests`**: API 層の unit/integration テストを配置します。service 単体、route の HTTP 契約、plugin 登録、DB 連携を分けて検証します。

---

## 4. 共通パッケージ層 (`/apps/config`, `/apps/packages`)

```text
/apps
├── config/
│   ├── env/
│   │   ├── client.ts
│   │   ├── server.ts
│   │   └── schemas.ts
│   ├── eslint/
│   │   └── base.config.js
│   ├── typescript/
│   │   ├── base.json
│   │   ├── nextjs.json
│   │   └── node.json
│   ├── package.json
│   └── README.md
├── packages/
│   ├── types/
│   │   ├── src/
│   │   │   ├── api/
│   │   │   │   └── users.ts
│   │   │   ├── domain/
│   │   │   │   └── user.ts
│   │   │   └── index.ts
│   │   ├── package.json
│   │   └── tsconfig.json
│   ├── utils/
│   │   ├── src/
│   │   │   ├── date.ts
│   │   │   ├── object.ts
│   │   │   └── index.ts
│   │   ├── package.json
│   │   └── tsconfig.json
│   ├── db/
│   │   ├── prisma/
│   │   │   ├── migrations/
│   │   │   └── schema.prisma
│   │   ├── src/
│   │   │   ├── client.ts
│   │   │   └── index.ts
│   │   ├── package.json
│   │   └── tsconfig.json
│   └── logger/
│       ├── src/
│       │   ├── create-logger.ts
│       │   └── index.ts
│       ├── package.json
│       └── tsconfig.json
├── package.json
├── pnpm-lock.yaml
├── pnpm-workspace.yaml
└── turbo.json
```

- **`/apps/config`**: ワークスペース全体で共有する設定パッケージを配置します。環境変数スキーマ、ESLint 設定、TypeScript 設定など、各アプリが同じルールを参照するための基盤です。
- **`/apps/config/env`**: クライアント公開可能な環境変数とサーバー専用の環境変数を分離して定義します。Zod などで検証し、起動時の設定漏れを早期に検出します。
- **`/apps/config/eslint`**: Web、API、共通パッケージで使う ESLint のベース設定を配置します。各アプリは必要な差分だけ上書きします。
- **`/apps/config/typescript`**: `base`、`nextjs`、`node` など用途別の `tsconfig` を配置します。型チェックの方針を一元化し、設定重複を避けます。
- **`/apps/packages`**: アプリケーション間で共有するライブラリを配置します。各パッケージは独立した `package.json` を持ち、Turborepo の依存グラフに乗せます。
- **`/apps/packages/types`**: API 契約、ドメイン型、DTO など共有型を配置します。Web と API の型ずれを防ぎ、境界で使うデータ構造を明示します。
- **`/apps/packages/types/src/api`**: HTTP API の request/response 型を配置します。OpenAPI や schema 生成と連携させる場合もこの責務に寄せます。
- **`/apps/packages/types/src/domain`**: User、Organization、Task など、アプリ全体で意味が共有されるドメイン型を配置します。
- **`/apps/packages/utils`**: 日付、オブジェクト操作、文字列処理など、ドメイン非依存の小さなユーティリティを配置します。肥大化を避けるため、業務ロジックは置きません。
- **`/apps/packages/db`**: Prisma schema、migration、Prisma Client の生成と公開を担います。DB モデルを API や他パッケージから直接ばらばらに管理しないための境界です。
- **`/apps/packages/db/prisma`**: `schema.prisma` と migrations を配置します。DB スキーマ変更はこのパッケージで管理し、生成物は `src/client.ts` から公開します。
- **`/apps/packages/logger`**: Web、API、worker 連携ログなどで共通利用できるロガー生成処理を配置します。出力形式、ログレベル、トレース ID の扱いを統一します。
- **`/apps/package.json`**: pnpm workspace のルート package として、Turborepo コマンド、共通 devDependencies、ワークスペース全体の scripts を定義します。
- **`/apps/pnpm-workspace.yaml`**: `web`、`api`、`config`、`packages/*` を workspace として登録します。catalog を使う場合は依存バージョンもここで統制します。
- **`/apps/turbo.json`**: build、lint、test、typecheck などのタスク依存関係とキャッシュポリシーを定義します。モノレポ内の変更範囲に応じた効率的な実行を実現します。

---

## 5. タスク実行ワーカー層 (`/worker`)

```text
/worker
├── app/
│   ├── main.py
│   ├── api/
│   │   ├── routes/
│   │   │   ├── health.py
│   │   │   └── jobs.py
│   │   └── dependencies.py
│   ├── core/
│   │   ├── config.py
│   │   ├── logging.py
│   │   └── security.py
│   ├── tasks/
│   │   ├── definitions/
│   │   │   ├── image_processing.py
│   │   │   └── report_generation.py
│   │   ├── queue.py
│   │   ├── scheduler.py
│   │   └── runner.py
│   ├── services/
│   │   ├── job_service.py
│   │   └── notification_service.py
│   ├── integrations/
│   │   ├── external_api/
│   │   │   ├── client.py
│   │   │   └── schemas.py
│   │   └── storage/
│   │       ├── client.py
│   │       └── paths.py
│   ├── repositories/
│   │   └── job_repository.py
│   ├── schemas/
│   │   ├── job.py
│   │   └── health.py
│   └── utils/
│       ├── retry.py
│       └── time.py
├── tests/
│   ├── integration/
│   │   └── test_jobs_api.py
│   └── unit/
│       ├── test_job_service.py
│       └── test_tasks.py
├── pyproject.toml
├── README.md
└── uv.lock
```

- **`/app/main.py`**: FastAPI アプリケーションの生成、router 登録、ミドルウェア設定を行うエントリーポイントです。
- **`/app/api`**: worker の HTTP インターフェースを配置します。ジョブ投入、状態確認、ヘルスチェックなど、外部から呼び出される API を管理します。
- **`/app/api/routes`**: FastAPI の router を機能別に配置します。各 route はリクエスト検証と service 呼び出しに集中し、重い処理は `tasks` や `services` へ委譲します。
- **`/app/api/dependencies.py`**: FastAPI の Depends で使う依存注入を定義します。設定、認証、DB セッション、外部クライアントなどを route から切り離します。
- **`/app/core`**: worker 全体の基盤設定を配置します。環境変数、ロギング、セキュリティ、起動時初期化など、横断的に使う処理をまとめます。
- **`/app/tasks`**: 非同期または重いタスクの定義、実行、スケジューリング、キュー接続を配置します。API 層と実処理を分離し、将来的に Celery、RQ、Arq、独自キューへ移行しやすくします。
- **`/app/tasks/definitions`**: 画像処理、レポート生成、外部同期など、個別タスクの実装を配置します。入出力の型と副作用を明確にし、タスク単位でテストできるようにします。
- **`/app/tasks/queue.py`**: キューへの enqueue/dequeue、ジョブ ID 発行、優先度設定などを扱います。キュー実装の詳細を service から隠します。
- **`/app/tasks/scheduler.py`**: 定期実行や遅延実行のスケジュール定義を配置します。cron 的な処理を route や service へ混在させないための場所です。
- **`/app/tasks/runner.py`**: タスク実行の共通制御を配置します。リトライ、タイムアウト、ログ、失敗時通知など、各タスクに共通する実行ルールを扱います。
- **`/app/services`**: worker 内のユースケースを配置します。ジョブ作成、進捗更新、通知、成果物保存など、タスクと repository、外部連携を調整します。
- **`/app/integrations`**: 外部 API、ストレージ、メッセージング、LLM などの外部システム連携を配置します。クライアント、認証、リクエスト/レスポンス schema を分離します。
- **`/app/repositories`**: DB や永続化ストアへのアクセスを抽象化します。ジョブ状態や成果物メタデータの読み書きを service から分離します。
- **`/app/schemas`**: Pydantic モデルを配置します。API 入出力、タスク入力、ジョブ状態などの検証可能なデータ構造を定義します。
- **`/app/utils`**: リトライ、時刻処理、軽量なヘルパーなど、worker 内で再利用する汎用処理を配置します。業務判断を含む処理は `services` に置きます。
- **`/tests`**: worker の unit/integration テストを配置します。タスク定義、service、API route、外部連携の mock を分けて検証します。
- **`/pyproject.toml`**: Python パッケージ定義、依存関係、pytest、ruff、mypy などの設定を管理します。
- **`/uv.lock`**: uv によって解決された依存関係を固定します。再現性のある worker 環境を維持するために管理します。

## 6. 実行プロセス

1. ルートの `docker-compose.yml` または devcontainer で、`web`、`api`、`worker`、DB、キューなどの開発サービスを起動します。
2. TypeScript 系は `/apps` を pnpm workspace のルートとして扱い、`pnpm --filter @repo/web dev`、`pnpm --filter @repo/api dev` のようにサービス単位で実行します。
3. Turborepo では `build`、`lint`、`test`、`typecheck` をタスクとして定義し、変更された package と依存先だけを効率的に検証します。
4. Python worker は `/worker` を uv 管理の独立サービスとして扱い、`uv run uvicorn app.main:app --reload` のように起動します。
5. DB schema と Prisma Client は `/apps/packages/db` に集約し、API からは package import 経由で利用します。
6. 環境変数は `/apps/config/env` と `/worker/app/core/config.py` で検証し、クライアント公開可能な値とサーバー専用の値を明確に分離します。
7. 新機能を追加する場合は、Web は `src/features/<feature>`、API は `src/routes/<resource>` と `src/services`、worker は `app/tasks/definitions` と `app/services` を中心に変更し、責務が混ざらないようにします。
