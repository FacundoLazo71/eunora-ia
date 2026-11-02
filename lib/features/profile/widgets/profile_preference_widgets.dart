part of '../profile_pages.dart';

class _MasterPreference extends StatelessWidget {
  const _MasterPreference({
    required this.iconPath,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String iconPath;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => _TappableCard(
    color: Colors.white,
    child: Row(
      children: [
        _AssetIcon(path: iconPath, background: EunoraTokens.purple50),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontFamily: 'Inter',
              color: EunoraTokens.ink,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          value ? 'Activadas' : 'Desactivadas',
          style: const TextStyle(
            fontFamily: 'Inter',
            color: EunoraTokens.brandPurple,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 4),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: EunoraTokens.brandPurple,
          activeTrackColor: EunoraTokens.brandPurpleSoft,
        ),
      ],
    ),
  );
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String iconPath;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => _TappableCard(
    color: Colors.white,
    child: Row(
      children: [
        _AssetIcon(path: iconPath, background: EunoraTokens.purple50),
        const SizedBox(width: 12),
        Expanded(
          child: _CardText(title: title, subtitle: subtitle),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: EunoraTokens.brandPurple,
          activeTrackColor: EunoraTokens.brandPurpleSoft,
        ),
      ],
    ),
  );
}

class _ChoiceGroup extends StatelessWidget {
  const _ChoiceGroup({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.multiSelect = false,
  });

  final List<String> options;
  final Object selected;
  final ValueChanged<String> onSelected;
  final bool multiSelect;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    runAlignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: options.map((option) {
      final isSelected = multiSelect
          ? (selected as Set<String>).contains(option)
          : selected == option;

      return ChoiceChip(
        label: Text(option),
        selected: isSelected,
        onSelected: (_) => onSelected(option),
        selectedColor: _choiceColor(option),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        side: BorderSide(
          color: isSelected ? EunoraTokens.purple400 : EunoraTokens.border,
        ),
        labelStyle: TextStyle(
          fontFamily: 'Inter',
          color: isSelected ? EunoraTokens.purple700 : EunoraTokens.ink,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      );
    }).toList(),
  );
}

Color _choiceColor(String option) {
  switch (option) {
    case 'Calmarme':
      return EunoraTokens.purple200;
    case 'Despejarme':
      return EunoraTokens.teal200;
    case 'Moverme':
      return EunoraTokens.blue200;
    case 'Entenderme':
      return EunoraTokens.pink200;
    case 'Desconectarme':
      return EunoraTokens.coral100;
    default:
      return EunoraTokens.purple200;
  }
}
