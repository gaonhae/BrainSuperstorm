import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:brain_superstorm/core/services/device_id_service.dart';
import 'package:brain_superstorm/core/services/network_service.dart';
import 'package:brain_superstorm/core/services/offline_queue_service.dart';
import 'package:brain_superstorm/core/utils/validators.dart';
import 'package:brain_superstorm/data/repositories/idea_repository.dart';
import 'package:brain_superstorm/data/repositories/link_repository.dart';
import 'package:brain_superstorm/features/home/models/submission_result.dart';
import 'package:brain_superstorm/models/match_result.dart';

enum ViewState { idle, loading, error }

class HomeViewModel extends ChangeNotifier {
  final IdeaRepository _ideaRepository;
  final LinkRepository _linkRepository;
  final DeviceIdService _deviceIdService;
  final NetworkService _networkService;
  final OfflineQueueService _offlineQueueService;

  HomeViewModel({
    required IdeaRepository ideaRepository,
    required LinkRepository linkRepository,
    required DeviceIdService deviceIdService,
    required NetworkService networkService,
    required OfflineQueueService offlineQueueService,
  })  : _ideaRepository = ideaRepository,
        _linkRepository = linkRepository,
        _deviceIdService = deviceIdService,
        _networkService = networkService,
        _offlineQueueService = offlineQueueService {
    _connectivitySubscription =
        _networkService.onConnectivityChanged.listen(_onConnectivityChanged);
  }

  StreamSubscription<bool>? _connectivitySubscription;

  List<SubmissionResult> results = [];
  ViewState state = ViewState.idle;
  String? errorMessage;
  final List<String> sessionSubmittedTexts = [];
  bool _isSyncing = false;

  String? validateInput(String text) {
    return Validators.validate(text, sessionSubmittedTexts);
  }

  bool get isInputValid => state != ViewState.loading;

  Future<void> submitIdea(String text) async {
    final String? validationError = validateInput(text);
    if (validationError != null) {
      errorMessage = validationError;
      notifyListeners();
      return;
    }

    if (!_networkService.isOnline) {
      await _offlineQueueService.add({
        'text': text,
        'timestamp': DateTime.now().toIso8601String(),
      });
      sessionSubmittedTexts.add(text);
      errorMessage = 'offline';
      notifyListeners();
      return;
    }

    state = ViewState.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final String userId = _deviceIdService.getDeviceId();
      final SubmissionResult result = await _ideaRepository.submitIdea(
        text,
        userId,
        '',
      );

      sessionSubmittedTexts.add(text);
      results.insert(0, result);
      state = ViewState.idle;
    } on Exception catch (e) {
      state = ViewState.error;
      errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<void> toggleLink(
    int resultIndex,
    int matchIndex,
    String sourceIdeaId,
    String targetIdeaId,
    bool currentlyLinked,
  ) async {
    try {
      if (currentlyLinked) {
        await _linkRepository.unlinkIdea(sourceIdeaId, targetIdeaId);
      } else {
        await _linkRepository.linkIdea(sourceIdeaId, targetIdeaId);
      }

      final SubmissionResult currentResult = results[resultIndex];
      final List<MatchResult> updatedMatches =
          List<MatchResult>.from(currentResult.matches);
      final MatchResult currentMatch = updatedMatches[matchIndex];

      updatedMatches[matchIndex] = currentMatch.copyWith(
        isLinked: !currentlyLinked,
        linkCount: currentlyLinked
            ? currentMatch.linkCount - 1
            : currentMatch.linkCount + 1,
      );

      results[resultIndex] = currentResult.copyWith(matches: updatedMatches);
      notifyListeners();
    } on Exception catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  void _onConnectivityChanged(bool isOnline) {
    if (isOnline && !_isSyncing) {
      _syncOfflineQueue();
    }
  }

  Future<void> _syncOfflineQueue() async {
    if (_offlineQueueService.isEmpty || _isSyncing) return;

    _isSyncing = true;
    final String userId = _deviceIdService.getDeviceId();

    while (!_offlineQueueService.isEmpty) {
      final Map<String, dynamic>? item = _offlineQueueService.peek();
      if (item == null) break;

      try {
        await _ideaRepository.submitIdea(
          item['text'] as String,
          userId,
          '',
        );
        await _offlineQueueService.removeFirst();
      } on Exception {
        break;
      }
    }

    _isSyncing = false;
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
