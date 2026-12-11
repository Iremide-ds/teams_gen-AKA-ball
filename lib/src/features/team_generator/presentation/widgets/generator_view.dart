import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/features/team_generator/presentation/view_models/team_generator_controller.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/widgets/generated_teams_list.dart';
import 'package:ball/src/shared/widgets/outlined_card.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class GeneratorView extends StatefulWidget {
  const GeneratorView({
    required this.state,
    required this.validation,
    required this.playingCount,
    required this.teams,
    required this.onPlayersPerTeamChanged,
    required this.onNumberOfTeamsChanged,
    required this.onGenerate,
    super.key,
  });

  final TeamGeneratorState state;
  final TeamGeneratorValidation validation;
  final int playingCount;
  final List<Team> teams;
  final ValueChanged<int?> onPlayersPerTeamChanged;
  final ValueChanged<int?> onNumberOfTeamsChanged;
  final VoidCallback onGenerate;

  @override
  State<GeneratorView> createState() => _GeneratorViewState();
}

class _GeneratorViewState extends State<GeneratorView> {
  late final _playersPerTeamController = TextEditingController(
    text: widget.state.playersPerTeam?.toString() ?? '',
  );
  late final _numberOfTeamsController = TextEditingController(
    text: widget.state.numberOfTeams?.toString() ?? '',
  );

  @override
  void dispose() {
    _playersPerTeamController.dispose();
    _numberOfTeamsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSizes.scrollBottomInset,
      ),
      children: [
        _GeneratorSettingsCard(
          summary: _summary,
          validation: widget.validation,
          numberOfTeamsController: _numberOfTeamsController,
          playersPerTeamController: _playersPerTeamController,
          onNumberOfTeamsChanged: widget.onNumberOfTeamsChanged,
          onPlayersPerTeamChanged: widget.onPlayersPerTeamChanged,
          onGenerate: widget.onGenerate,
        ),
        const SizedBox(height: AppSpacing.lg),
        GeneratedTeamsList(teams: widget.teams),
      ],
    );
  }

  String get _summary {
    final playing = '${widget.playingCount} playing';
    return widget.validation.hasValidFormat
        ? '$playing · ${widget.state.requiredPlayers} minimum'
        : playing;
  }
}

class _GeneratorSettingsCard extends StatelessWidget {
  const _GeneratorSettingsCard({
    required this.summary,
    required this.validation,
    required this.numberOfTeamsController,
    required this.playersPerTeamController,
    required this.onNumberOfTeamsChanged,
    required this.onPlayersPerTeamChanged,
    required this.onGenerate,
  });

  final String summary;
  final TeamGeneratorValidation validation;
  final TextEditingController numberOfTeamsController;
  final TextEditingController playersPerTeamController;
  final ValueChanged<int?> onNumberOfTeamsChanged;
  final ValueChanged<int?> onPlayersPerTeamChanged;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final playersError = validation.playersError;
    return OutlinedCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Team Generator',
            style: TextStyle(
              color: context.colors.onSurface,
              fontSize: AppFontSize.titleLarge,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            summary,
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: AppFontSize.bodySmall,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _NumberField(
                  controller: numberOfTeamsController,
                  label: 'Number of teams',
                  errorText: validation.numberOfTeamsError,
                  onChanged: onNumberOfTeamsChanged,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _NumberField(
                  controller: playersPerTeamController,
                  label: 'Min players per team',
                  errorText: validation.playersPerTeamError,
                  onChanged: onPlayersPerTeamChanged,
                ),
              ),
            ],
          ),
          if (playersError != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              playersError,
              style: TextStyle(
                color: context.colors.error,
                fontSize: AppFontSize.label,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _GenerateButton(onPressed: validation.isValid ? onGenerate : null),
        ],
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.errorText,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;

  /// Receives null when the input is not a whole number.
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(TeamGeneratorState.maxInputLength),
      ],
      decoration: InputDecoration(labelText: label, errorText: errorText),
      onChanged: (value) => onChanged(int.tryParse(value.trim())),
    );
  }
}

class _GenerateButton extends StatelessWidget {
  const _GenerateButton({required this.onPressed});

  static const _height = 44.0;

  /// Null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: _height,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: context.colors.primary,
          foregroundColor: context.colors.onPrimary,
          disabledBackgroundColor: context.colors.outline,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        icon: const Icon(Icons.shuffle, size: AppIconSize.md),
        label: const Text(
          'Generate balanced teams',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
