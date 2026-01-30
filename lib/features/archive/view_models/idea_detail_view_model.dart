import 'package:flutter/foundation.dart';
import 'package:brain_superstorm/core/services/device_id_service.dart';
import 'package:brain_superstorm/data/repositories/idea_repository.dart';
import 'package:brain_superstorm/data/repositories/link_repository.dart';
import 'package:brain_superstorm/features/home/view_models/home_view_model.dart';
import 'package:brain_superstorm/models/match_result.dart';

class IdeaDetailViewModel extends ChangeNotifier {
  final IdeaRepository _ideaRepository;
  final LinkRepository _linkRepository;
  final DeviceIdService _deviceIdService;

  IdeaDetailViewModel({
    required IdeaRepository ideaRepository,
    required LinkRepository linkRepository,
    required DeviceIdService deviceIdService,
  })  : _ideaRepository = ideaRepository,
        _linkRepository = linkRepository,
        _deviceIdService = deviceIdService;

  List<MatchResult> matches = [];
  ViewState state = ViewState.idle;
  String? errorMessage;

  Future<void> loadMatches(String ideaId) async {
    state = ViewState.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final String userId = _deviceIdService.getDeviceId();
      matches = await _ideaRepository.searchSimilar(ideaId, userId);
      state = ViewState.idle;
    } on Exception catch (e) {
      state = ViewState.error;
      errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<void> toggleLink(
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

      final MatchResult currentMatch = matches[matchIndex];
      matches[matchIndex] = currentMatch.copyWith(
        isLinked: !currentlyLinked,
        linkCount: currentlyLinked
            ? currentMatch.linkCount - 1
            : currentMatch.linkCount + 1,
      );
      notifyListeners();
    } on Exception catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }
}
