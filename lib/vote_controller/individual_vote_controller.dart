import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:voting/models/candidate.dart';
import 'package:voting/models/district.dart';
import 'package:voting/models/individual_vote.dart';
import 'package:voting/vote_controller/save_event.dart';

/// Controller for individual (candidate-based) voting.
///
/// This controller persists ballots to a dedicated Hive box per
/// government+district using the key pattern:
///   ind_votes_<governmentId>_<districtId>
/// If [District.governmentId] is empty (legacy), it falls back to:
///   ind_votes_<districtId>
///
/// Each stored [IndividualVote] may represent:
/// - Single-seat: [candidateIds] contains exactly 1 id.
/// - Multi-seat: [candidateIds] contains multiple ids recorded in one ballot.
/// - Invalid ballot: [isInvalid] is true and [candidateIds] is empty.
class IndividualVoteController extends ChangeNotifier {
  // ----- Persisted settings keys -----
  late final String _storageKey; // Hive box key holding IndividualVote records
  late final String _voteIdKey; // Key under 'settings' for last used vote id
  late final String _votersCountKey; // Key under 'settings' for total voters

  // ----- District info -----
  final int seats; // Number of seats in this district (for UI/validation)
  final List<Candidate> candidates;
  final Map<String, Candidate> _byId;

  // ----- Hive box -----
  Box<IndividualVote>? _box;

  // ----- UI state -----
  SaveEvent _saveState = SaveEvent.idle;

  SaveEvent get saveState => _saveState;

  bool get isSaving => _saveState == SaveEvent.saving;

  // Sequence id persisted per district to guarantee unique ids
  int _lastVoteId = 0;

  // Total registered voters (stored in settings box)
  int _totalRegisteredVoters = 0;

  int get totalRegisteredVoters => _totalRegisteredVoters;

  IndividualVoteController(District district, {String? governmentId})
      : seats = district.seats,
        candidates = district.candidates,
        _byId = {for (final c in district.candidates) c.id: c} {
    final gov = (governmentId != null && governmentId.isNotEmpty)
        ? governmentId
        : (district.governmentId);
    final hasGov = (gov.isNotEmpty);

    // Compose storage and settings keys with backward-compatible fallback
    _storageKey = hasGov
        ? 'ind_votes_${gov}_${district.identifier}'
        : 'ind_votes_${district.identifier}';
    _voteIdKey = hasGov
        ? 'ind_lastVoteId_${gov}_${district.identifier}'
        : 'ind_lastVoteId_${district.identifier}';
    _votersCountKey = hasGov
        ? 'ind_totalVoters_${gov}_${district.identifier}'
        : 'ind_totalVoters_${district.identifier}';
  }

  /// Open the underlying box and load persisted counters.
  Future<void> init() async {
    _box = await Hive.openBox<IndividualVote>(_storageKey);
    final settings = Hive.box<dynamic>('settings');
    _lastVoteId = settings.get(_voteIdKey, defaultValue: 0) as int;
    _totalRegisteredVoters =
    settings.get(_votersCountKey, defaultValue: 0) as int;
    notifyListeners();
  }

  // ------------------------- Queries -------------------------

  /// Snapshot of all ballots in the box.
  List<IndividualVote> get allVotes => _box?.values.toList() ?? [];

  /// Human-readable candidate name for a given id.
  String nameFor(String id) => _byId[id]?.name ?? id;

  int get totalVotes => allVotes.length;

  int get invalidVotes =>
      allVotes
          .where((v) => v.isInvalid)
          .length;

  int get validVotes => totalVotes - invalidVotes;

  /// Aggregate counts per candidate across all valid ballots.
  Map<String, int> get candidateVoteCounts {
    final counts = {for (final c in candidates) c.id: 0};
    for (final v in allVotes.where((v) => !v.isInvalid)) {
      for (final id in v.candidateIds) {
        counts[id] = (counts[id] ?? 0) + 1;
      }
    }
    return counts;
  }

  // ------------------------- Mutations -------------------------

  /// Update the number of registered voters in the settings box.
  Future<void> updateTotalRegisteredVoters(int newValue) async {
    _totalRegisteredVoters = newValue;
    await Hive.box<dynamic>('settings').put(_votersCountKey, newValue);
    notifyListeners();
  }

  /// Record a single-seat ballot for [candidateId].
  Future<void> increment(String candidateId) async =>
      saveCandidateVotes(<String>[candidateId]);

  /// Remove the last single-seat ballot that exactly matches [candidateId].
  Future<void> decrement(String candidateId) async {
    final reversed = allVotes.reversed;
    final last = reversed.firstWhere(
          (v) =>
      !v.isInvalid && v.candidateIds.length == 1 &&
          v.candidateIds[0] == candidateId,
      orElse: () => IndividualVote(id: -1, candidateIds: <String>[]),
    );
    if (last.id != -1) {
      await _box?.delete(last.key);
      notifyListeners();
    }
  }

  /// Persist a multi-seat ballot containing all [candidateIds].
  Future<void> saveCandidateVotes(List<String> candidateIds) async {
    _saveState = SaveEvent.saving;
    notifyListeners();
    try {
      _lastVoteId++;
      await _box?.add(
          IndividualVote(id: _lastVoteId, candidateIds: List.of(candidateIds)));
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
      await _box?.add(
        IndividualVote(
            id: _lastVoteId, candidateIds: const <String>[], isInvalid: true),
      );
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

  Future<void> _removeInvalids(List<IndividualVote> invalids, int count) async {
    for (final v in invalids.take(count)) {
      await _box?.delete(v.key);
    }
  }

  Future<void> _addInvalids(int count) async {
    for (int i = 0; i < count; i++) {
      _lastVoteId++;
      await _box?.add(
        IndividualVote(
            id: _lastVoteId, candidateIds: const <String>[], isInvalid: true),
      );
    }
    await Hive.box('settings').put(_voteIdKey, _lastVoteId);
  }
}