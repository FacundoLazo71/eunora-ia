import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mood_energy_store.dart';

class WellbeingHistoryPage extends StatefulWidget {
  const WellbeingHistoryPage({super.key, required this.store});
  final MoodEnergyStore store;

  @override
  State<WellbeingHistoryPage> createState() => _WellbeingHistoryPageState();
}

class _WellbeingHistoryPageState extends State<WellbeingHistoryPage> {
  bool _busy = false;
  bool _notes = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _run(widget.store.load);
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) setState(() => _message = widget.store.syncMessage);
    } catch (_) {
      if (mounted) {
        setState(
          () => _message = 'No pudimos completar la operación. Tus registros locales se conservan.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _export({required bool remote}) => _run(() async {
    if (remote) await widget.store.refreshHistory();
    final data = await widget.store.exportJson(includeNotes: _notes);
    if (!mounted) return;
    setState(() => _busy = false);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          remote ? 'Bienestar local y remoto' : 'Bienestar de este dispositivo',
        ),
        content: SingleChildScrollView(child: SelectableText(data)),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: data));
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Copiar JSON'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  });

  Future<void> _delete(MoodEnergyEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar este registro?'),
        content: const Text(
          'Se elimina también la nota local. Si se compartió, solicitaremos su borrado remoto. Sin conexión, el borrado quedará pendiente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _run(() => widget.store.remove(entry.id!));
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.store.entries.reversed.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Registros de bienestar')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Ánimo y energía declarados por ti. Las notas permanecen en este dispositivo.',
                ),
                if (_message != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(_message!),
                  ),
                if (_busy) const LinearProgressIndicator(),
                if (widget.store.api != null)
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _run(widget.store.retrySync),
                        child: const Text('Reintentar envíos y borrados'),
                      ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => _run(widget.store.refreshHistory),
                        child: const Text('Consultar servidor'),
                      ),
                    ],
                  ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _notes,
                  onChanged: _busy
                      ? null
                      : (value) => setState(() => _notes = value ?? false),
                  title: const Text('Incluir notas locales en la exportación'),
                  subtitle: const Text(
                    'Solo se incluyen en el JSON que tú copies. No se envían a la API.',
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: _busy ? null : () => _export(remote: false),
                      child: const Text('Exportar dispositivo'),
                    ),
                    if (widget.store.api != null)
                      TextButton(
                        onPressed: _busy ? null : () => _export(remote: true),
                        child: const Text('Exportar local y servidor'),
                      ),
                  ],
                ),
                if (entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Aún no hay registros.'),
                  ),
                for (final entry in entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '${MoodEnergyStore.moodLabel(entry.mood)} · Energía ${entry.energy}/5',
                    ),
                    subtitle: Text(
                      '${entry.recordedAt.toLocal()} · ${entry.timeZone}\n'
                      '${entry.pending
                          ? 'Envío pendiente'
                          : entry.synced
                          ? 'Compartido'
                          : entry.remotePossible
                          ? 'Sin envío confirmado; consulta servidor'
                          : 'Solo dispositivo'}'
                      '${entry.note == null ? '' : '\n${entry.note}'}',
                    ),
                    trailing: IconButton(
                      tooltip: 'Eliminar registro',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: _busy || entry.id == null
                          ? null
                          : () => _delete(entry),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
