import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/core/theme/color_extensions.dart';
import 'package:ball/src/shared/models/player_mentality.dart';
import 'package:ball/src/shared/widgets/outlined_card.dart';
import 'package:material_ui/material_ui.dart';

class MentalityDetails extends StatelessWidget {
  const MentalityDetails({required this.mentality, super.key});

  static const _descriptionLineHeight = 1.5;

  final PlayerMentality mentality;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          mentality.description,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: AppFontSize.body,
            height: _descriptionLineHeight,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _DetailsSection(
          title: 'Behaviours',
          icon: Icons.psychology_outlined,
          items: mentality.behaviours,
        ),
        const SizedBox(height: AppSpacing.md),
        _DetailsSection(
          title: 'Strengths',
          icon: Icons.bolt_outlined,
          items: mentality.strengths,
        ),
        const SizedBox(height: AppSpacing.md),
        _DetailsSection(
          title: 'Weaknesses',
          icon: Icons.warning_amber_outlined,
          items: mentality.weaknesses,
        ),
      ],
    );
  }
}

class _DetailsSection extends StatelessWidget {
  const _DetailsSection({
    required this.title,
    required this.icon,
    required this.items,
  });

  static const _itemLineHeight = 1.35;

  final String title;
  final IconData icon;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return OutlinedCard(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      radius: AppRadius.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: AppIconSize.md, color: context.colors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: context.colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: Text(
                '• $item',
                style: TextStyle(
                  color: context.colors.onSurfaceVariant,
                  fontSize: AppFontSize.bodySmall,
                  height: _itemLineHeight,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
