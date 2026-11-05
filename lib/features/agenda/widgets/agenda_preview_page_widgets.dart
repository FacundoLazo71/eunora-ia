part of '../pages/agenda_preview_page.dart';

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.item});
  final AgendaItem item;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        SizedBox(
          width: 44,
          child: Text(
            item.time?.format(context) ?? '',
            style: const TextStyle(
              color: EunoraTokens.textSecondary,
              fontSize: 11,
            ),
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: EunoraTokens.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: Color(0xFF102A31),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  item.subtitle,
                  style: const TextStyle(
                    color: EunoraTokens.muted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
