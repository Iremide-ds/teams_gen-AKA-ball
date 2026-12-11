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

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      header: AppHeader.subpage(
        title: _isEditing ? 'Edit player' : 'New player',
        onBack: _saving ? null : context.popOrGoHome,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Form(key: _formKey, child: _buildFields()),
          const SizedBox(height: AppSpacing.lg),
          MentalityDetails(mentality: _mentality),
        ],
      ),
      bottomNavigationBar: _SubmitBar(
        label: _saving
            ? 'Saving...'
            : _isEditing
            ? 'Save changes'
            : 'Add player',
        onSubmit: _saving ? null : _submit,
      ),
    );
  }

  Widget _buildFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _nameController,
          enabled: !_saving,
          decoration: const InputDecoration(labelText: 'Name'),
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

class _RatingField extends StatelessWidget {
  const _RatingField({required this.rating, required this.onChanged});

  final int rating;

  /// Null disables the field.
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return DropdownButtonFormField<int>(
      initialValue: rating,
      decoration: const InputDecoration(labelText: 'Rating'),
      items: [
        for (var value = PlayerRating.min; value <= PlayerRating.max; value++)
          DropdownMenuItem(
            value: value,
            child: Text(PlayerRating.label(value)),
          ),
      ],
      onChanged: onChanged == null
          ? null
          : (value) {
              if (value != null) onChanged(value);
            },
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
  const _SubmitBar({required this.label, required this.onSubmit});

  static const _buttonHeight = 48.0;

  final String label;

  /// Null disables the button.
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: SizedBox(
          width: double.infinity,
          height: _buttonHeight,
          child: ElevatedButton(onPressed: onSubmit, child: Text(label)),
        ),
      ),
    );
  }
}
