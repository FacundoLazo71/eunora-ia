part of '../profile.dart';

/// Wearable connection for the local presentation build. No real health API.
class EunoraHealthPage extends StatefulWidget {
  const EunoraHealthPage({super.key, required this.onTabSelected});
  final ValueChanged<int> onTabSelected;

  @override
  State<EunoraHealthPage> createState() => _EunoraHealthPageState();
}

class _EunoraHealthPageState extends State<EunoraHealthPage> {
  late Set<String> _selected = Set.of(AiMockup.permissions);

  void _save() {
    AiMockup.setPermissions(_selected);
    setState(() => _selected = Set.of(AiMockup.permissions));
  }

  Future<void> _disconnect() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Desconectar Health Connect?'),
        content: const Text('Eunora dejará de usar estos datos.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: EunoraTokens.brandTeal),
            child: const Text('Desconectar')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    AiMockup.setPermissions(<String>{});
    setState(_selected.clear);
  }

  @override
  Widget build(BuildContext context) {
    final connected = AiMockup.connected;
    final dirty = !_setEqualsForHealth(_selected, AiMockup.permissions);
    return _ProfileShell(
      onTabSelected: widget.onTabSelected,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProfileHeader(title: 'Dispositivos y salud',
            subtitle: 'Tu bienestar, a tu ritmo.',
            onBack: () => Navigator.of(context).pop()),
          const SizedBox(height: 17),
          _TappableCard(
            color: connected ? EunoraTokens.teal50 : Colors.white,
            child: Row(children: [
              const _AssetIcon(path: _healthWatchIcon, background: EunoraTokens.teal100),
              const SizedBox(width: 12),
              Expanded(child: _CardText(title: 'Health Connect',
                subtitle: connected ? 'Conectado' : 'Sin conexión')),
              Icon(connected ? Icons.check_circle_outline : Icons.link,
                color: EunoraTokens.brandTeal, size: 22),
            ]),
          ),
          if (connected) ...[
            Padding(padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: const _HealthUpdatedLabel()),
          ],
          const SizedBox(height: 12),
          _SectionTitle(connected ? 'Datos autorizados' : 'Datos a compartir'),
          const SizedBox(height: 8),
          _TappableCard(child: Column(children: [
            for (var i = 0; i < AiMockup.healthTypes.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: EunoraTokens.border),
              _HealthPermissionRow(
                type: AiMockup.healthTypes[i],
                selected: _selected.contains(AiMockup.healthTypes[i]),
                onChanged: (value) => setState(() {
                  final type = AiMockup.healthTypes[i];
                  if (value) { _selected.add(type); } else { _selected.remove(type); }
                }),
              ),
            ],
          ])),
          Text('Solo se usan los datos que autorices al guardar.',
            style: EunoraTypography.captionStyle.copyWith(color: EunoraTokens.textSecondary)),
          const SizedBox(height: 12),
          FilledButton(
            key: const ValueKey('health_save_permissions'),
            style: FilledButton.styleFrom(backgroundColor: EunoraTokens.brandPurple,
              foregroundColor: Colors.white, minimumSize: const Size.fromHeight(46),
              shape: const StadiumBorder()),
            onPressed: !AiMockup.hasAccount || (connected ? !dirty : _selected.isEmpty) ? null : _save,
            child: Text(connected ? 'Guardar permisos' : 'Conectar'),
          ),
          if (connected) ...[
            const SizedBox(height: 18),
            const EunoraHealthSummary(),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              key: const ValueKey('health_refresh'),
              style: OutlinedButton.styleFrom(foregroundColor: EunoraTokens.brandTeal,
                side: const BorderSide(color: EunoraTokens.teal300), shape: const StadiumBorder()),
              onPressed: () { AiMockup.refreshHealth(); setState(() {}); },
              icon: const Icon(Icons.refresh, size: 18), label: const Text('Actualizar datos'),
            ),
            TextButton(key: const ValueKey('health_disconnect'),
              style: TextButton.styleFrom(foregroundColor: EunoraTokens.textSecondary),
              onPressed: _disconnect, child: const Text('Desconectar')),
          ],
          const SizedBox(height: 8),
          const _InfoCard(iconPath: _securityIcon,
            title: 'Tú tienes el control',
            text: 'Desactiva un permiso y guarda, o desconecta Health Connect para dejar de usar todos sus datos.',
            color: EunoraTokens.purple50, borderColor: EunoraTokens.purple200),
        ],
      ),
    );
  }
}

bool _setEqualsForHealth(Set<String> first, Set<String> second) =>
    first.length == second.length && first.containsAll(second);

// Existing graphic assets, not new files. A native watch icon is used where
// helpful, because the project does not have an actual watch illustration.
const _healthWatchIcon = 'assets/icons/status/connected.png';
const _healthHeartIcon = 'assets/icons/decorative/heart.png';
const _healthWalkIcon = 'assets/icons/wellbeing/walk.png';

String _healthIcon(String type) => switch (type) {
  'Sueño' => _moonIcon,
  'Actividad física' => _healthWalkIcon,
  _ => _healthHeartIcon,
};

class _HealthPermissionRow extends StatelessWidget {
  const _HealthPermissionRow({required this.type, required this.selected, required this.onChanged});
  final String type;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(children: [
    _CompactAssetIcon(path: _healthIcon(type)),
    const SizedBox(width: 10),
    Expanded(child: _CardText(title: type, subtitle: switch (type) {
      'Sueño' => 'Horas de sueño para adaptar descansos',
      'Actividad física' => 'Pasos para conocer tu actividad',
      _ => 'Pulso en reposo para tu resumen',
    })),
    Switch(key: ValueKey('health_permission_$type'), value: selected,
      activeThumbColor: EunoraTokens.brandTeal, onChanged: onChanged),
  ]);
}

class _HealthUpdatedLabel extends StatelessWidget {
  const _HealthUpdatedLabel();
  @override
  Widget build(BuildContext context) {
    final time = AiMockup.healthUpdatedAt;
    if (time == null) return const SizedBox.shrink();
    final date = DateUtils.isSameDay(time, DateTime.now()) ? 'Hoy' :
      '${time.day.toString().padLeft(2, '0')}/${time.month.toString().padLeft(2, '0')}';
    return Text('Última actualización: $date, ${TimeOfDay.fromDateTime(time).format(context)}',
      style: EunoraTypography.captionStyle.copyWith(color: EunoraTokens.muted));
  }
}

/// Shared quick access, used in Home without adding another bottom-nav tab.
class EunoraHealthShortcut extends StatelessWidget {
  const EunoraHealthShortcut({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: EunoraTokens.teal50,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: EunoraTokens.teal200)),
    child: InkWell(
      key: const ValueKey('home_health_shortcut'),
      borderRadius: BorderRadius.circular(14), onTap: onTap,
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(children: [
          Container(width: 28, height: 28, decoration: const BoxDecoration(
            shape: BoxShape.circle, color: EunoraTokens.teal100),
            child: const Icon(Icons.watch_outlined, size: 19, color: EunoraTokens.brandTeal)),
          const SizedBox(width: 9),
          Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Dispositivos y salud', maxLines: 1, overflow: TextOverflow.ellipsis, style: EunoraTypography.cardTitleStyle.copyWith(color: EunoraTokens.ink)),
              Text(AiMockup.connected ? 'Health Connect · Conectado' : 'Conecta tus datos de bienestar',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: EunoraTypography.captionStyle.copyWith(color: EunoraTokens.textSecondary)),
            ])),
          const Icon(Icons.chevron_right, color: EunoraTokens.brandTeal, size: 20),
        ])),
    ),
  );
}

/// Same health summary on the management page and existing Wellbeing page.
class EunoraHealthSummary extends StatelessWidget {
  const EunoraHealthSummary({super.key, this.onReviewDay, this.showUpdatedAt = false, this.beforeMetrics,
    this.showMetrics = true, this.showHeading = true});
  final VoidCallback? onReviewDay;
  final bool showUpdatedAt;
  final Widget? beforeMetrics;
  final bool showMetrics, showHeading;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: AiMockup.changes,
    builder: (context, _, child) {
      final permissions = AiMockup.permissions;
      final connected = AiMockup.connected;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (connected) ...[
          if (onReviewDay != null && AiMockup.visibleRestRecommendation &&
              AiMockup.sleepAverageMinutes != null) ...[
            _RestRecommendationCard(
              key: const ValueKey('wellbeing_rest_suggestion'),
              slept: AiMockup.sleepMinutes,
              average: AiMockup.sleepAverageMinutes!,
              onReview: onReviewDay!,
            ),
            const SizedBox(height: 16),
          ],
        ],
        if (beforeMetrics != null) ...[
          beforeMetrics!,
          const SizedBox(height: 12),
        ],
        if (connected && showMetrics) ...[
          if (showHeading) const _SectionTitle('Tus datos de hoy'),
          if (showUpdatedAt) ...[
            const SizedBox(height: 4),
            Text('Fuente: Health Connect', style: EunoraTypography.captionStyle.copyWith(color: EunoraTokens.muted)),
            const _HealthUpdatedLabel(),
          ],
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, constraints) {
            final width = constraints.maxWidth >= 280 ? (constraints.maxWidth - 8) / 2 : constraints.maxWidth;
            return Wrap(spacing: 8, runSpacing: 8, children: [
              if (permissions.contains('Sueño')) SizedBox(width: width,
                child: _HealthMetric(type: 'Sueño', value: AiMockup.sleepLabel, caption: 'Última noche', color: EunoraTokens.purple100)),
              if (permissions.contains('Actividad física')) SizedBox(width: width,
                child: _HealthMetric(type: 'Actividad física', value: AiMockup.stepsLabel, caption: 'Hoy', color: EunoraTokens.teal100)),
              if (permissions.contains('Frecuencia cardíaca')) SizedBox(width: constraints.maxWidth,
                child: _HealthMetric(type: 'Frecuencia cardíaca', value: AiMockup.heartLabel, caption: 'En reposo', color: EunoraTokens.coral100)),
            ]);
          }),
        ],
      ]);
    },
  );
}

/// A compact, contextual suggestion before the health metrics. The shared
/// account/day state controls visibility and the existing planner handles changes.
class _RestRecommendationCard extends StatelessWidget {
  const _RestRecommendationCard({super.key, required this.slept,
    required this.average, required this.onReview});

  final int slept, average;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: EunoraTokens.purple50,
      border: Border.all(color: EunoraTokens.purple200),
      borderRadius: BorderRadius.circular(EunoraTokens.radiusLg),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Container(width: 36, height: 36, padding: const EdgeInsets.all(7),
          decoration: const BoxDecoration(color: EunoraTokens.purple100, shape: BoxShape.circle),
          child: Image.asset(_moonIcon, fit: BoxFit.contain)),
        const SizedBox(width: 10),
        Expanded(child: Text('Un día más liviano',
          style: EunoraTypography.sectionTitleStyle.copyWith(color: EunoraTokens.ink))),
      ]),
      const SizedBox(height: 8),
      Text('Dormiste menos de lo habitual. ¿Hacemos espacio para descansar?',
        style: EunoraTypography.bodyStyle.copyWith(color: EunoraTokens.textSecondary)),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.circular(EunoraTokens.radiusMd)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _SleepComparisonRow(label: 'Última noche', minutes: slept,
            reference: average, color: EunoraTokens.purple600),
          const SizedBox(height: 10),
          _SleepComparisonRow(label: 'Promedio de 7 noches', minutes: average,
            reference: average, color: EunoraTokens.teal500),
        ]),
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: onReview,
        style: FilledButton.styleFrom(backgroundColor: EunoraTokens.purple600,
          foregroundColor: Colors.white, minimumSize: const Size.fromHeight(46),
          shape: const StadiumBorder(), textStyle: EunoraTypography.cardTitleStyle),
        child: const Text('Revisar agenda'),
      ),
      const SizedBox(height: 2),
      TextButton(
        onPressed: () => AiMockup.dismissRestRecommendation(),
        style: TextButton.styleFrom(foregroundColor: EunoraTokens.purple700,
          minimumSize: const Size.fromHeight(44), textStyle: EunoraTypography.secondaryStyle),
        child: const Text('Mantener mi planificación', textAlign: TextAlign.center),
      ),
    ]),
  );
}

class _SleepComparisonRow extends StatelessWidget {
  const _SleepComparisonRow({required this.label, required this.minutes,
    required this.reference, required this.color});
  final String label;
  final int minutes, reference;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, runSpacing: 3,
        crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text(label, style: EunoraTypography.captionStyle.copyWith(color: EunoraTokens.textSecondary)),
          Text(AiMockup.formatSleep(minutes),
            style: EunoraTypography.cardTitleStyle.copyWith(color: EunoraTokens.ink)),
        ]),
      const SizedBox(height: 5),
      ClipRRect(borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: reference > 0 ? (minutes / reference).clamp(0.0, 1.0).toDouble() : 0.0,
          minHeight: 7, color: color, backgroundColor: EunoraTokens.neutral200,
          semanticsLabel: '$label: ${AiMockup.formatSleep(minutes)}',
        )),
    ],
  );
}

class _HealthMetric extends StatelessWidget {
  const _HealthMetric({required this.type, required this.value, required this.caption, required this.color});
  final String type, value, caption;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: EunoraTokens.border), borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 28, height: 28, padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Image.asset(_healthIcon(type), fit: BoxFit.contain)),
        const SizedBox(width: 6),
        Expanded(child: Text(type == 'Actividad física' ? 'Actividad' : type,
          style: EunoraTypography.captionStyle.copyWith(color: EunoraTokens.ink, fontWeight: FontWeight.w600))),
      ]),
      const SizedBox(height: 10),
      Text(value, style: EunoraTypography.sectionTitleStyle.copyWith(color: EunoraTokens.ink)),
      const SizedBox(height: 4),
      Text(caption, style: EunoraTypography.captionStyle.copyWith(color: EunoraTokens.muted)),
    ]),
  );
}
