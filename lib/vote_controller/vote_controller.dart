import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';
import 'package:voting/models/candidate.dart';
import 'package:voting/models/district.dart';
import 'package:voting/models/vote_models.dart';

enum SaveEvent { idle, saving, success, failure }

class VoteController extends ChangeNotifier {
  late final String _votersCountKey;
  int _totalRegisteredVoters = 0;

  // Add getter
  int get totalRegisteredVoters => _totalRegisteredVoters;

  late final String _storageKey;
  late final String _voteIdKey;
  final int seats;
  final List<Candidate> candidates;
  final Map<String, Candidate> _byId;
  Box<Vote>? _box;

  SaveEvent _saveState = SaveEvent.idle;
  SaveEvent get saveState => _saveState;
  bool get isSaving => _saveState == SaveEvent.saving;

  int _lastVoteId = 0;

  VoteController(District district)
    : seats = district.seats,
      candidates = district.candidates,
      _byId = {for (final c in district.candidates) c.id: c},
      _storageKey = 'votes_${district.identifier}',
      _voteIdKey = 'lastVoteId_${district.identifier}',
      _votersCountKey =
          'totalVoters_${district.identifier}' // Add this
          {
    // Initialize with district's registered voters if available
    _totalRegisteredVoters = 0;
  }

  Future<void> init() async {
    _box = await Hive.openBox<Vote>(_storageKey);

    final settingsBox = Hive.box<dynamic>('settings');
    _lastVoteId = settingsBox.get(_voteIdKey, defaultValue: 0) as int;

    // Load saved voters count if exists
    _totalRegisteredVoters =
        settingsBox.get(_votersCountKey, defaultValue: _totalRegisteredVoters)
            as int;

    notifyListeners();
  }

  // Add this method to update voters count
  Future<void> updateTotalRegisteredVoters(int newValue) async {
    _totalRegisteredVoters = newValue;

    // Save to persistent storage
    final settingsBox = Hive.box<dynamic>('settings');
    await settingsBox.put(_votersCountKey, newValue);

    notifyListeners();
  }

  List<Vote> get allVotes => _box?.values.toList() ?? [];

  String nameFor(String id) {
    return _byId[id]?.name ?? id;
  }

  int get totalVotes => allVotes.length;
  int get invalidVotes => allVotes.where((v) => v.isInvalid).length;
  int get validVotes => totalVotes - invalidVotes;

  Map<String, int> get candidateVoteCounts {
    final counts = {for (var c in candidates) c.id: 0};

    for (final v in allVotes.where((v) => !v.isInvalid)) {
      counts[v.candidateId] = (counts[v.candidateId] ?? 0) + 1;
    }

    return counts;
  }

  /// Add a new vote for this candidate
  void increment(String candidateId) {
    _saveVote(candidateId);
  }

  /// Remove the most recent vote for this candidate
  void decrement(String candidateId) {
    _removeLastVoteForCandidate(candidateId);
  }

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

  void _removeLastVoteForCandidate(String candidateId) {
    final lastVote = allVotes.lastWhere(
      (vote) => vote.candidateId == candidateId,
      orElse: () => Vote(id: 0, candidateId: ''),
    );

    if (lastVote.id != 0) {
      _box?.delete(lastVote.key); // Delete the vote from the box
      notifyListeners();
    }
  }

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

  Future<void> deleteVote(int index) async {
    await _box?.deleteAt(index);
    notifyListeners();
  }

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

  Future<void> _removeInvalids(List<Vote> invalids, int count) async {
    final toRemove = invalids.take(count);
    for (var v in toRemove) {
      await _box?.delete(v.key);
    }
  }

  Future<void> _addInvalids(int count) async {
    for (int i = 0; i < count; i++) {
      _lastVoteId++;
      await _box?.add(Vote(id: _lastVoteId, candidateId: '', isInvalid: true));
    }
    await Hive.box('settings').put(_voteIdKey, _lastVoteId);
  }
}
