import 'package:flutter/foundation.dart';
import 'package:brain_superstorm/core/constants/app_constants.dart';
import 'package:brain_superstorm/core/services/device_id_service.dart';
import 'package:brain_superstorm/data/repositories/idea_repository.dart';
import 'package:brain_superstorm/features/home/view_models/home_view_model.dart';
import 'package:brain_superstorm/models/idea.dart';

class ArchiveViewModel extends ChangeNotifier {
  final IdeaRepository _ideaRepository;
  final DeviceIdService _deviceIdService;

  ArchiveViewModel({
    required IdeaRepository ideaRepository,
    required DeviceIdService deviceIdService,
  })  : _ideaRepository = ideaRepository,
        _deviceIdService = deviceIdService;

  List<Idea> ideas = [];
  ViewState state = ViewState.idle;
  String? errorMessage;
  int _offset = 0;
  bool _hasMore = true;

  bool get hasMore => _hasMore;

  Future<void> loadIdeas() async {
    state = ViewState.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final String userId = _deviceIdService.getDeviceId();
      ideas = await _ideaRepository.getUserIdeas(
        userId,
        limit: AppConstants.kPageSize,
        offset: 0,
      );
      _offset = ideas.length;
      _hasMore = ideas.length >= AppConstants.kPageSize;
      state = ViewState.idle;
    } on Exception catch (e) {
      state = ViewState.error;
      errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<void> loadMore() async {
    if (!_hasMore || state == ViewState.loading) return;

    try {
      final String userId = _deviceIdService.getDeviceId();
      final List<Idea> moreIdeas = await _ideaRepository.getUserIdeas(
        userId,
        limit: AppConstants.kPageSize,
        offset: _offset,
      );

      ideas.addAll(moreIdeas);
      _offset += moreIdeas.length;
      _hasMore = moreIdeas.length >= AppConstants.kPageSize;
    } on Exception catch (e) {
      errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<void> deleteIdea(String ideaId) async {
    try {
      final String userId = _deviceIdService.getDeviceId();
      await _ideaRepository.softDeleteIdea(ideaId, userId);
      ideas.removeWhere((Idea idea) => idea.id == ideaId);
      notifyListeners();
    } on Exception catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }
}
