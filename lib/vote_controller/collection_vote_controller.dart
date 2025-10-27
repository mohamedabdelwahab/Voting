import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:voting/models/district.dart';
import 'package:voting/models/collection_vote.dart';
import 'package:voting/vote_controller/save_event.dart';
import 'package:voting/models/candidate_collection.dart';

/// Controller for collection (list-based) voting.
///
/// This controller writes ballots to a dedicated Hive box per
/// government+district using the key pattern:
///   col_votes_<governmentId>_<districtId>
/// If [District.governmentId] is empty (legacy), it falls back to:
///   col_votes_<districtId>
///
/// Each stored [CollectionVote] may represent:
/// - Valid ballot: [collectionId] contains the selected list and [isInvalid] is false.
/// - Invalid ballot: [isInvalid] is true and [collectionId] may be empty.
class CollectionVoteController extends ChangeNotifier {
  // ----- Persisted settings keys -----
  late final String _storageKey; // Hive box key holding CollectionVote records
  late final String _voteIdKey; // Key under 'settings' for last used vote id
  late final String _votersCountKey; // Key under 'settings' for total voters

  // ----- Hive box -----
  Box<CollectionVote>? _box;

  // ----- UI state -----
  SaveEvent _saveState = SaveEvent.idle;
  SaveEvent get saveState => _saveState;
  bool get isSaving => _saveState == SaveEvent.saving;

  // Sequence id persisted per district to guarantee unique ids
  int _lastVoteId = 0;

  // Total registered voters (stored in settings box)
  int _totalRegisteredVoters = 0;
  int get totalRegisteredVoters => _totalRegisteredVoters;

  // Map collection id -> collection name for UI resolution
  late final Map<String, String> _collectionNames;

  CollectionVoteController(District district, {String? governmentId}) {
    final gov = (governmentId != null && governmentId.isNotEmpty)
        ? governmentId
        : (district.governmentId);
    final hasGov = (gov.isNotEmpty);

    // Compose storage and settings keys with backward-compatible fallback
    _storageKey = hasGov
        ? 'col_votes_${gov}_${district.identifier}'
        : 'col_votes_${district.identifier}';
    _voteIdKey = hasGov
        ? 'col_lastVoteId_${gov}_${district.identifier}'
        : 'col_lastVoteId_${district.identifier}';
    _votersCountKey = hasGov
        ? 'col_totalVoters_${gov}_${district.identifier}'
        : 'col_totalVoters_${district.identifier}';

    // Build a lookup for collection names from the district data
    final colls = district.candidateCollections ?? const <CandidateCollection>[];
    _collectionNames = {for (final c in colls) c.id: c.name};
  }

  /// Global mode: app-wide collection voting, not tied to any district/government.
  /// Uses fixed global storage keys and provided collections for name lookup.
  CollectionVoteController.global(List<CandidateCollection> collections) {
    _storageKey = 'col_votes_global';
    _voteIdKey = 'col_lastVoteId_global';
    _votersCountKey = 'col_totalVoters_global';

    _collectionNames = {for (final c in collections) c.id: c.name};
  }

  /// Open the underlying box and load persisted counters.
  Future<void> init() async {
    _box = await Hive.openBox<CollectionVote>(_storageKey);
    final settings = Hive.box<dynamic>('settings');
    _lastVoteId = settings.get(_voteIdKey, defaultValue: 0) as int;
    _totalRegisteredVoters =
        settings.get(_votersCountKey, defaultValue: 0) as int;
    notifyListeners();
  }

  // ------------------------- Queries -------------------------

  /// Snapshot of all ballots in the box.
  List<CollectionVote> get allVotes => _box?.values.toList() ?? [];

  int get totalVotes => allVotes.length;
  int get invalidVotes => allVotes.where((v) => v.isInvalid).length;
  int get validVotes => totalVotes - invalidVotes;

  /// Aggregate counts per collection id across all valid ballots.
  Map<String, int> get collectionVoteCounts {
    final counts = <String, int>{};
    for (final v in allVotes.where((v) => !v.isInvalid)) {
      final id = v.collectionId;
      counts[id] = (counts[id] ?? 0) + 1;
    }
    return counts;
  }

  /// Expose available collection IDs for UI rendering
  List<String> get collectionIds => _collectionNames.keys.toList();

  /// Resolve a human-readable name for a given collection id
  String nameFor(String id) => _collectionNames[id] ?? id;

  // ------------------------- Mutations -------------------------

  /// Update the number of registered voters in the settings box.
  Future<void> updateTotalRegisteredVoters(int newValue) async {
    _totalRegisteredVoters = newValue;
    await Hive.box<dynamic>('settings').put(_votersCountKey, newValue);
    notifyListeners();
  }

  /// Record a valid collection ballot for [collectionId].
  Future<void> saveCollectionVote(String collectionId) async {
    _saveState = SaveEvent.saving;
    notifyListeners();
    try {
      _lastVoteId++;
      await _box?.add(CollectionVote(id: _lastVoteId, collectionId: collectionId));
      await Hive.box('settings').put(_voteIdKey, _lastVoteId);
      _saveState = SaveEvent.success;
    } catch (_) {
      _saveState = SaveEvent.failure;
    } finally {
      notifyListeners();
    }
  }

  /// Add a new invalid ballot.
  Future<void> addInvalid() async {
    _saveState = SaveEvent.saving;
    notifyListeners();
    try {
      _lastVoteId++;
      await _box?.add(CollectionVote(id: _lastVoteId, collectionId: '', isInvalid: true));
      await Hive.box('settings').put(_voteIdKey, _lastVoteId);
      _saveState = SaveEvent.success;
    } catch (_) {
      _saveState = SaveEvent.failure;
    } finally {
      notifyListeners();
    }
  }

  /// Delete the vote at [index] from the box.
  Future<void> deleteVote(int index) async {
    await _box?.deleteAt(index);
    notifyListeners();
  }

  /// Set the total number of invalid ballots to [targetCount].
  Future<void> setInvalidVotes(int targetCount) async {
    _saveState = SaveEvent.saving;
    notifyListeners();
    try {
      final invalids = allVotes.where((v) => v.isInvalid).toList();
      final current = invalids.length;
      if (targetCount == current) {
        _saveState = SaveEvent.success;
        return;
      } else if (targetCount < current) {
        await _removeInvalids(invalids, current - targetCount);
      } else {
        await _addInvalids(targetCount - current);
      }
      _saveState = SaveEvent.success;
    } catch (_) {
      _saveState = SaveEvent.failure;
    } finally {
      notifyListeners();
    }
  }

  Future<void> _removeInvalids(List<CollectionVote> invalids, int count) async {
    for (final v in invalids.take(count)) {
      await _box?.delete(v.key);
    }
  }

  Future<void> _addInvalids(int count) async {
    for (int i = 0; i < count; i++) {
      _lastVoteId++;
      await _box?.add(CollectionVote(id: _lastVoteId, collectionId: '', isInvalid: true));
    }
    await Hive.box('settings').put(_voteIdKey, _lastVoteId);
  }
}
