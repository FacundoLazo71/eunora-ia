import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_settings.dart';
import '../../../core/usage/usage_capture_controller.dart';
import '../../../core/usage/usage_capture_widgets.dart';

enum ApiSettingsSection { privacy, preferences, notifications }

class EunoraApiSettingsPage extends StatefulWidget {
  const EunoraApiSettingsPage({
    super.key,
    required this.settings,
    this.section = ApiSettingsSection.preferences,
    this.onboarding,
    this.onCompleted,
    this.onOpenHistory,
    this.usageCapture,
  });
  final ApiSettings settings;
  final ApiSettingsSection section;
  final Json? onboarding;
  final VoidCallback? onCompleted;
  final Future<void> Function()? onOpenHistory;
  final UsageCaptureController? usageCapture;

  @override
  State<EunoraApiSettingsPage> createState() => _EunoraApiSettingsPageState();
}

class _EunoraApiSettingsPageState extends State<EunoraApiSettingsPage> {
  Json? _preferences;
  List<Json> _consents = [];
  final Map<String, bool> _consentChanges = {};
  final Json _changes = {};
  String? _error;
  bool _busy = false;
  late Json _onboarding;
  static const _areas = {
    'focus': 'Enfoque',
    'wellbeing': 'Bienestar',
    'rest': 'Descanso',
    'presence': 'Presencia',
    'social_media_relationship': 'Relación con redes',
    'self_relationship': 'Relación conmigo',
  };

  @override
  void initState() {
    super.initState();
    _onboarding = {...?widget.onboarding};
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final values = await Future.wait<dynamic>([
        widget.settings.preferences(),
        widget.settings.consents(),
      ]);
      if (!mounted) return;
      setState(() {
        _preferences = values[0] as Json;
        _consents = values[1] as List<Json>;
        _changes.clear();
        _consentChanges.clear();
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : 'No pudimos cargar tus ajustes. Reintenta.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  dynamic _value(String key) =>
      _changes.containsKey(key) ? _changes[key] : _preferences![key];

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (widget.onboarding != null) {
        await widget.settings.prepareOnboarding(_onboarding);
      }
      for (final entry in _consentChanges.entries) {
        Object? captureFailure;
        if (entry.key == 'usage_metrics_processing' && !entry.value) {
          try {
            await widget.usageCapture?.pause();
          } catch (error) {
            captureFailure = error;
          }
        }
        final state = _consents.singleWhere(
          (s) => s['consent_type'] == entry.key,
        );
        await widget.settings.setConsent(
          entry.key,
          entry.value,
          noticeVersion: state['required_notice_version'] as String,
        );
        if (captureFailure != null) {
          await widget.usageCapture?.refresh();
          throw const ApiException(
            null,
            'El consentimiento se revocó en el servidor, pero no pudimos confirmar la captura local. Vuelve a comprobarla.',
          );
        }
        if (entry.key == 'usage_metrics_processing' && entry.value) {
          await widget.usageCapture?.resume();
        }
      }
      if (_changes.isNotEmpty) {
        await widget.settings.updatePreferences(_changes);
      }
      if (widget.onboarding != null) {
        await widget.settings.saveOnboarding(_onboarding);
        if (mounted) widget.onCompleted?.call();
      } else {
        await _load();
        if (mounted && _error == null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Ajustes guardados')));
        }
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException ? error.message : 'No pudimos guardar todos los cambios. Reintenta para confirmar el estado.',
        );
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_error!)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _switch(String key, String title, String description) =>
      SwitchListTile(
        key: Key('settings-$key'),
        title: Text(title),
        subtitle: Text(description),
        value: _value(key) as bool,
        onChanged: _busy ? null : (v) => setState(() => _changes[key] = v),
      );

  Future<void> _quietHours() async {
    final from = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 22, minute: 0),
    );
    if (from == null || !mounted) return;
    final until = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 8, minute: 0),
    );
    if (until == null || !mounted) return;
    String clock(TimeOfDay t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';
    setState(() {
      _changes['quiet_start'] = clock(from);
      _changes['quiet_end'] = clock(until);
    });
  }

  @override
  Widget build(BuildContext context) {
    final onboarding = widget.onboarding != null;
    final privacy = onboarding || widget.section == ApiSettingsSection.privacy;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          onboarding
              ? 'Tus elecciones'
              : switch (widget.section) {
                  ApiSettingsSection.privacy => 'Privacidad y consentimientos',
                  ApiSettingsSection.preferences =>
                    'Intervenciones y sugerencias',
                  ApiSettingsSection.notifications => 'Notificaciones',
                },
        ),
        automaticallyImplyLeading: !onboarding,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_error != null) ...[
              Text(_error!, key: const Key('settings-error')),
              TextButton(
                onPressed: _busy ? null : _load,
                child: const Text('Volver a cargar'),
              ),
            ],
            if (_preferences == null && _busy)
              const Center(child: CircularProgressIndicator()),
            if (_preferences != null) ...[
              if (onboarding) ...[
                const Text('¿Qué quieres cuidar?'),
                for (final entry in _areas.entries)
                  CheckboxListTile(
                    title: Text(entry.value),
                    value: (_onboarding['improvement_areas'] as List).contains(
                      entry.key,
                    ),
                    onChanged: _busy
                        ? null
                        : (v) => setState(() {
                            final areas = List<String>.from(
                              _onboarding['improvement_areas'] as List,
                            );
                            if (v == true) {
                              areas.add(entry.key);
                            } else {
                              areas.remove(entry.key);
                            }
                            _onboarding['improvement_areas'] = areas;
                          }),
                  ),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _onboarding['frequency'] as String,
                  decoration: const InputDecoration(
                    labelText: 'Frecuencia de sugerencias',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'frequent',
                      child: Text('Más frecuente: máximo 6 en 24 horas'),
                    ),
                    DropdownMenuItem(
                      value: 'balanced',
                      child: Text('Equilibrada: máximo 4 en 24 horas'),
                    ),
                    DropdownMenuItem(
                      value: 'calm',
                      child: Text('Tranquila: máximo 1 en 24 horas'),
                    ),
                  ],
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _onboarding['frequency'] = v),
                ),
                const SizedBox(height: 24),
              ],
              if (privacy) ...[
                const Text(
                  'El aviso de privacidad aceptado al crear tu sesión no concede estos consentimientos. Puedes continuar sin concederlos.',
                ),
                for (final state in _consents.where(
                  (s) => s['consent_type'] != 'privacy_notice',
                ))
                  CheckboxListTile(
                    key: Key('consent-${state['consent_type']}'),
                    title: Text(
                      state['consent_type'] == 'wellbeing_history'
                          ? 'Permitir historial numérico de bienestar'
                          : state['consent_type'] == 'model_training'
                          ? 'Permitir entrenamiento de modelos'
                          : 'Permitir procesamiento de estadísticas de uso',
                    ),
                    subtitle: Text(
                      state['consent_type'] == 'wellbeing_history'
                          ? 'Opcional: Ánimo y energía 1–5, fecha y zona. Solo se envían los registros elegidos. Sin notas ni entrenamiento. Retención remota de 90 días; revocar detiene nuevos envíos y conserva la historia hasta borrado o vencimiento. Aviso ${state['required_notice_version']}.'
                          : state['consent_type'] == 'model_training'
                          ? 'Opcional y separado del procesamiento. Autoriza el uso de registros agregados consentidos para entrenamiento futuro. No activa un modelo. Aviso ${state['required_notice_version']}.'
                          : 'Autoriza procesar categorías, tiempos y aperturas agregados para detectar diferencias con tu actividad declarada. No incluye contenido de apps. Aviso ${state['required_notice_version']}.',
                    ),
                    value:
                        _consentChanges[state['consent_type']] ??
                        state['is_active'] as bool,
                    onChanged: _busy
                        ? null
                        : (v) => setState(
                            () =>
                                _consentChanges[state['consent_type']
                                        as String] =
                                    v ?? false,
                          ),
                  ),
                UsageAccessTile(onChanged: widget.usageCapture?.refresh),
                if (widget.usageCapture != null)
                  UsageCapturePanel(controller: widget.usageCapture!),
                const ListTile(
                  title: Text('Otros permisos'),
                  subtitle: Text(
                    'Los avisos locales se integrarán más adelante. El calendario externo queda fuera de esta versión.',
                  ),
                ),
              ],
              if (!privacy &&
                  widget.section == ApiSettingsSection.preferences) ...[
                _switch(
                  'suggestions_enabled',
                  'Permitir sugerencias',
                  'Desactivarlo conserva tus registros y bloquea nuevas sugerencias.',
                ),
                _switch(
                  'intention_deviation_enabled',
                  'Al desviarme de mi intención',
                  'Solo con contexto válido y consentimiento vigente.',
                ),
                const ListTile(
                  title: Text('Tiempo seguido y patrones'),
                  subtitle: Text(
                    'Estos disparadores aún no están disponibles.',
                  ),
                ),
                DropdownButtonFormField<String>(
                  key: ValueKey('style-${_value('support_style')}'),
                  isExpanded: true,
                  initialValue: _value('support_style') as String,
                  decoration: const InputDecoration(
                    labelText: 'Estilo de apoyo',
                  ),
                  items: const [
                    DropdownMenuItem(value: 'brief', child: Text('Breve')),
                    DropdownMenuItem(
                      value: 'reflective',
                      child: Text('Reflexivo'),
                    ),
                    DropdownMenuItem(
                      value: 'practical',
                      child: Text('Práctico'),
                    ),
                    DropdownMenuItem(
                      value: 'disabled',
                      child: Text('Sin apoyo automático'),
                    ),
                  ],
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _changes['support_style'] = v),
                ),
                ListTile(
                  title: Text(
                    'Máximo en 24 horas: ${_value('max_per_24_hours')}',
                  ),
                  subtitle: const Text(
                    'Una nueva intención vuelve a aplicar su frecuencia elegida: 6, 4 o 1.',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: const Key('limit-decrease'),
                        onPressed:
                            _busy || (_value('max_per_24_hours') as int) <= 0
                            ? null
                            : () => setState(
                                () => _changes['max_per_24_hours'] =
                                    (_value('max_per_24_hours') as int) - 1,
                              ),
                        icon: const Icon(Icons.remove),
                      ),
                      IconButton(
                        key: const Key('limit-increase'),
                        onPressed:
                            _busy || (_value('max_per_24_hours') as int) >= 20
                            ? null
                            : () => setState(
                                () => _changes['max_per_24_hours'] =
                                    (_value('max_per_24_hours') as int) + 1,
                              ),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
                TextFormField(
                  initialValue: _value('time_zone') as String,
                  decoration: const InputDecoration(
                    labelText: 'Zona horaria IANA',
                    helperText: 'Por ejemplo: America/Santiago',
                  ),
                  enabled: !_busy,
                  onChanged: (v) => _changes['time_zone'] = v,
                ),
                ListTile(
                  title: const Text('Horario silencioso'),
                  subtitle: Text(
                    '${_value('quiet_start') ?? 'Sin horario'} — ${_value('quiet_end') ?? ''}',
                  ),
                  onTap: _busy ? null : _quietHours,
                  trailing: IconButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            _changes['quiet_start'] = null;
                            _changes['quiet_end'] = null;
                          }),
                    icon: const Icon(Icons.clear),
                  ),
                ),
                ListTile(
                  title: const Text('Pausa de sugerencias'),
                  subtitle: Text(
                    _value('paused_until')?.toString() ?? 'Sin pausa',
                  ),
                  trailing: TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(
                            () => _changes['paused_until'] =
                                _value('paused_until') == null
                                ? DateTime.now()
                                      .toUtc()
                                      .add(const Duration(hours: 1))
                                      .toIso8601String()
                                : null,
                          ),
                    child: Text(
                      _value('paused_until') == null
                          ? 'Pausar 1 hora'
                          : 'Reanudar',
                    ),
                  ),
                ),
              ],
              if (!privacy &&
                  widget.section == ApiSettingsSection.notifications) ...[
                _switch(
                  'notifications_enabled',
                  'Quiero recibir recordatorios',
                  'Guarda tu preferencia. La entrega de recordatorios y su permiso Android estarán disponibles más adelante.',
                ),
                const Text(
                  'Esta elección no activa recordatorios todavía. El aviso de servicio que acompaña la captura de uso es independiente.',
                ),
              ],
              if (widget.onOpenHistory != null)
                TextButton(
                  onPressed: _busy ? null : widget.onOpenHistory,
                  child: const Text('Ver mis intervenciones'),
                ),
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('settings-save'),
                onPressed: _busy ? null : _save,
                child: Text(
                  _busy
                      ? 'Guardando…'
                      : onboarding
                      ? 'Guardar y comenzar'
                      : 'Guardar cambios',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
