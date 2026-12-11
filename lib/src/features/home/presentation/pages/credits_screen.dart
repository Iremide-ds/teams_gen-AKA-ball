import 'package:ball/src/core/router/navigation_extensions.dart';
import 'package:ball/src/core/theme/app_colors.dart';
import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:ball/src/shared/widgets/app_header.dart';
import 'package:ball/src/shared/widgets/app_scaffold.dart';
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      header: AppHeader.subpage(title: 'Credits', onBack: context.popOrGoHome),
      body: const CreditsContent(),
    );
  }
}

typedef _CrewMember = ({
  String number,
  String role,
  String title,
  String detail,
});

const _crew = <_CrewMember>[
  (number: '01', role: 'THE MANAGER', title: 'Developer', detail: 'Ire'),
  (
    number: '02',
    role: 'ASSISTANT COACH',
    title: 'Coding agent',
    detail: 'Claude and Copilot',
  ),
];

/// Letter spacing for the all-caps headings.
const _capsLetterSpacing = 0.8;

class CreditsContent extends StatelessWidget {
  @Preview(name: 'Credits', size: Size(360, 720))
  const CreditsContent({super.key});

  @override
  Widget build(BuildContext context) {
    // Falls back to the default palette so the widget preview renders
    // without the app theme.
    final colors = Theme.of(context).extension<AppColors>() ?? AppColors.light;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.contentMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CreditsHero(colors: colors),
                const SizedBox(height: AppSpacing.xl),
                for (final (index, member) in _crew.indexed) ...[
                  if (index > 0) const SizedBox(height: AppSpacing.md),
                  _CrewCard(colors: colors, member: member),
                ],
                const SizedBox(height: AppSpacing.xxl),
                _CreditsFooter(colors: colors),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CreditsHero extends StatelessWidget {
  const _CreditsHero({required this.colors});

  static const _subtitleGap = 6.0;
  static const _pitchLineOpacity = 0.14;

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xxl),
      child: ColoredBox(
        color: colors.primary,
        child: CustomPaint(
          painter: _PitchPainter(
            color: colors.onPrimary.withValues(alpha: _pitchLineOpacity),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.sports_soccer,
                  color: colors.onPrimary,
                  size: AppIconSize.xxl,
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'MEET THE CREW',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontSize: AppFontSize.display,
                    fontWeight: FontWeight.w800,
                    letterSpacing: _capsLetterSpacing,
                  ),
                ),
                const SizedBox(height: _subtitleGap),
                Text(
                  'The team behind the teams.',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontSize: AppFontSize.body,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CrewCard extends StatelessWidget {
  const _CrewCard({required this.colors, required this.member});

  static const _numberBadgeSize = 52.0;

  final AppColors colors;
  final _CrewMember member;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(color: colors.outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: _numberBadgeSize,
            height: _numberBadgeSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Text(
              member.number,
              style: TextStyle(
                color: colors.primary,
                fontSize: AppFontSize.titleLarge,
                fontWeight: FontWeight.w800,
                fontFamily: AppFonts.monospace,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.role,
                  style: TextStyle(
                    color: colors.accent,
                    fontSize: AppFontSize.overline,
                    fontWeight: FontWeight.w800,
                    letterSpacing: _capsLetterSpacing,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  member.title,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: AppFontSize.title,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  member.detail,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: AppFontSize.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditsFooter extends StatelessWidget {
  const _CreditsFooter({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.sports_soccer, size: AppIconSize.sm, color: colors.accent),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            'Made for match day',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Draws a halfway line and centre circle, offset to the right.
class _PitchPainter extends CustomPainter {
  const _PitchPainter({required this.color});

  static const _strokeWidth = 1.0;
  static const _halfwayLineFraction = 0.8;
  static const _circleRadiusFraction = 0.3;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;
    final center = Offset(size.width * _halfwayLineFraction, size.height / 2);
    canvas.drawCircle(center, size.height * _circleRadiusFraction, paint);
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _PitchPainter oldDelegate) =>
      oldDelegate.color != color;
}
