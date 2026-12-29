class ToolFieldMetadata {
  const ToolFieldMetadata({
    required this.name,
    required this.description,
    required this.required,
    this.providedByRepoFlag = false,
  });

  final String name;
  final String description;
  final bool required;
  final bool providedByRepoFlag;
}

class ToolExample {
  const ToolExample({required this.description, required this.command});

  final String description;
  final String command;
}

class ToolSectionMetadata {
  const ToolSectionMetadata({required this.title, required this.body});

  final String title;
  final String body;
}

class ToolMetadata {
  const ToolMetadata({
    required this.name,
    required this.title,
    required this.summary,
    required this.description,
    required this.fields,
    required this.requiredFields,
    required this.examples,
    this.sections = const <ToolSectionMetadata>[],
    this.notFoundHint,
  });

  final String name;
  final String title;
  final String summary;
  final String description;
  final List<ToolFieldMetadata> fields;
  final List<String> requiredFields;
  final List<ToolExample> examples;
  final List<ToolSectionMetadata> sections;

  /// Extra explanation printed when the app answers the tool does not exist.
  final String? notFoundHint;

  bool get requiresRepo {
    return fields.any(
      (field) => field.name == 'repoId' && field.providedByRepoFlag,
    );
  }

  Set<String> get fieldNames {
    return fields.map((field) => field.name).toSet();
  }
}
