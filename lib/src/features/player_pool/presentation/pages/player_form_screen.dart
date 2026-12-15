import 'package:ball/src/core/layout/window_size.dart';
import 'package:ball/src/core/router/navigation_extensions.dart';
import 'package:ball/src/core/services/notification_service.dart';
import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/shared/data/mentalities.dart';
import 'package:ball/src/shared/models/player.dart';
import 'package:ball/src/shared/models/player_details.dart';
import 'package:ball/src/shared/models/player_mentality.dart';
import 'package:ball/src/shared/models/player_position.dart';
import 'package:ball/src/shared/models/player_rating.dart';
import 'package:ball/src/shared/state/players_controller.dart';
import 'package:ball/src/shared/widgets/app_header.dart';
import 'package:ball/src/shared/widgets/app_scaffold.dart';
import 'package:ball/src/shared/widgets/mentality_details.dart';
import 'package:ball/src/shared/widgets/outlined_card.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Adds a new player, or edits [player] when one is given.
class PlayerFormScreen extends ConsumerStatefulWidget {
  const PlayerFormScreen({this.player, super.key});

  final Player? player;

  @override
  ConsumerState<PlayerFormScreen> createState() => _PlayerFormScreenState();
}

class _PlayerFormScreenState extends ConsumerState<PlayerFormScreen> {
  static const _saveFailedMessage = 'Unable to save player. Please try again.';
  static const _fieldsFlex = 3;
  static const _detailsFlex = 2;

  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.player?.name);
  late PlayerMentality _mentality =
      widget.player?.mentality ?? mentalityById(PlayerMentalityId.neutral);
  late int _rating = widget.player?.rating ?? PlayerRating.initial;
  late final Set<PlayerPosition> _positions = {...?widget.player?.positions};
  bool _showPositionsError = false;
  bool _saving = false;

  bool get _isEditing => widget.player != null;

  PlayerDetails get _details => PlayerDetails(
    name: _nameController.text.trim(),
    mentality: _mentality,
    rating: _rating,
    positions: _positions,
  );

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool _validate() {
    final formValid = _formKey.currentState!.validate();
    setState(() => _showPositionsError = _positions.isEmpty);
    return formValid && _positions.isNotEmpty;
  }

  Future<void> _submit() async {
    if (!_validate()) return;
    setState(() => _saving = true);
    final notifications = ref.read(notificationServiceProvider);
    try {
      await _save(_details);
      if (mounted) context.popOrGoHome();
    } catch (error, stackTrace) {
      notifications.reportError(error, stackTrace, _saveFailedMessage);
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save(PlayerDetails details) {
    final players = ref.read(playersControllerProvider.notifier);
    final player = widget.player;
    return player == null
        ? players.addPlayer(details)
        : players.updatePlayer(player.id, details);
  }

  void _togglePosition(PlayerPosition position, bool selected) {
    setState(() {
      selected ? _positions.add(position) : _positions.remove(position);
      _showPositionsError = false;
    });
  }

  String get _submitLabel => _saving
      ? 'Saving...'
      : _isEditing
      ? 'Save changes'
      : 'Add player';

  void _cancel() {
    if (!_saving) context.popOrGoHome();
  }

  @override
  Widget build(BuildContext context) {
    final isShort = WindowSize.isShort(context);
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _cancel},
      child: Focus(
        autofocus: true,
        child: AppScaffold(
          header: AppHeader.subpage(
            title: _isEditing ? 'Edit player' : 'New player',
            onBack: _saving ? null : context.popOrGoHome,
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final windowSize = WindowSize.fromWidth(constraints.maxWidth);
              return windowSize.isExpanded
                  ? _buildWideLayout(isShort: isShort)
                  : _buildSingleColumn(isShort: isShort);
            },
          ),
          bottomNavigationBar: _SubmitBar(
            label: _submitLabel,
            isShort: isShort,
            onSubmit: _saving ? null : _submit,
          ),
        ),
      ),
    );
  }

  EdgeInsets _pagePadding({required bool isShort}) =>
      EdgeInsets.all(isShort ? AppSpacing.md : AppSpacing.lg);

  /// Compact and medium: one column, centred and capped on medium windows.
  Widget _buildSingleColumn({required bool isShort}) {
    return ListView(
      padding: _pagePadding(isShort: isShort),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.contentMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Form(key: _formKey, child: _buildFields(submitOnEnter: false)),
                const SizedBox(height: AppSpacing.lg),
                MentalityDetails(mentality: _mentality),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Expanded: the fields beside a live preview of the chosen mentality.
  Widget _buildWideLayout({required bool isShort}) {
    return SingleChildScrollView(
      padding: _pagePadding(isShort: isShort),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.wideContentMaxWidth,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: _fieldsFlex,
                child: Form(
                  key: _formKey,
                  child: _buildFields(submitOnEnter: true),
                ),
              ),
              const SizedBox(width: AppSpacing.xxl),
              Expanded(
                flex: _detailsFlex,
                child: _MentalityPreview(mentality: _mentality),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFields({required bool submitOnEnter}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _nameController,
          enabled: !_saving,
          decoration: const InputDecoration(labelText: 'Name'),
          textInputAction: TextInputAction.done,
          onFieldSubmitted: submitOnEnter && !_saving ? (_) => _submit() : null,
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Enter a player name'
              : null,
        ),
        const SizedBox(height: AppSpacing.lg),
        _RatingField(
          rating: _rating,
          onChanged: _saving
              ? null
              : (rating) => setState(() => _rating = rating),
        ),
        const SizedBox(height: AppSpacing.lg),
        const _SectionLabel('Positions'),
        const SizedBox(height: AppSpacing.sm),
        _PositionSelector(
          selected: _positions,
          onToggled: _saving ? null : _togglePosition,
        ),
        if (_showPositionsError)
          Text(
            'Select at least one position',
            style: TextStyle(color: context.colors.error),
          ),
        const SizedBox(height: AppSpacing.lg),
        const _SectionLabel('Mentality'),
        const SizedBox(height: AppSpacing.sm),
        _MentalitySelector(
          selected: _mentality,
          onSelected: _saving
              ? null
              : (mentality) => setState(() => _mentality = mentality),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: context.colors.onSurface,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// Picks a 1–5 rating: a segmented control when all five fit on one line,
/// otherwise wrapping chips (narrow windows or large text).
class _RatingField extends StatelessWidget {
  const _RatingField({required this.rating, required this.onChanged});

  /// Space one segment needs at the default text size: the widest label
  /// plus the segment's own padding and border.
  static const _segmentLabelWidth = 28.0;
  static const _segmentChromeWidth = 30.0;
  static const _segmentCount = PlayerRating.max - PlayerRating.min + 1;

  final int rating;

  /// Null disables the field.
  final ValueChanged<int>? onChanged;

  static Iterable<int> get _values =>
      Iterable.generate(_segmentCount, (index) => PlayerRating.min + index);

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final segmentWidth =
        textScaler.scale(_segmentLabelWidth) + _segmentChromeWidth;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('Rating'),
        const SizedBox(height: AppSpacing.sm),
        LayoutBuilder(
          builder: (context, constraints) =>
              segmentWidth * _segmentCount <= constraints.maxWidth
              ? _buildSegments()
              : _buildChips(),
        ),
      ],
    );
  }

  Widget _buildSegments() {
    final onChanged = this.onChanged;
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<int>(
        showSelectedIcon: false,
        segments: [
          for (final value in _values)
            ButtonSegment(value: value, label: Text(PlayerRating.label(value))),
        ],
        selected: {rating},
        onSelectionChanged: onChanged == null
            ? null
            : (selection) => onChanged(selection.single),
      ),
    );
  }

  Widget _buildChips() {
    final onChanged = this.onChanged;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final value in _values)
          ChoiceChip(
            label: Text(PlayerRating.label(value)),
            selected: value == rating,
            onSelected: onChanged == null ? null : (_) => onChanged(value),
          ),
      ],
    );
  }
}

/// The chosen mentality's details, shown beside the fields on wide windows.
class _MentalityPreview extends StatelessWidget {
  const _MentalityPreview({required this.mentality});

  final PlayerMentality mentality;

  @override
  Widget build(BuildContext context) {
    return OutlinedCard(
      color: context.colors.surfaceVariant,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mentality.name,
            style: TextStyle(
              color: context.colors.onSurface,
              fontSize: AppFontSize.title,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          MentalityDetails(mentality: mentality),
        ],
      ),
    );
  }
}

class _PositionSelector extends StatelessWidget {
  const _PositionSelector({required this.selected, required this.onToggled});

  final Set<PlayerPosition> selected;

  /// Null disables the chips.
  final void Function(PlayerPosition position, bool selected)? onToggled;

  @override
  Widget build(BuildContext context) {
    final onToggled = this.onToggled;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final position in PlayerPosition.values)
          FilterChip(
            label: Text(position.label),
            selected: selected.contains(position),
            onSelected: onToggled == null
                ? null
                : (isSelected) => onToggled(position, isSelected),
          ),
      ],
    );
  }
}

class _MentalitySelector extends StatelessWidget {
  const _MentalitySelector({required this.selected, required this.onSelected});

  final PlayerMentality selected;

  /// Null disables the chips.
  final ValueChanged<PlayerMentality>? onSelected;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final mentality in mentalities)
          ChoiceChip(
            label: Text(mentality.name),
            selected: mentality.id == selected.id,
            onSelected: onSelected == null
                ? null
                : (_) => onSelected(mentality),
          ),
      ],
    );
  }
}

class _SubmitBar extends StatelessWidget {
  const _SubmitBar({
    required this.label,
    required this.isShort,
    required this.onSubmit,
  });

  final String label;

  /// Short windows, such as phones in landscape, get a slimmer bar.
  final bool isShort;

  /// Null disables the button.
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final verticalPadding = isShort ? AppSpacing.sm : AppSpacing.md;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: verticalPadding,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.contentMaxWidth,
                minHeight: AppSizes.minTouchTarget,
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: onSubmit, child: Text(label)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
