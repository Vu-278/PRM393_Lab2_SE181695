class Work {
  final String id;
  final String title;
  final int publicationYear;
  final int citedByCount;
  final String doi;
  final String journalName;
  final List<String> authors;
  final String abstractText;

  Work({
    required this.id,
    required this.title,
    required this.publicationYear,
    required this.citedByCount,
    required this.doi,
    required this.journalName,
    required this.authors,
    required this.abstractText,
  });

  factory Work.fromJson(Map<String, dynamic> json) {
    // Reconstruct abstract
    final invertedIndex = json['abstract_inverted_index'] as Map<String, dynamic>?;
    final abstract = _reconstructAbstract(invertedIndex);

    // Get journal/source name
    String journal = 'Unknown Source';
    final primaryLocation = json['primary_location'] as Map<String, dynamic>?;
    if (primaryLocation != null) {
      final source = primaryLocation['source'] as Map<String, dynamic>?;
      if (source != null) {
        journal = source['display_name'] ?? 'Unknown Source';
      }
    }

    // Get authors
    final authorsList = <String>[];
    final authorships = json['authorships'] as List?;
    if (authorships != null) {
      for (var auth in authorships) {
        if (auth is Map<String, dynamic>) {
          final author = auth['author'] as Map<String, dynamic>?;
          if (author != null) {
            final name = author['display_name'] as String?;
            if (name != null && name.trim().isNotEmpty) {
              authorsList.add(name);
            }
          }
        }
      }
    }

    return Work(
      id: json['id'] ?? '',
      title: json['title'] ?? 'No Title',
      publicationYear: json['publication_year'] ?? 0,
      citedByCount: json['cited_by_count'] ?? 0,
      doi: json['doi'] ?? '',
      journalName: journal,
      authors: authorsList,
      abstractText: abstract,
    );
  }

  static String _reconstructAbstract(Map<String, dynamic>? invertedIndex) {
    if (invertedIndex == null || invertedIndex.isEmpty) {
      return 'No abstract available.';
    }
    try {
      int maxPos = 0;
      for (var positions in invertedIndex.values) {
        if (positions is List) {
          for (var pos in positions) {
            if (pos is int && pos > maxPos) {
              maxPos = pos;
            }
          }
        }
      }

      List<String?> words = List.filled(maxPos + 1, null);

      invertedIndex.forEach((word, positions) {
        if (positions is List) {
          for (var pos in positions) {
            if (pos is int && pos >= 0 && pos < words.length) {
              words[pos] = word;
            }
          }
        }
      });

      return words.where((w) => w != null).join(' ');
    } catch (e) {
      return 'Error reconstructing abstract.';
    }
  }
}
