import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/id_generator.dart';
import '../../data/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/focus_session.dart';
import '../../domain/models/task.dart';

/// State of the Pomodoro timer.
class FocusState {
  const FocusState({
    required this.sessions,
    this.mode = FocusSessionType.focus,
    this.totalSeconds = 1500,
    this.remainingSeconds = 1500,
    this.running = false,
    this.taskId,
    this.taskTitle,
  });

  final List<FocusSession> sessions;
  final FocusSessionType mode;
  final int totalSeconds;
  final int remainingSeconds;
  final bool running;
  final String? taskId;
  final String? taskTitle;

  double get progress =>
      totalSeconds == 0 ? 0 : 1 - (remainingSeconds / totalSeconds);

  String get clock {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  FocusState copyWith({
    List<FocusSession>? sessions,
    FocusSessionType? mode,
    int? totalSeconds,
    int? remainingSeconds,
    bool? running,
    String? taskId,
    String? taskTitle,
    bool clearTask = false,
  }) => FocusState(
    sessions: sessions ?? this.sessions,
    mode: mode ?? this.mode,
    totalSeconds: totalSeconds ?? this.totalSeconds,
    remainingSeconds: remainingSeconds ?? this.remainingSeconds,
    running: running ?? this.running,
    taskId: clearTask ? null : (taskId ?? this.taskId),
    taskTitle: clearTask ? null : (taskTitle ?? this.taskTitle),
  );
}

class FocusViewModel extends Notifier<FocusState> {
  Timer? _timer;

  @override
  FocusState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _timer = null;
    });

    final repository = ref.watch(focusRepositoryProvider);
    var alive = true;
    final subscription = repository.watch().listen((items) {
      if (!alive) return;
      state = state.copyWith(sessions: _sort(items));
    });
    ref.onDispose(() {
      alive = false;
      subscription.cancel();
    });

    final settings = ref.watch(settingsRepositoryProvider).read();
    final minutes = settings.focusMinutes;
    return FocusState(
      sessions: _sort(repository.readAll()),
      totalSeconds: minutes * 60,
      remainingSeconds: minutes * 60,
    );
  }

  List<FocusSession> _sort(List<FocusSession> items) {
    final copy = [...items];
    copy.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return copy;
  }

  List<FocusSession> _loadSessions() =>
      _sort(ref.read(focusRepositoryProvider).readAll());

  int _minutesFor(FocusSessionType mode) {
    final settings = ref.read(settingsRepositoryProvider).read();
    return switch (mode) {
      FocusSessionType.focus => settings.focusMinutes,
      FocusSessionType.shortBreak => settings.shortBreakMinutes,
      FocusSessionType.longBreak => settings.longBreakMinutes,
    };
  }

  void selectTask(Task? task) {
    state = task == null
        ? state.copyWith(clearTask: true)
        : state.copyWith(taskId: task.id, taskTitle: task.title);
  }

  void setMode(FocusSessionType mode) {
    _timer?.cancel();
    _timer = null;
    final seconds = _minutesFor(mode) * 60;
    state = state.copyWith(
      mode: mode,
      totalSeconds: seconds,
      remainingSeconds: seconds,
      running: false,
    );
  }

  void start() {
    if (state.running) return;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    state = state.copyWith(running: true);
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    state = state.copyWith(running: false);
  }

  void toggle() => state.running ? pause() : start();

  void reset() => setMode(state.mode);

  /// Skips the current interval without recording a completed session.
  void skip() {
    final next = state.mode == FocusSessionType.focus
        ? FocusSessionType.shortBreak
        : FocusSessionType.focus;
    setMode(next);
  }

  void _tick() {
    final remaining = state.remainingSeconds - 1;
    if (remaining > 0) {
      state = state.copyWith(remainingSeconds: remaining);
      return;
    }
    _timer?.cancel();
    _timer = null;
    _complete();
  }

  void _complete() {
    final finishedMode = state.mode;
    if (finishedMode == FocusSessionType.focus) {
      _recordSession();
    }
    final nextMode = finishedMode == FocusSessionType.focus
        ? FocusSessionType.shortBreak
        : FocusSessionType.focus;
    final seconds = _minutesFor(nextMode) * 60;
    state = state.copyWith(
      mode: nextMode,
      totalSeconds: seconds,
      remainingSeconds: seconds,
      running: false,
    );
  }

  void _recordSession() {
    final minutes = (state.totalSeconds / 60).round();
    final session = FocusSession(
      id: idGenerator.next('focus'),
      taskId: state.taskId,
      taskTitle: state.taskTitle,
      startedAt: DateTime.now().subtract(Duration(minutes: minutes)),
      durationMinutes: minutes,
      type: FocusSessionType.focus,
    );
    ref.read(focusRepositoryProvider).add(session).then((_) {
      state = state.copyWith(sessions: _loadSessions());
    });
  }
}

final focusViewModelProvider = NotifierProvider<FocusViewModel, FocusState>(
  FocusViewModel.new,
);

final focusSessionsProvider = Provider<List<FocusSession>>(
  (ref) => ref.watch(focusViewModelProvider).sessions,
);
