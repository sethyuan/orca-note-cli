import '../command_context.dart';
import '../tool_command.dart';
import '../tool_metadata.dart';

OrcaToolCommand createSearchSemanticCommand(OrcaNoteCommandContext context) {
  return OrcaToolCommand(
    context: context,
    metadata: const ToolMetadata(
      name: 'search_semantic',
      title: 'Semantic Search',
      summary: 'Find blocks semantically related to a text.',
      description:
          'Searches the repository for blocks semantically related to the given text. The query text is embedded with the embedding service configured in Orca Note: pass a block\'s text (or a block together with its sub-blocks) to look up similar blocks, or any other text to search in that direction. Results are ranked by similarity, carry their similarity score, and only cover blocks that are already in the repository\'s insights index. A block whose text matches the query is a candidate like any other.',
      notFoundHint:
          'search_semantic was not offered by the running Orca Note app. Update Orca Note to a version that provides this tool; once it is available the tool itself reports unconfigured / unconsented / rebuild-needed when insights are not ready.',
      fields: <ToolFieldMetadata>[
        ToolFieldMetadata(
          name: 'repoId',
          description: 'The repository ID.',
          required: true,
          providedByRepoFlag: true,
        ),
        ToolFieldMetadata(
          name: 'query',
          description:
              'The text to search for semantically: a block\'s text, a block and its sub-blocks, or any other text. Trimmed and capped at 4,000 characters.',
          required: true,
        ),
        ToolFieldMetadata(
          name: 'limit',
          description:
              'Maximum number of results to return (1-20). Defaults to 10.',
          required: false,
        ),
      ],
      requiredFields: <String>['repoId', 'query'],
      sections: <ToolSectionMetadata>[
        ToolSectionMetadata(
          title: 'Input shape',
          body:
              '{\n'
              '  "query": "backup and restore plan",\n'
              '  "limit": 10\n'
              '}',
        ),
        ToolSectionMetadata(
          title: 'Success output',
          body:
              '{\n'
              '  "success": true,\n'
              '  "repoId": "my-repo",\n'
              '  "state": "ok",\n'
              '  "query": {\n'
              '    "text": "<query snippet, up to 160 characters>",\n'
              '    "length": 22\n'
              '  },\n'
              '  "results": [\n'
              '    {\n'
              '      "id": 234,\n'
              '      "text": "<block text>",\n'
              '      "score": 0.71,\n'
              '      "pageId": 900,\n'
              '      "pageName": "Project Roadmap"\n'
              '    }\n'
              '  ]\n'
              '}',
        ),
        ToolSectionMetadata(
          title: 'Result fields',
          body:
              '- results: ordered by similarity (highest first); at most limit entries.\n'
              '- id: block ID of the related block.\n'
              '- text: the block\'s own text.\n'
              '- score: similarity between the query and the block (0-1).\n'
              '- pageId / pageName: the containing page or journal; omitted when the block is not under any page.\n'
              '- query: the trimmed query that was embedded (text is a one-line snippet, length is its character count, capped at 4000).',
        ),
        ToolSectionMetadata(
          title: 'Empty results',
          body:
              '- No sufficiently related block: "state": "ok" with "results": [].\n'
              '- Blank query (empty or whitespace only): "state": "empty-query" with "results": [] and no embedding request.',
        ),
        ToolSectionMetadata(
          title: 'Unavailable states (success: false, tool error)',
          body:
              '- "unconfigured": no embedding model / service is configured in Orca Note settings.\n'
              '- "unconsented": the insights index is not enabled for this repository (the user has to enable it in Orca Note first).\n'
              '- "rebuild-needed": the embedding model or service changed and the insights index must be rebuilt in Orca Note.\n'
              '- "error": the embedding request failed; error carries the message and kind / status when known.\n'
              'The command exits with code 1 and prints the payload.',
        ),
        ToolSectionMetadata(
          title: 'Notes',
          body:
              '- Requires Orca Note to have the insights feature configured and enabled for the repository (see the Insights tab / AI settings).\n'
              '- The query text (trimmed, capped at 4,000 characters) is sent to the configured embedding service unless its vector is already cached (the same query is never embedded twice while cached); the repository\'s insights consent covers this.\n'
              '- Results match against the vectors stored by the last insights index run: a block whose text changed since then keeps its old vector (its returned text is the current one), and new blocks are not candidates until the index runs over them. This tool never indexes.',
        ),
      ],
      examples: <ToolExample>[
        ToolExample(
          description: 'Find blocks related to a piece of text.',
          command:
              "orcanote search_semantic --repo my-repo --input '{\"query\":\"backup and restore plan\"}'",
        ),
        ToolExample(
          description: 'Return at most 5 results and keep the raw JSON.',
          command:
              "orcanote search_semantic --repo my-repo --input '{\"query\":\"backup\",\"limit\":5}' --json",
        ),
      ],
    ),
  );
}
