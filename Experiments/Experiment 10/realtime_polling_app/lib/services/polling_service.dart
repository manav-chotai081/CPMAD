import 'dart:async';
import '../models/poll_option.dart';

abstract class PollingService {
  Stream<List<PollOption>> getPollStream();
  Future<void> castVote(String optionId);
  Future<void> resetVotes();
}

class MockFirestorePollingService implements PollingService {
  final List<PollOption> _options = [
    PollOption(id: 'opt_1', title: 'Flutter / Dart', votes: 12),
    PollOption(id: 'opt_2', title: 'React Native', votes: 8),
    PollOption(id: 'opt_3', title: 'Native Kotlin / Swift', votes: 5),
    PollOption(id: 'opt_4', title: 'Jetpack Compose Multiplatform', votes: 6),
  ];

  final StreamController<List<PollOption>> _controller =
      StreamController<List<PollOption>>.broadcast();

  void _emit() {
    _controller.add(List<PollOption>.from(_options));
  }

  @override
  Stream<List<PollOption>> getPollStream() async* {
    yield List<PollOption>.from(_options);
    yield* _controller.stream;
  }

  @override
  Future<void> castVote(String optionId) async {
    final index = _options.indexWhere((opt) => opt.id == optionId);
    if (index != -1) {
      final current = _options[index];
      _options[index] = PollOption(
        id: current.id,
        title: current.title,
        votes: current.votes + 1,
      );
      _emit();
    }
  }

  @override
  Future<void> resetVotes() async {
    for (int i = 0; i < _options.length; i++) {
      _options[i] = PollOption(
        id: _options[i].id,
        title: _options[i].title,
        votes: 0,
      );
    }
    _emit();
  }
}

