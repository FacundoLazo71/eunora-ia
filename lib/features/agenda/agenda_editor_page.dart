import 'package:flutter/material.dart';

import '../../core/theme/eunora_tokens.dart';
import 'agenda_models.dart';
import 'agenda_widgets.dart';

class EunoraAgendaEditorPage extends StatefulWidget {
  const EunoraAgendaEditorPage({
    super.key,
    this.initial,
    this.unexpected = false,
  });

  final AgendaItem? initial;
  final bool unexpected;

  @override
  State<EunoraAgendaEditorPage> createState() => _EunoraAgendaEditorPageState();
}

class _EunoraAgendaEditorPageState extends State<EunoraAgendaEditorPage> {
  late final TextEditingController _title;
  late AgendaActivityKind _kind;
  TimeOfDay? _time;
  int _duration = 30;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(
      text:
          widget.initial?.title ??
          (widget.unexpected ? 'Reunión inesperada' : ''),
    );
    _kind = widget.initial?.kind ?? AgendaActivityKind.wellbeing;
    _time = widget.initial?.time;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _chooseTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
      helpText: 'Elegir horario',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    if (result != null && mounted) setState(() => _time = result);
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe el nombre de la actividad.')),
      );
      return;
    }
    Navigator.pop(
      context,
      AgendaItem(
        id:
            widget.initial?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        subtitle: widget.unexpected ? 'Personal' : '$_duration min',
        kind: _kind,
        time: _time,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    final title = widget.unexpected
        ? 'Agregar actividad inesperada'
        : editing
        ? 'Editar actividad'
        : 'Nueva actividad';
    final subtitle = widget.unexpected
        ? 'Añade lo que apareció en tu día'
        : editing
        ? 'Modifica o elimina una actividad'
        : 'Agrega algo que quieras cuidar hoy';

    return Scaffold(
      body: SafeArea(
        child: AgendaBackground(
          child: Column(
            children: [
              AgendaHeader(title: title, subtitle: subtitle),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Label('¿Qué quieres hacer?'),
                      const SizedBox(height: 7),
                      TextField(
                        controller: _title,
                        decoration: InputDecoration(
                          hintText: 'Leer un libro',
                          suffixIcon: const Icon(Icons.edit_outlined),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: EunoraTokens.border,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      const _Label('¿Qué tipo de actividad es?'),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 7,
                        children: AgendaActivityKind.values.map((kind) {
                          final names = [
                            'Bienestar',
                            'Estudio',
                            'Personal',
                            'Trabajo',
                          ];
                          final colors = [
                            EunoraTokens.purple100,
                            EunoraTokens.blue100,
                            EunoraTokens.pink100,
                            EunoraTokens.teal100,
                          ];
                          return AgendaChoiceChip(
                            label: names[kind.index],
                            selected: _kind == kind,
                            selectedColor: colors[kind.index],
                            onTap: () => setState(() => _kind = kind),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      const _Label('¿Cuándo quieres hacerlo?'),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _chooseTime,
                              icon: const Icon(Icons.schedule),
                              label: Text(
                                _time?.format(context) ?? 'Elegir horario',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => setState(() => _time = null),
                              style: FilledButton.styleFrom(
                                backgroundColor: _time == null
                                    ? EunoraTokens.teal100
                                    : Colors.white,
                                foregroundColor: EunoraTokens.teal700,
                              ),
                              child: const Text('Sin horario'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const _Label('Duración estimada'),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [15, 30, 45, 60]
                            .map(
                              (value) => AgendaChoiceChip(
                                label: value == 60 ? 'Otra' : '$value min',
                                selected: _duration == value,
                                onTap: () => setState(() => _duration = value),
                              ),
                            )
                            .toList(),
                      ),
                      if (widget.unexpected) ...[
                        const SizedBox(height: 28),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: EunoraTokens.blue50,
                            border: Border.all(color: EunoraTokens.blue300),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: EunoraTokens.blue100,
                                child: Icon(
                                  Icons.event_repeat,
                                  color: EunoraTokens.blue700,
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Los imprevistos también son parte del día. Tu plan puede adaptarse sin perder lo importante.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: EunoraTokens.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 48),
                      AgendaPrimaryButton(
                        label: widget.unexpected
                            ? 'Reorganizar mi día'
                            : editing
                            ? 'Guardar cambios'
                            : 'Guardar actividad',
                        onPressed: _save,
                      ),
                      if (editing) ...[
                        const SizedBox(height: 10),
                        Center(
                          child: TextButton.icon(
                            onPressed: () => Navigator.pop(context, 'delete'),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Quitar de la agenda'),
                            style: TextButton.styleFrom(
                              foregroundColor: EunoraTokens.coral600,
                            ),
                          ),
                        ),
                      ],
                    ],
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

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: EunoraTokens.ink,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
  );
}
