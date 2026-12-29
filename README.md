# orca-note-cli

A CLI wrapper around the Orca Note MCP server. The published executable name is `orcanote`.

## Configuration

If you are using macOS, remove the quarantine attribute from the downloaded `orcanote` binary before running it:

```sh
xattr -r -d com.apple.quarantine orcanote
```

Orca Note MCP uses Streamable HTTP with a Bearer token.

Configure the token once:

```sh
orcanote config set-token <token>
```

The token is stored in:

```text
~/.config/orcanote/config.json
```

On Windows the CLI falls back to `APPDATA\orcanote\config.json`.

## Usage

Repository-scoped tools use this form:

```sh
orcanote <tool-name> --repo <repoId> --input '<json object>' [--json]
```

- `--repo` or `-r`: repository ID, mapped to the MCP argument `repoId`
- `--input`: JSON object string with the rest of the tool arguments
- `--json`: print the raw JSON payload instead of formatted text

Every date/time argument is a Unix timestamp in seconds (for example `1712707200`), in every tool. Millisecond timestamps are rejected by Orca Note with an error naming the field; run `parse_datetime` to turn a natural-language date into one. Each tool's help lists where a date is expected (`orcanote help <tool-name>`).

Date/time helper tools do not require `--repo`:

```sh
orcanote <tool-name> --input '<json object>' [--json]
```

Examples:

```sh
orcanote get_journal --repo my-repo
orcanote get_blocks_text --repo my-repo --input '{"blockIds":[12345]}'
orcanote parse_datetime --input '{"text":"next friday 9am"}'
orcanote query_blocks --repo my-repo --input '{"description":{"q":{"kind":100,"conditions":[{"kind":8,"text":"deadline"}]}}}' --json
orcanote search_semantic --repo my-repo --input '{"query":"backup and restore plan","limit":5}' --json
orcanote invoke_commands --repo my-repo --input '{"commands":[{"id":"core.editor.toggleTaskState","args":[1235]}]}'
```

## Help

Show root help and the available tools:

```sh
orcanote --help
```

Show detailed help for a specific tool:

```sh
orcanote get_blocks_text --help
orcanote query_blocks --help
```

## Available Tools

- `get_tags_and_pages`
- `get_page`
- `get_blocks_text`
- `get_journal`
- `parse_datetime`
- `query_blocks`
- `search_semantic`
- `insert_markdown`
- `move_blocks`
- `create_page`
- `delete_blocks`
- `insert_tags`
- `remove_tags`
- `create_tags`
- `s3_sync`
- `invoke_commands`

`search_semantic` finds blocks semantically related to a text: pass a block's text (or a block together with its sub-blocks) to look up similar blocks, or any other text to search in that direction. It needs Orca Note's Insights feature configured and enabled for the repository; until then it answers with `success: false` and a `state` of `unconfigured`, `unconsented` or `rebuild-needed` (see `orcanote help search_semantic`).

## Orca Note

Click here to visit [Orca Note](https://github.com/sethyuan/orca-note)
