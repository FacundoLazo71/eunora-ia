part of '../pages/agenda_page.dart';

extension _AgendaPageSections on _EunoraAgendaPageState {
  Widget _days() {
    final today = DateUtils.dateOnly(DateTime.now());
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);

    return SizedBox(
      height: _narrowScreen ? 60 : 48,
      child: Row(
        children: [
          _DayChip(
            label: 'Ayer',
            number: yesterday.day.toString(),
            selected: DateUtils.isSameDay(_selectedDate, yesterday),
            onTap: () => _selectDate(yesterday),
          ),
          const SizedBox(width: 8),
          _DayChip(
            label: 'Hoy',
            number: today.day.toString(),
            selected: DateUtils.isSameDay(_selectedDate, today),
            onTap: () => _selectDate(today),
          ),
          const SizedBox(width: 8),
          _DayChip(
            label: 'Mañana',
            number: tomorrow.day.toString(),
            selected: DateUtils.isSameDay(_selectedDate, tomorrow),
            onTap: () => _selectDate(tomorrow),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 76,
            child: TextButton(
              key: const ValueKey('agenda_week_picker'),
              onPressed: _chooseDate,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(76, 48),
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              child: const Text(
                'Ver semana',
                textAlign: TextAlign.end,
                maxLines: 1,
                style: TextStyle(
                  color: EunoraTokens.purple600,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() => Container(
    height: _narrowScreen ? 54 : 48,
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: EunoraTokens.border),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        _ViewTab(
          label: 'Agenda',
          selected: scheduled,
          onTap: _showScheduledActivities,
        ),
        _ViewTab(
          label: 'Sin horario',
          selected: !scheduled,
          onTap: _showFlexibleActivities,
        ),
      ],
    ),
  );

  Widget _summary() => Container(
    key: const ValueKey('agenda_progress_card'),
    height: _narrowScreen ? 106 : 100,
    padding: const EdgeInsets.fromLTRB(15, 10, 15, 12),
    decoration: BoxDecoration(
      color: EunoraTokens.teal50,
      border: Border.all(color: EunoraTokens.teal300),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _formatSelectedDate(_selectedDate),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _EunoraAgendaPageState._ink,
                        fontWeight: FontWeight.w600,
                        fontSize: EunoraTypography.cardTitle,
                        fontFamily: EunoraTypography.fontFamily,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$_planned actividades planificadas',
                      maxLines: 1,
                      style: const TextStyle(
                        color: EunoraTokens.muted,
                        fontSize: EunoraTypography.secondary,
                        fontFamily: EunoraTypography.fontFamily,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${(_progress * 100).round()}%',
                    key: const ValueKey('agenda_progress_percentage'),
                    style: const TextStyle(
                      color: EunoraTokens.teal700,
                      fontSize: 22,
                      fontFamily: EunoraTypography.fontFamily,
                      fontWeight: FontWeight.bold,
                      height: 1.0,
                    ),
                  ),
                  const Text(
                    'completadas',
                    style: TextStyle(
                      color: EunoraTokens.muted,
                      fontSize: EunoraTypography.caption,
                      fontFamily: EunoraTypography.fontFamily,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            key: const ValueKey('agenda_progress_bar'),
            value: _progress,
            minHeight: 6,
            backgroundColor: EunoraTokens.teal200,
            valueColor: const AlwaysStoppedAnimation<Color>(
              EunoraTokens.teal500,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _listHeader() => SizedBox(
    height: _narrowScreen ? 40 : 34,
    child: Row(
      children: [
        Expanded(
          child: Text(
            _agendaListTitle,
            style: const TextStyle(
              color: _EunoraAgendaPageState._ink,
              fontSize: EunoraTypography.sectionTitle,
              fontFamily: EunoraTypography.fontFamily,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(
          width: 96,
          height: 36,
          child: OutlinedButton.icon(
            key: const ValueKey('agenda_add'),
            onPressed: () => _add(),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Agregar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: EunoraTokens.purple500,
              backgroundColor: Colors.white,
              side: const BorderSide(color: EunoraTokens.border),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 7),
              minimumSize: const Size(96, 36),
              textStyle: const TextStyle(
                fontSize: EunoraTypography.caption,
                fontFamily: EunoraTypography.fontFamily,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _emptyState() => Padding(
    padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
    child: Column(
      children: [
        Icon(
          scheduled ? Icons.event_available_outlined : Icons.spa_outlined,
          size: 34,
          color: EunoraTokens.purple400,
        ),
        const SizedBox(height: 10),
        Text(
          scheduled
              ? 'No tienes actividades con horario para este día'
              : 'No tienes actividades sin horario para este día',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: _EunoraAgendaPageState._ink,
            fontSize: EunoraTypography.cardTitle,
            fontFamily: EunoraTypography.fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Cuando agregues una actividad, aparecerá aquí.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _EunoraAgendaPageState._subtle,
            fontSize: EunoraTypography.body,
            fontFamily: EunoraTypography.fontFamily,
          ),
        ),
        if (!scheduled) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const ValueKey('agenda_empty_add'),
            onPressed: () => _add(),
            icon: const Icon(Icons.add, size: 16),
            label: const Text('Agregar actividad'),
            style: OutlinedButton.styleFrom(
              foregroundColor: EunoraTokens.purple600,
              side: const BorderSide(color: EunoraTokens.border),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _replanNotice({bool compact = false}) => Container(
    key: const ValueKey('agenda_replan_notice'),
    height: compact ? 100 : 120,
    decoration: BoxDecoration(
      color: EunoraTokens.blue100,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Stack(
      children: [
        Positioned(
          top: compact ? 7 : 12,
          left: 8,
          right: 8,
          child: Text(
            '¿Se cruzó algo con tu agenda?',
            textAlign: TextAlign.center,
            maxLines: 1,
            style: TextStyle(
              color: Color(0xFF102A31),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Positioned(
          top: compact ? 26 : 35,
          left: 10,
          child: Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: Color(0xFFD8E8FF),
              shape: BoxShape.circle,
            ),

            child: Image.asset(
              'assets/icons/actions/reschedule.png',
              width: 39,
              height: 39,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.event_repeat_outlined,
                color: EunoraTokens.blue700,
                size: 30,
              ),
            ),
          ),
        ),
        Positioned(
          top: compact ? 30 : 38,
          left: 79,
          right: 12,
          child: Text(
            'Usa esta opción cuando una actividad nueva ocupe el horario de otra. Se ajustará solo lo necesario.',
            maxLines: compact ? 2 : 3,
            style: const TextStyle(
              color: _EunoraAgendaPageState._subtle,
              fontSize: 10,
              height: 1.15,
            ),
          ),
        ),
        Positioned(
          bottom: compact ? 7 : 9,
          left: 79,
          right: 20,
          height: 33,
          child: FilledButton(
            key: const ValueKey('agenda_replan'),
            onPressed: () => _add(unexpected: true),
            style: FilledButton.styleFrom(
              backgroundColor: EunoraTokens.blue500,
              padding: EdgeInsets.zero,
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Reorganizar mi día',
              maxLines: 1,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ],
    ),
  );
}
