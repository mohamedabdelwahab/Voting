import 'package:flutter/foundation.dart';
import 'package:voting/models/candidate.dart';
import 'package:voting/models/district.dart';
import 'package:voting/models/individual_vote.dart';
import 'package:voting/vote_controller/individual_vote_controller.dart';
import 'package:voting/vote_controller/save_event.dart';

/// IndividualVotingViewModel
/// Wraps IndividualVoteController and exposes reactive getters for the UI.
class IndividualVotingViewModel extends ChangeNotifier {
  final District district;
  final IndividualVoteController _controller;

  IndividualVotingViewModel(this.district)
      : _controller = IndividualVoteController(district) {
    _controller.addListener(_proxyListener);
  }

  Future<void> init() => _controller.init();

  @override
  void dispose() {
    _controller.removeListener(_proxyListener);
    _controller.dispose();
    super.dispose();
  }

  // --- Reactive state ---
  bool get isSaving => _controller.isSaving;
  SaveEvent get saveState => _controller.saveState;

  // --- District info ---
  int get seats => _controller.seats;
  List<Candidate> get candidates => _controller.candidates;

  // --- Totals ---
  int get totalRegisteredVoters => _controller.totalRegisteredVoters;
  int get totalVotes => _controller.totalVotes;
  int get invalidVotes => _controller.invalidVotes;
  int get validVotes => _controller.validVotes;

  // --- Aggregates ---
  Map<String, int> get candidateVoteCounts => _controller.candidateVoteCounts;
  String nameFor(String id) => _controller.nameFor(id);

  // --- Ballots ---
  List<IndividualVote> get allVotes => _controller.allVotes;

  // --- Mutations ---
  Future<void> saveCandidateVotes(List<String> candidateIds) =>
      _controller.saveCandidateVotes(candidateIds);
  Future<void> addInvalid() => _controller.addInvalid();
  Future<void> deleteVote(int index) => _controller.deleteVote(index);
  Future<void> setInvalidVotes(int count) => _controller.setInvalidVotes(count);
  Future<void> updateTotalRegisteredVoters(int newValue) =>
      _controller.updateTotalRegisteredVoters(newValue);

  void _proxyListener() => notifyListeners();
}
