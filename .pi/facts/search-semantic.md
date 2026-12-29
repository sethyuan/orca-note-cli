# `search_semantic` CLI 子命令 — 事实（已实施并验证；入参为文本查询）

> 状态：**已实施**，2026-12-29。桌面端工具契约见 `/Users/sethyuan/dev/orca-note/.pi/facts/mcp-search-semantic.md`（§1）与 `insight.md` §24。
> 历史：7483f26 首次加 `search_semantic`（`blockId`）；随后老板把 MCP 工具入参改为 **文本 `query`**，本仓同步适配（未发布新 tag，仍在 `1.7.0`）。

## 1. 子命令

```sh
orcanote search_semantic --repo <repoId> --input '{"query":"backup and restore plan"}' [--json]
orcanote search_semantic --repo <repoId> --input '{"query":"backup","limit":5}' --json
orcanote help search_semantic        # 或 orcanote search_semantic --help
```

- 字段：`repoId`（必填，`--repo`）／**`query`**（必填字符串：块文本、块+子树或任意文本；trim 后上限 4000 字）／`limit`（可选 1–20，默认 10）。未知字段、缺 `query` → `UsageException` 退出码 64。
- 输出：`ok` / `empty-query`（空白 query）为 `success:true`（退出 0）；`unconfigured` / `unconsented` / `rebuild-needed` / `error` 为 `success:false` + `state` + `error`（`error` 时带 `kind`/`status`），服务端 `isError:true` → CLI 打到 stderr、退出码 1（`tool_command.dart` `exitCodeFor` 既有逻辑）。`--json` 原样打印 payload；默认 `formatText` 足够（无自定义渲染）。
- `query` 回显：`{ "text": "<单行摘要 ≤160 字>", "length": <trim+截断后字符数> }`（替代原来的 `seed`）。

## 2. 改动清单（相对 7483f26）

| 文件 | 改动 |
|---|---|
| `lib/src/tools/search_semantic.dart` | 字段 `blockId` → **`query`**（required）；summary/description/notFoundHint 措辞改为文本查询；sections：Input shape（`{"query":"backup and restore plan","limit":10}`）、Success output（`query:{text,length}` + `results`）、Result fields（`query` 说明；`score` 是 query 与块的相似度）、Empty results（0 结果 `state:"ok"`；空白 query `state:"empty-query"` 0 请求）、Unavailable states（`unconfigured` 描述补 "model"）、Notes（查询文本 trim、上限 4000 字、同文本重复查询命中缓存不重复 embedding；仍只匹配上次索引的向量）；examples 改成文本查询 |
| `README.md` | Examples 行改为 `--input '{"query":"backup and restore plan","limit":5}' --json`；`search_semantic` 说明改为「按文本找语义相关块（块文本/块+子树/任意文本）」 |
| `skills/orcanote-cli/SKILL.md` | Tool Selection 的 `search_semantic` 行改为「blocks semantically related to a text query … `query` 可以是块文本、块+子树或任意文本」；Troubleshooting 的失败态条目补「需配置 embedding 模型与服务」与「空白 query → `success:true, state:"empty-query"` 零请求」 |
| `pubspec.yaml` / `lib/src/constants.dart` | **仍为 `1.7.0`**（`1.7.0` 尚未打 tag 发布——最新 tag `v1.5.0`；本次是对同一个未发布新工具契约的调整，按语义版本惯例并入 `1.7.0`，不再多 bump 一次） |
| `.pi/facts/search-semantic.md` | 本文件（按文本查询口径重写） |

`tool_registry.dart`、`tool_metadata.dart`（`notFoundHint`）、`tool_command.dart`、`.pi/facts/project-structure.md`、`CHANGELOG.md` 本轮无再改（上一轮已改）。

## 3. 验证（实跑）

- `dart analyze` → `No issues found!`
- `dart format --output=none --set-exit-if-changed lib bin` → 0 changed
- `dart run bin/orcanote.dart help search_semantic` → 字段/Input shape/Success output/Result fields/Empty results/Unavailable states/Notes/Examples 均为文本查询版
- 缺 `query`：`search_semantic --repo demo --input '{"limit":3}'` → `Missing required input field(s): query.`，退出码 64
- 真 CLI ↔ 隔离 app 冒烟（临时脚本已删，`HOME`/`ORCA_DATA_DIR` 隔离、`ORCA_E2E_HIDDEN=1`）：
  - `search_semantic --repo sample --input '{"query":"backup and restore plan"}'` → 退出码 1，`state: unconfigured` + `error: Insights is not configured for this repository. Configure an embedding model and service in Orca Note settings first.`
  - 同命令 `--json` → `{"success":false,"repoId":"sample","state":"unconfigured","error":…}`（退出 1）
  - `--input '{"query":"   "}' --json` → `{"success":true,"repoId":"sample","state":"empty-query","query":{"text":"","length":0},"results":[]}`（退出 0）
- 工具语义（分数/排序/缓存/空查询/截断/状态/多库）由桌面端 e2e `tests/e2e/mcp-search-semantic.spec.ts`（5 条全绿）覆盖。

## 4. 待知悉

- 没有引入 `package:test`（本仓无测试基建，沿用 analyze/format/help 冒烟 + 桌面端 e2e）。
- `limit` 范围只由桌面端 zod 校验；超范围会让服务端回 InvalidParams 错误（退出 1）。
