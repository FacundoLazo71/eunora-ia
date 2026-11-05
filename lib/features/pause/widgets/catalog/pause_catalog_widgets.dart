part of '../../pages/pause_catalog_page.dart';

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.title,
    required this.color,
    required this.items,
    required this.onOpen,
  });

  final String title;
  final Color color;
  final List<PauseKind> items;
  final ValueChanged<PauseKind> onOpen;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .82),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: EunoraTokens.ink,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0) const SizedBox(width: 10),
              Expanded(
                child: _PauseCard(
                  spec: pauseSpecs[items[index].index],
                  onTap: () => onOpen(items[index]),
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );
}

class _PauseCard extends StatelessWidget {
  const _PauseCard({required this.spec, required this.onTap});

  final PauseSpec spec;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(13),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: spec.softColor,
              child: Icon(spec.icon, size: 18, color: spec.color),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spec.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: EunoraTokens.ink,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '· ${spec.duration}',
                    style: const TextStyle(
                      color: EunoraTokens.muted,
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: EunoraTokens.muted,
            ),
          ],
        ),
      ),
    ),
  );
}
