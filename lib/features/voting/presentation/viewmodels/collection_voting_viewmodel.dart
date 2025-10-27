import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:voting/data/app_data.dart';
import 'package:voting/models/district.dart';
import 'package:voting/models/collection_vote.dart';
import 'package:voting/models/candidate_collection.dart';
import 'package:voting/vote_controller/collection_vote_controller.dart';

/// ViewModel for Collection (party list) voting.
///
/// Wraps the underlying CollectionVoteController and exposes getters
/// suitable for the UI layer. Implements ChangeNotifier for reactive updates.
class CollectionVotingViewModel extends ChangeNotifier {
  final District? district; // null in global mode
  final CollectionVoteController _controller;
  final bool _isGlobal;
  List<CandidateCollection> _collections = const <CandidateCollection>[];

  // District-scoped constructor (legacy behavior)
  CollectionVotingViewModel(District d)
      : district = d,
        _isGlobal = false,
        _controller = CollectionVoteController(d) {
    _collections = d.candidateCollections ?? const <CandidateCollection>[];
    _controller.addListener(_proxyListener);
  }

  // Global app-wide constructor (no district/government context)
  CollectionVotingViewModel.global()
      : district = null,
        _isGlobal = true,
        _controller = CollectionVoteController.global(AppData.sampleCollections) {
    _collections = List<CandidateCollection>.from(AppData.sampleCollections);
    _controller.addListener(_proxyListener);
  }

  // Aggregate collections across bundled districts (by id to avoid duplicates)
  static List<CandidateCollection> _aggregateCollections() =>
      List<CandidateCollection>.from(AppData.sampleCollections);

  Future<void> init() => _controller.init();

  @override
  void dispose() {
    _controller.removeListener(_proxyListener);
    _controller.dispose();
    super.dispose();
  }

  // --- Reactive state ---
  bool get isSaving => _controller.isSaving;

  // --- Totals ---
  int get totalRegisteredVoters => _controller.totalRegisteredVoters;
  int get totalVotes => _controller.totalVotes;
  int get invalidVotes => _controller.invalidVotes;
  int get validVotes => _controller.validVotes;

  // --- Collections info ---
  List<CandidateCollection> get collections => _collections;

  Map<String, int> get collectionVoteCounts => _controller.collectionVoteCounts;
  List<String> get collectionIds => _controller.collectionIds;
  String nameFor(String id) => _controller.nameFor(id);

  // --- Ballots ---
  List<CollectionVote> get allVotes => _controller.allVotes;

  // --- Mutations ---
  Future<void> saveCollectionVote(String id) => _controller.saveCollectionVote(id);
  Future<void> addInvalid() => _controller.addInvalid();
  Future<void> deleteVote(int index) => _controller.deleteVote(index);
  Future<void> setInvalidVotes(int count) => _controller.setInvalidVotes(count);
  Future<void> updateTotalRegisteredVoters(int newValue) =>
      _controller.updateTotalRegisteredVoters(newValue);

  void _proxyListener() => notifyListeners();
}
