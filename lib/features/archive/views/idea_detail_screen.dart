import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:brain_superstorm/l10n/generated/app_localizations.dart';
import 'package:brain_superstorm/core/constants/app_colors.dart';
import 'package:brain_superstorm/core/constants/app_styles.dart';
import 'package:brain_superstorm/core/utils/extensions.dart';
import 'package:brain_superstorm/core/services/device_id_service.dart';
import 'package:brain_superstorm/data/repositories/idea_repository.dart';
import 'package:brain_superstorm/data/repositories/link_repository.dart';
import 'package:brain_superstorm/features/archive/view_models/idea_detail_view_model.dart';
import 'package:brain_superstorm/features/home/view_models/home_view_model.dart';
import 'package:brain_superstorm/features/home/views/widgets/loading_shimmer.dart';
import 'package:brain_superstorm/models/match_result.dart';

class IdeaDetailScreen extends StatelessWidget {
  final String ideaId;

  const IdeaDetailScreen({super.key, required this.ideaId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<IdeaDetailViewModel>(
      create: (BuildContext context) {
        final IdeaDetailViewModel viewModel = IdeaDetailViewModel(
          ideaRepository: context.read<IdeaRepository>(),
          linkRepository: context.read<LinkRepository>(),
          deviceIdService: context.read<DeviceIdService>(),
        );
        viewModel.loadMatches(ideaId);
        return viewModel;
      },
      child: _IdeaDetailContent(ideaId: ideaId),
    );
  }
}

class _IdeaDetailContent extends StatelessWidget {
  final String ideaId;

  const _IdeaDetailContent({required this.ideaId});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.archiveTab,
          style: AppStyles.headlineMedium,
        ),
      ),
      body: Consumer<IdeaDetailViewModel>(
        builder: (
          BuildContext context,
          IdeaDetailViewModel viewModel,
          Widget? child,
        ) {
          if (viewModel.state == ViewState.loading) {
            return const LoadingShimmer();
          }

          if (viewModel.state == ViewState.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.errorSubmitFailed,
                    style: AppStyles.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => viewModel.loadMatches(ideaId),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          if (viewModel.matches.isEmpty) {
            return Center(
              child: Padding(
                padding: AppStyles.screenPadding,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lightbulb_outline,
                      size: 48,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.noMatchesMessage,
                      style: AppStyles.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: viewModel.matches.length,
            itemBuilder: (BuildContext context, int index) {
              final MatchResult match = viewModel.matches[index];
              return _DetailMatchCard(
                match: match,
                sourceIdeaId: ideaId,
                matchIndex: index,
              );
            },
          );
        },
      ),
    );
  }
}

class _DetailMatchCard extends StatelessWidget {
  final MatchResult match;
  final String sourceIdeaId;
  final int matchIndex;

  const _DetailMatchCard({
    required this.match,
    required this.sourceIdeaId,
    required this.matchIndex,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStyles.cardBorderRadius),
        side: const BorderSide(color: AppColors.divider),
      ),
      child: Padding(
        padding: AppStyles.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              match.content,
              style: AppStyles.bodyMedium,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      match.createdAt.toRelativeTime(),
                      style: AppStyles.bodySmall,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      l10n.linkCount(match.linkCount),
                      style: AppStyles.bodySmall,
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => _onToggleLink(context, l10n),
                  icon: Icon(
                    match.isLinked ? Icons.link : Icons.link_off,
                    size: 18,
                    color:
                        match.isLinked ? AppColors.linked : AppColors.unlinked,
                  ),
                  label: Text(
                    match.isLinked ? l10n.unlinkAction : l10n.linkAction,
                    style: TextStyle(
                      color: match.isLinked
                          ? AppColors.linked
                          : AppColors.unlinked,
                      fontSize: 13,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onToggleLink(BuildContext context, AppLocalizations l10n) {
    final IdeaDetailViewModel viewModel = context.read<IdeaDetailViewModel>();
    viewModel.toggleLink(matchIndex, sourceIdeaId, match.id, match.isLinked);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          match.isLinked ? l10n.unlinkedToast : l10n.linkedToast,
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}
