import 'package:flutter/material.dart';
import '../models/work.dart';
import '../services/openalex_api_service.dart';
import '../services/preferences_service.dart';

class AppState extends ChangeNotifier {
  String _apiKey = '';
  String get apiKey => _apiKey;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _error = '';
  String get error => _error;

  List<Work> _works = [];
  List<Work> get works => _works;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  // Initialize the state by loading API key from local storage
  Future<void> init() async {
    _apiKey = await PreferencesService.getApiKey();
    notifyListeners();
  }

  // Save the new API key
  Future<void> setApiKey(String key) async {
    _apiKey = key.trim();
    await PreferencesService.saveApiKey(_apiKey);
    notifyListeners();
  }

  // Clear current search results
  void clearSearch() {
    _works = [];
    _searchQuery = '';
    _error = '';
    _isLoading = false;
    notifyListeners();
  }

  // Perform search call to OpenAlex API
  Future<void> search(String query) async {
    final queryTrimmed = query.trim();
    if (queryTrimmed.isEmpty) return;

    _isLoading = true;
    _error = '';
    _searchQuery = queryTrimmed;
    _works = [];
    notifyListeners();

    try {
      final results = await OpenAlexApiService.searchWorks(
        queryTrimmed,
        apiKey: _apiKey,
      );
      _works = results;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  // --- Analytical Computations (Calculated Client-side) ---

  int get totalPublications => _works.length;

  double get averageCitations {
    if (_works.isEmpty) return 0.0;
    final total = _works.fold<int>(0, (sum, w) => sum + w.citedByCount);
    return total / _works.length;
  }

  int get mostActiveYear {
    if (_works.isEmpty) return 0;
    final yearCounts = <int, int>{};
    for (var w in _works) {
      if (w.publicationYear > 0) {
        yearCounts[w.publicationYear] = (yearCounts[w.publicationYear] ?? 0) + 1;
      }
    }
    if (yearCounts.isEmpty) return 0;
    return yearCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  String get topJournal {
    if (_works.isEmpty) return 'N/A';
    final counts = <String, int>{};
    for (var w in _works) {
      if (w.journalName.isNotEmpty && w.journalName != 'Unknown Source') {
        counts[w.journalName] = (counts[w.journalName] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return 'N/A';
    return counts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  String get topAuthor {
    if (_works.isEmpty) return 'N/A';
    final counts = <String, int>{};
    for (var w in _works) {
      for (var author in w.authors) {
        if (author.isNotEmpty) {
          counts[author] = (counts[author] ?? 0) + 1;
        }
      }
    }
    if (counts.isEmpty) return 'N/A';
    return counts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  Work? get mostInfluentialPaper {
    if (_works.isEmpty) return null;
    return _works.reduce((a, b) => a.citedByCount > b.citedByCount ? a : b);
  }

  // Returns publication count per year, sorted chronologically (ascending)
  Map<int, int> get publicationTrend {
    final trend = <int, int>{};
    for (var w in _works) {
      if (w.publicationYear > 0) {
        trend[w.publicationYear] = (trend[w.publicationYear] ?? 0) + 1;
      }
    }
    final sortedKeys = trend.keys.toList()..sort();
    return {for (var k in sortedKeys) k: trend[k]!};
  }

  // Returns a ranked list of journals and their publication counts (descending)
  List<MapEntry<String, int>> get topJournalsList {
    final counts = <String, int>{};
    for (var w in _works) {
      if (w.journalName.isNotEmpty && w.journalName != 'Unknown Source') {
        counts[w.journalName] = (counts[w.journalName] ?? 0) + 1;
      }
    }
    final list = counts.entries.toList();
    list.sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  // Returns a ranked list of authors and their publication counts (descending)
  List<MapEntry<String, int>> get topAuthorsList {
    final counts = <String, int>{};
    for (var w in _works) {
      for (var author in w.authors) {
        if (author.isNotEmpty) {
          counts[author] = (counts[author] ?? 0) + 1;
        }
      }
    }
    final list = counts.entries.toList();
    list.sort((a, b) => b.value.compareTo(a.value));
    return list;
  }
}
