import 'package:material_ui/material_ui.dart';

import '../theme/assyrian_theme.dart';

/// اختيار تكرار ظهور التذكيرات الدورية في قسم معين.
class ReminderFrequencyTile extends StatelessWidget {
  const ReminderFrequencyTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String title;
  final String subtitle;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const options = [
      ('معطل', 'disabled'),
      ('مرة واحدة فقط', 'once'),
      ('يومياً', 'daily'),
      ('أسبوعياً', 'weekly'),
      ('شهراً', 'monthly'),
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: AssyrianTheme.ivoryWhite.withValues(alpha: 0.5),
        border: Border.all(
          color: AssyrianTheme.primaryGold.withValues(alpha: 0.15),
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      width: double.infinity,
      child: DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: title,
          hintText: subtitle,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
        ),
        items: options
            .map(
              (option) => DropdownMenuItem<String>(
                value: option.$2,
                child: Text(option.$1, style: const TextStyle(fontSize: 13)),
              ),
            )
            .toList(),
        onChanged: (newValue) {
          if (newValue != null) onChanged(newValue);
        },
        isExpanded: true,
      ),
    );
  }
}
