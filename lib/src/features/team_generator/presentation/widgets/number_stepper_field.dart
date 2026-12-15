import 'package:ball/src/core/theme/app_dimensions.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A whole-number text field with − and + buttons either side.
///
/// Typing still works; the buttons step the value within [min] and [max].
class NumberStepperField extends StatelessWidget {
  const NumberStepperField({
    required this.controller,
    required this.label,
    required this.min,
    required this.max,
    required this.decrementTooltip,
    required this.incrementTooltip,
    required this.errorText,
    required this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final int min;
  final int max;
  final String decrementTooltip;
  final String incrementTooltip;
  final String? errorText;

  /// Receives null when the input is not a whole number.
  final ValueChanged<int?> onChanged;

  int? get _value => int.tryParse(controller.text.trim());

  /// Steps from the current value, or from the nearest bound when the input
  /// is empty or out of range.
  void _step(int delta) {
    final current = _value;
    final next = current == null
        ? min
        : (current + delta).clamp(min, max).toInt();
    final text = next.toString();
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final maxLength = max.toString().length;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, _, _) {
        final value = _value;
        return TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(maxLength),
          ],
          decoration: InputDecoration(
            labelText: label,
            errorText: errorText,
            errorMaxLines: 2,
            prefixIcon: _StepButton(
              icon: Icons.remove,
              tooltip: decrementTooltip,
              onPressed: value == null || value > min ? () => _step(-1) : null,
            ),
            suffixIcon: _StepButton(
              icon: Icons.add,
              tooltip: incrementTooltip,
              onPressed: value == null || value < max ? () => _step(1) : null,
            ),
          ),
          onChanged: (text) => onChanged(int.tryParse(text.trim())),
        );
      },
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;

  /// Null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: onPressed,
      constraints: const BoxConstraints(
        minWidth: AppSizes.minTouchTarget,
        minHeight: AppSizes.minTouchTarget,
      ),
    );
  }
}
