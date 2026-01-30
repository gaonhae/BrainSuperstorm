import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:brain_superstorm/l10n/generated/app_localizations.dart';
import 'package:brain_superstorm/core/constants/app_constants.dart';
import 'package:brain_superstorm/core/constants/app_colors.dart';
import 'package:brain_superstorm/core/constants/app_styles.dart';
import 'package:brain_superstorm/features/home/view_models/home_view_model.dart';
import 'package:brain_superstorm/features/home/views/widgets/submission_result_section.dart';
import 'package:brain_superstorm/features/home/views/widgets/loading_shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    final String text = _textController.text;
    if (text.isEmpty) return;

    final HomeViewModel viewModel = context.read<HomeViewModel>();
    final String? validationError = viewModel.validateInput(text);

    if (validationError != null) {
      _showValidationError(validationError);
      return;
    }

    viewModel.submitIdea(text);
    _textController.clear();
  }

  void _showValidationError(String errorKey) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    String message;

    switch (errorKey) {
      case 'whitespace_only':
        message = l10n.errorWhitespaceOnly;
        break;
      case 'special_char_only':
        message = l10n.errorSpecialCharOnly;
        break;
      case 'too_short':
        message = l10n.errorInputTooShort;
        break;
      case 'too_long':
        message = l10n.errorInputTooLong;
        break;
      case 'duplicate':
        message = l10n.errorDuplicate;
        break;
      default:
        message = errorKey;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.appTitle,
          style: AppStyles.headlineMedium,
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          _buildInputSection(l10n),
          const Divider(height: 1, color: AppColors.divider),
          Expanded(child: _buildResultsList(l10n)),
        ],
      ),
    );
  }

  Widget _buildInputSection(AppLocalizations l10n) {
    return Consumer<HomeViewModel>(
      builder: (BuildContext context, HomeViewModel viewModel, Widget? child) {
        // Show errors from submission
        if (viewModel.errorMessage == 'offline') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.offlineMessage)),
            );
            viewModel.errorMessage = null;
          });
        } else if (viewModel.state == ViewState.error &&
            viewModel.errorMessage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.errorSubmitFailed)),
            );
          });
        }

        return Padding(
          padding: AppStyles.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _textController,
                maxLength: AppConstants.kMaxInputLength,
                maxLines: 4,
                minLines: 2,
                decoration: InputDecoration(
                  hintText: l10n.inputHint,
                  counterText: '',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.charCount(
                      _textController.text.length,
                      AppConstants.kMaxInputLength,
                    ),
                    style: AppStyles.bodySmall,
                  ),
                  SizedBox(
                    width: 120,
                    child: ElevatedButton(
                      onPressed: viewModel.state == ViewState.loading ||
                              _textController.text.trim().isEmpty
                          ? null
                          : _onSubmit,
                      child: viewModel.state == ViewState.loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(l10n.connectButton),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResultsList(AppLocalizations l10n) {
    return Consumer<HomeViewModel>(
      builder: (BuildContext context, HomeViewModel viewModel, Widget? child) {
        if (viewModel.state == ViewState.loading && viewModel.results.isEmpty) {
          return const LoadingShimmer();
        }

        if (viewModel.results.isEmpty) {
          return Center(
            child: Padding(
              padding: AppStyles.screenPadding,
              child: Text(
                l10n.inputHint,
                style: AppStyles.labelMedium,
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 16),
          itemCount: viewModel.results.length +
              (viewModel.state == ViewState.loading ? 1 : 0),
          itemBuilder: (BuildContext context, int index) {
            if (index == 0 && viewModel.state == ViewState.loading) {
              return const LoadingShimmer();
            }

            final int resultIndex =
                viewModel.state == ViewState.loading ? index - 1 : index;

            return SubmissionResultSection(
              result: viewModel.results[resultIndex],
              resultIndex: resultIndex,
            );
          },
        );
      },
    );
  }
}
