import 'package:ball/src/core/layout/window_size.dart';
import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/features/team_generator/presentation/view_models/team_generator_controller.dart';
import 'package:ball/src/features/team_generator/presentation/widgets/number_stepper_field.dart';
import 'package:ball/src/shared/models/team.dart';
import 'package:ball/src/shared/widgets/generated_teams_list.dart';
import 'package:ball/src/shared/widgets/outlined_card.dart';
import 'package:material_ui/material_ui.dart';

/// Match format settings and the teams generated from them.
///
/// Expanded widths show the settings in a side pane beside the teams; narrower
/// widths stack them in one scrolling column.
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
  static const _padding = EdgeInsets.fromLTRB(
    AppSpacing.lg,
    AppSpacing.lg,
    AppSpacing.lg,
    AppSizes.scrollBottomInset,
  );
  static const _paneGap = AppSpacing.xxl;
  static const _scrollDuration = Duration(milliseconds: 300);

  late final _playersPerTeamController = TextEditingController(
    text: widget.state.playersPerTeam?.toString() ?? '',
  );
  late final _numberOfTeamsController = TextEditingController(
    text: widget.state.numberOfTeams?.toString() ?? '',
  );
  final _teamsKey = GlobalKey();

  /// Whether the layout is a single column, where new teams can appear below
  /// the fold.
  bool _compact = false;

  /// Set when generating, so only new teams (not swaps) scroll into view.
  bool _revealTeams = false;

  @override
  void didUpdateWidget(GeneratorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_revealTeams || identical(oldWidget.teams, widget.teams)) return;
    _revealTeams = false;
    if (!_compact || widget.teams.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToTeams());
  }

  @override
  void dispose() {
    _playersPerTeamController.dispose();
    _numberOfTeamsController.dispose();
    super.dispose();
  }

  void _generate() {
    _revealTeams = true;
    widget.onGenerate();
  }

  void _scrollToTeams() {
    final teamsContext = _teamsKey.currentContext;
    if (!mounted || teamsContext == null) return;
    Scrollable.ensureVisible(
      teamsContext,
      duration: _scrollDuration,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = WindowSize.fromWidth(constraints.maxWidth);
        _compact = size.isCompact;
        final settings = _GeneratorSettingsCard(
          summary: _summary,
          validation: widget.validation,
          numberOfTeamsController: _numberOfTeamsController,
          playersPerTeamController: _playersPerTeamController,
          onNumberOfTeamsChanged: widget.onNumberOfTeamsChanged,
          onPlayersPerTeamChanged: widget.onPlayersPerTeamChanged,
          onGenerate: _generate,
        );
        final teams = GeneratedTeamsList(key: _teamsKey, teams: widget.teams);
        return size.isExpanded
            ? _TwoPaneLayout(settings: settings, teams: teams)
            : _stacked(settings, teams);
      },
    );
  }

  Widget _stacked(Widget settings, Widget teams) {
    return SingleChildScrollView(
      padding: _padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.contentMaxWidth,
              ),
              child: settings,
            ),
          ),
          if (widget.teams.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            teams,
          ],
        ],
      ),
    );
  }

  String get _summary {
    final playing = '${widget.playingCount} playing';
    return widget.validation.hasValidFormat
        ? '$playing · ${widget.state.requiredPlayers} minimum'
        : playing;
  }
}

/// Settings in a fixed-width pane that scrolls on its own, beside the teams.
class _TwoPaneLayout extends StatelessWidget {
  const _TwoPaneLayout({required this.settings, required this.teams});

  final Widget settings;
  final GeneratedTeamsList teams;

  @override
  Widget build(BuildContext context) {
    final padding = _GeneratorViewState._padding;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSizes.wideContentMaxWidth,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: AppSizes.sidePaneWidth + padding.left,
              child: SingleChildScrollView(
                padding: padding.copyWith(right: 0),
                child: settings,
              ),
            ),
            const SizedBox(width: _GeneratorViewState._paneGap),
            Expanded(
              child: teams.teams.isEmpty
                  ? const _NoTeamsHint()
                  : SingleChildScrollView(
                      padding: padding.copyWith(left: 0),
                      child: teams,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fills the teams pane before any teams are generated.
class _NoTeamsHint extends StatelessWidget {
  const _NoTeamsHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.groups_outlined,
              size: AppIconSize.hero,
              color: context.colors.outlineStrong,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Generated teams will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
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

  /// Narrower than this, or with large text, the fields stack.
  static const _sideBySideMinWidth = 360.0;
  static const _sideBySideMaxTextScale = 1.3;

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
    final numberOfTeams = NumberStepperField(
      controller: numberOfTeamsController,
      label: 'Number of teams',
      min: TeamGeneratorState.minTeams,
      max: TeamGeneratorState.maxValue,
      decrementTooltip: 'Fewer teams',
      incrementTooltip: 'More teams',
      errorText: validation.numberOfTeamsError,
      onChanged: onNumberOfTeamsChanged,
    );
    final playersPerTeam = NumberStepperField(
      controller: playersPerTeamController,
      label: 'Min players per team',
      min: TeamGeneratorState.minPlayersPerTeam,
      max: TeamGeneratorState.maxValue,
      decrementTooltip: 'Fewer players per team',
      incrementTooltip: 'More players per team',
      errorText: validation.playersPerTeamError,
      onChanged: onPlayersPerTeamChanged,
    );
    final largeText =
        MediaQuery.textScalerOf(context).scale(1) > _sideBySideMaxTextScale;
    return OutlinedCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Match format',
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
          LayoutBuilder(
            builder: (context, constraints) =>
                !largeText && constraints.maxWidth >= _sideBySideMinWidth
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: numberOfTeams),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: playersPerTeam),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      numberOfTeams,
                      const SizedBox(height: AppSpacing.md),
                      playersPerTeam,
                    ],
                  ),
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

class _GenerateButton extends StatelessWidget {
  const _GenerateButton({required this.onPressed});

  /// Null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: double.infinity,
        minHeight: AppSizes.minTouchTarget,
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: context.colors.primary,
          foregroundColor: context.colors.onPrimary,
          disabledBackgroundColor: context.colors.outline,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
        icon: const Icon(Icons.shuffle, size: AppIconSize.md),
        label: const Text(
          'Generate balanced teams',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
