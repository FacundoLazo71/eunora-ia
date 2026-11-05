part of '../pages/agenda_edit_page.dart';

extension _AgendaEditPageView on _EunoraAgendaEditPageState {
  Widget _buildEditPage(BuildContext context) {
    final matches = _goals.where((goal) => goal.id == _goalId);
    final goalName = matches.isNotEmpty ? matches.first.title : null;
    return Scaffold(
      body: SafeArea(
        child: AgendaBackground(
          flipHorizontally: true,
          child: Column(
            children: [
              const AgendaHeader(
                title: 'Editar actividad',
                subtitle: 'Modifica o elimina una actividad',
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _title.text,
                                  key: const ValueKey('agenda_edit_title'),
                                  maxLines: 2,
                                  style: const TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w700,
                                    color: EunoraTokens.ink,
                                  ),
                                ),
                              ),
                              IconButton(
                                key: const ValueKey('agenda_edit_rename'),
                                tooltip: 'Editar nombre',
                                onPressed: _editTitle,
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: EunoraTokens.muted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 31),
                          _InfoCard(
                            key: const ValueKey('agenda_edit_schedule'),
                            background: EunoraTokens.blue100,
                            icon: Icons.access_time,
                            iconColor: EunoraTokens.blue700,
                            title: _time == null
                                ? 'Sin horario'
                                : 'Hoy · ${_time!.format(context)}',
                            onTap: _changeTime,
                          ),
                          const SizedBox(height: 14),
                          _InfoCard(
                            key: const ValueKey('agenda_edit_objective'),
                            background: EunoraTokens.amber100,
                            icon: Icons.track_changes_outlined,
                            iconColor: EunoraTokens.amber700,
                            title: goalName ?? 'Sin objetivo vinculado',
                            onTap: _selectGoal,
                          ),
                          const SizedBox(height: 32),
                          const _EditLabel('Categoría'),
                          const SizedBox(height: 7),
                          Container(
                            height: 52,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: EunoraTokens.border),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const [
                                      EunoraTokens.purple100,
                                      EunoraTokens.blue100,
                                      EunoraTokens.pink100,
                                      EunoraTokens.teal100,
                                    ][_kind.index],
                                    borderRadius: BorderRadius.circular(32),
                                  ),
                                  child: Text(
                                    const [
                                      'Bienestar',
                                      'Estudio',
                                      'Personal',
                                      'Trabajo',
                                    ][_kind.index],
                                    style: const TextStyle(
                                      color: EunoraTokens.ink,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  key: const ValueKey('agenda_edit_category'),
                                  onPressed: () async {
                                    final kind =
                                        await showModalBottomSheet<
                                          AgendaActivityKind
                                        >(
                                          context: context,
                                          showDragHandle: true,
                                          builder: (ctx) => SafeArea(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Text(
                                                  'Elegir categoría',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                for (final value
                                                    in AgendaActivityKind
                                                        .values)
                                                  ListTile(
                                                    title: Text(
                                                      const [
                                                        'Bienestar',
                                                        'Estudio',
                                                        'Personal',
                                                        'Trabajo',
                                                      ][value.index],
                                                    ),
                                                    trailing: _kind == value
                                                        ? const Icon(
                                                            Icons.check,
                                                          )
                                                        : null,
                                                    onTap: () => Navigator.pop(
                                                      ctx,
                                                      value,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        );
                                    if (kind != null && mounted) {
                                      _selectKind(kind);
                                    }
                                  },
                                  child: const Text(
                                    'Editar',
                                    style: TextStyle(
                                      color: EunoraTokens.purple600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 48),
                          AgendaPrimaryButton(
                            label: 'Guardar cambios',
                            onPressed: _save,
                          ),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            key: const ValueKey('agenda_edit_delete'),
                            onPressed: _delete,
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Quitar de la agenda'),
                            style: TextButton.styleFrom(
                              foregroundColor: EunoraTokens.coral600,
                            ),
                          ),
                          const SizedBox(height: 65),
                          const Text(
                            'Editar no cambia tu objetivo, solo tu plan para hoy.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: EunoraTokens.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditLabel extends StatelessWidget {
  const _EditLabel(this.value);
  final String value;
  @override
  Widget build(BuildContext context) => Text(
    value,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: EunoraTokens.ink,
    ),
  );
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    super.key,
    required this.background,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });
  final Color background;
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: background,
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: iconColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            Text('Cambiar', style: TextStyle(color: iconColor, fontSize: 12)),
          ],
        ),
      ),
    ),
  );
}
