import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:brain_superstorm/l10n/generated/app_localizations.dart';
import 'package:brain_superstorm/core/constants/app_colors.dart';
import 'package:brain_superstorm/core/constants/app_styles.dart';
import 'package:brain_superstorm/core/utils/extensions.dart';
import 'package:brain_superstorm/features/archive/view_models/archive_view_model.dart';
import 'package:brain_superstorm/features/home/view_models/home_view_model.dart';
import 'package:brain_superstorm/features/home/views/widgets/loading_shimmer.dart';
import 'package:brain_superstorm/models/idea.dart';

class ArchiveScreen extends StatefulWidget {
  const ArchiveScreen({super.key});

  @override
  State<ArchiveScreen> createState() => _ArchiveScreenState();
}

class _ArchiveScreenState extends State<ArchiveScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ArchiveViewModel>().loadIdeas();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<ArchiveViewModel>().loadMore();
    }
  }

  void _showDeleteDialog(BuildContext context, Idea idea) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteConfirmTitle),
          content: Text(l10n.deleteConfirmMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.deleteConfirmNo),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<ArchiveViewModel>().deleteIdea(idea.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.ideaDeletedMessage)),
                );
              },
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: Text(l10n.deleteConfirmYes),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.archiveTab,
          style: AppStyles.headlineMedium,
        ),
        centerTitle: false,
      ),
      body: Consumer<ArchiveViewModel>(
        builder:
            (BuildContext context, ArchiveViewModel viewModel, Widget? child) {
          if (viewModel.state == ViewState.loading && viewModel.ideas.isEmpty) {
            return const LoadingShimmer();
          }

          if (viewModel.state == ViewState.error && viewModel.ideas.isEmpty) {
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
                    onPressed: viewModel.loadIdeas,
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }

          if (viewModel.ideas.isEmpty) {
            return Center(
              child: Text(
                l10n.noMatchesMessage,
                style: AppStyles.labelMedium,
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            controller: _scrollController,
            itemCount:
                viewModel.ideas.length + (viewModel.hasMore ? 1 : 0),
            itemBuilder: (BuildContext context, int index) {
              if (index >= viewModel.ideas.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final Idea idea = viewModel.ideas[index];
              return Dismissible(
                key: Key(idea.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: AppColors.error,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (DismissDirection direction) async {
                  _showDeleteDialog(context, idea);
                  return false;
                },
                child: ListTile(
                  title: Text(
                    idea.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyles.bodyMedium,
                  ),
                  subtitle: Text(
                    idea.createdAt.toRelativeTime(),
                    style: AppStyles.bodySmall,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () => context.push('/archive/${idea.id}'),
                  onLongPress: () => _showDeleteDialog(context, idea),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
