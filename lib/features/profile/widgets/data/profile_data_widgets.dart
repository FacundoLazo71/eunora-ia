part of '../../profile_pages.dart';

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.active, this.label});

  final bool active;
  final String? label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: active ? EunoraTokens.teal200 : EunoraTokens.coral100,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      label ?? (active ? 'Concedido' : 'No conectado'),
      style: TextStyle(
        fontFamily: 'Inter',
        color: active ? EunoraTokens.teal700 : EunoraTokens.coral700,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _DataSummaryCard extends StatelessWidget {
  const _DataSummaryCard();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
    decoration: BoxDecoration(
      color: EunoraTokens.blue50,
      border: Border.all(color: EunoraTokens.blue300),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text(
          'Información que puedes registrar',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            color: EunoraTokens.blue700,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Solo se consideran los datos que decides entregar.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            color: EunoraTokens.muted,
            fontSize: 12,
            height: 1.3,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        const Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _Tag(label: 'Tiempo en apps'),
            _Tag(label: 'Enfoque'),
            _Tag(label: 'Objetivos'),
            _Tag(label: 'Estado de ánimo'),
            _Tag(label: 'Energía registrada'),
          ],
        ),
      ],
    ),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontFamily: 'Inter',
        color: EunoraTokens.blue700,
        fontSize: 11,
      ),
    ),
  );
}

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.iconPath,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final String iconPath;
  final String title;
  final String subtitle;
  final String value;

  @override
  Widget build(BuildContext context) => _TappableCard(
    child: Row(
      children: [
        _AssetIcon(path: iconPath, background: EunoraTokens.purple50),
        const SizedBox(width: 12),
        Expanded(
          child: _CardText(title: title, subtitle: subtitle),
        ),
        _StatusChip(active: value == 'Usado', label: value),
      ],
    ),
  );
}

class _ManageDataCard extends StatelessWidget {
  const _ManageDataCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: EunoraTokens.border),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: EunoraTokens.coral100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: EunoraTokens.coral700,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Revisar o eliminar datos',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: EunoraTokens.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tú mantienes el control',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        color: EunoraTokens.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Abrir',
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: EunoraTokens.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
