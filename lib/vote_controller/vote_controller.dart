import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';
import 'package:voting/models/candidate.dart';
import 'package:voting/models/district.dart';
import 'package:voting/models/vote_models.dart';
import 'package:voting/vote_controller/save_event.dart';

// SaveEvent is defined in save_event.dart and shared across controllers

/// Controller for legacy and hybrid voting (single candidate, multi-seat, and
/// collection-based ballots stored in one `Vote` model).
///
/// Storage design (Hive):
/// - Votes are written to box key composed from government+district when
///   available, e.g. `votes_<governmentId>_<districtId>`, otherwise legacy
///   `votes_<districtId>`.
/// - Settings box holds counters per same composition for: last vote id and
///   total registered voters.
class VoteController extends ChangeNotifier {
  // Settings keys (under the shared `settings` box)
  late final String _votersCountKey;
  int _totalRegisteredVoters = 0;

  // Add getter
  int get totalRegisteredVoters => _totalRegisteredVoters;

  // Primary storage box key for `Vote` records, and the last id key
  late final String _storageKey;
  late final String _voteIdKey;
  final int seats;
  final List<Candidate> candidates;
  final Map<String, Candidate> _byId;
  Box<Vote>? _box;

  SaveEvent _saveState = SaveEvent.idle;
  SaveEvent get saveState => _saveState;
  bool get isSaving => _saveState == SaveEvent.saving;

  int _lastVoteId = 0; // persisted per district for unique ids

  /// Build a controller for a specific [district].
  /// Optionally override [governmentId] for scenarios where a district belongs
  /// to a known government that isn't yet saved on the district model.
  VoteController(District district, {String? governmentId})
      : seats = district.seats,
        candidates = district.candidates,
        _byId = {for (final c in district.candidates) c.id: c},
        // Compose storage keys with backward-compatible fallback
        _storageKey = governmentId != null && governmentId.isNotEmpty
            ? 'votes_${governmentId}_${district.identifier}'
            : (district.governmentId.isNotEmpty
                ? 'votes_${district.governmentId}_${district.identifier}'
                : 'votes_${district.identifier}'),
        _voteIdKey = governmentId != null && governmentId.isNotEmpty
            ? 'lastVoteId_${governmentId}_${district.identifier}'
            : (district.governmentId.isNotEmpty
                ? 'lastVoteId_${district.governmentId}_${district.identifier}'
                : 'lastVoteId_${district.identifier}')
        ,
        _votersCountKey = governmentId != null && governmentId.isNotEmpty
            ? 'totalVoters_${governmentId}_${district.identifier}'
            : (district.governmentId.isNotEmpty
                ? 'totalVoters_${district.governmentId}_${district.identifier}'
                : 'totalVoters_${district.identifier}') {
    _totalRegisteredVoters = 0;
  }

  /// Open the underlying votes box and load persisted counters.
  Future<void> init() async {
    _box = await Hive.openBox<Vote>(_storageKey);

    final settingsBox = Hive.box<dynamic>('settings');
    _lastVoteId = settingsBox.get(_voteIdKey, defaultValue: 0) as int;

    // Load saved registered voters count
    _totalRegisteredVoters =
        settingsBox.get(_votersCountKey, defaultValue: _totalRegisteredVoters)
            as int;

    notifyListeners();
  }

  /// Update the number of registered voters for this district.
  Future<void> updateTotalRegisteredVoters(int newValue) async {
    _totalRegisteredVoters = newValue;

    // Persist to shared settings box
    final settingsBox = Hive.box<dynamic>('settings');
    await settingsBox.put(_votersCountKey, newValue);

    notifyListeners();
  }

  /// Snapshot of all votes stored in the box.
  List<Vote> get allVotes => _box?.values.toList() ?? [];

  /// Human-readable name for a candidate id; returns id if not found.
  String nameFor(String id) => _byId[id]?.name ?? id;

  int get totalVotes => allVotes.length;
  int get invalidVotes => allVotes.where((v) => v.isInvalid).length;
  int get validVotes => totalVotes - invalidVotes;

  /// Aggregate per-candidate counts from valid votes (multi-seat and single).
  Map<String, int> get candidateVoteCounts {
    final counts = {for (var c in candidates) c.id: 0};
    for (final v in allVotes.where((v) => !v.isInvalid)) {
      if (v.selectedCandidateIds != null && v.selectedCandidateIds!.isNotEmpty) {
        for (final id in v.selectedCandidateIds!) {
          counts[id] = (counts[id] ?? 0) + 1;
        }
      } else if ((v.candidateId ?? '').isNotEmpty) {
        final id = v.candidateId!;
        counts[id] = (counts[id] ?? 0) + 1;
      }
      // Votes with collectionId only do not affect per-candidate counts
    }
    return counts;
  }

  /// Record a single-seat ballot for [candidateId].
  void increment(String candidateId) {
    _saveVote(candidateId);
  }

  /// Remove the most recent single-seat ballot recorded for [candidateId].
  void decrement(String candidateId) {
    _removeLastVoteForCandidate(candidateId);
  }

  /// Internal helper that writes a single-candidate [Vote] and advances id.
  Future<void> _saveVote(String candidateId) async {
    _saveState = SaveEvent.saving;
    notifyListeners();

    try {
      _lastVoteId++; // new unique ID
      await _box?.add(Vote(id: _lastVoteId, candidateId: candidateId));
      await Hive.box('settings').put(_voteIdKey, _lastVoteId);

      _saveState = SaveEvent.success;
    } catch (ex) {
      _saveState = SaveEvent.failure;
    } finally {
      notifyListeners();
    }
  }

  /// Persist a multi-seat ballot containing all [candidateIds] as one record.
  Future<void> saveCandidateVotes(List<String> candidateIds) async {
    _saveState = SaveEvent.saving;
    notifyListeners();

    try {
      _lastVoteId++;
      await _box?.add(
        Vote(id: _lastVoteId, selectedCandidateIds: List.of(candidateIds)),
      );
      await Hive.box('settings').put(_voteIdKey, _lastVoteId);
      _saveState = SaveEvent.success;
    } catch (ex) {
      _saveState = SaveEvent.failure;
    } finally {
      notifyListeners();
    }
  }

  /// Persist a collection-based ballot referencing [collectionId].
  Future<void> saveCollectionVote(String collectionId) async {
    _saveState = SaveEvent.saving;
    notifyListeners();

    try {
      _lastVoteId++;
      await _box?.add(Vote(id: _lastVoteId, collectionId: collectionId));
      await Hive.box('settings').put(_voteIdKey, _lastVoteId);
      _saveState = SaveEvent.success;
    } catch (ex) {
      _saveState = SaveEvent.failure;
    } finally {
      notifyListeners();
    }
  }

  /// Delete the last single-seat vote for [candidateId] if any.
  void _removeLastVoteForCandidate(String candidateId) {
    final lastVote = allVotes.lastWhere(
      (vote) => (vote.candidateId == candidateId),
      orElse: () => Vote(id: 0, candidateId: ''),
    );

    if (lastVote.id != 0) {
      _box?.delete(lastVote.key); // Delete the vote from the box
      notifyListeners();
    }
  }

  /// Add a new invalid (spoiled) ballot.
  Future<void> addInvalid() async {
    _saveState = SaveEvent.saving;
    notifyListeners();

    try {
      _lastVoteId++;
      await _box?.add(Vote(id: _lastVoteId, candidateId: '', isInvalid: true));
      await Hive.box('settings').put(_voteIdKey, _lastVoteId);
      _saveState = SaveEvent.success;
    } catch (_) {
      _saveState = SaveEvent.failure;
    } finally {
      notifyListeners();
    }
  }

  /// Delete the vote at [index] from the box (index in natural order).
  ///
  /// This method does not affect the total number of invalid votes.
  Future<void> deleteVote(int index) async {
    await _box?.deleteAt(index);
    notifyListeners();
  }

  /// Adjust the total number of invalid ballots to [targetCount].
  ///
  /// This method will add or remove invalid votes as necessary to reach
  /// [targetCount]. It will not modify any valid votes.
  Future<void> setInvalidVotes(int targetCount) async {
    _saveState = SaveEvent.saving;
    notifyListeners();

    try {
      final currentInvalids = allVotes.where((v) => v.isInvalid).toList();
      final currentCount = currentInvalids.length;

      if (targetCount == currentCount) {
        _saveState = SaveEvent.success;
        notifyListeners();
        return;
      }

      if (targetCount < currentCount) {
        await _removeInvalids(currentInvalids, currentCount - targetCount);
      } else {
        await _addInvalids(targetCount - currentCount);
      }

      _saveState = SaveEvent.success;
    } catch (e) {
      _saveState = SaveEvent.failure;
    } finally {
      notifyListeners();
    }
  }

  /// Remove [count] invalid votes from [invalids] in insertion order.
  Future<void> _removeInvalids(List<Vote> invalids, int count) async {
    final toRemove = invalids.take(count);
    for (var v in toRemove) {
      await _box?.delete(v.key);
    }
  }

  /// Append [count] invalid votes and persist the last id.
  Future<void> _addInvalids(int count) async {
    for (int i = 0; i < count; i++) {
      _lastVoteId++;
      await _box?.add(Vote(id: _lastVoteId, candidateId: '', isInvalid: true));
    }
    await Hive.box('settings').put(_voteIdKey, _lastVoteId);
  }
}
