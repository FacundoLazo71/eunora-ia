import 'package:flutter_test/flutter_test.dart';
import 'package:eunora/core/demo/ai_mockup.dart';
import 'package:eunora/core/demo/demo_personas.dart';
import 'package:eunora/features/wellbeing/data/mood_energy_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('un conflicto de agenda aparece y desaparece al liberar una tarea', () {
    final day = DateTime.now();
    final items = DemoPersona.sebastian.createAgenda(today: day);
    final energy = MoodEnergyEntry(recordedAt: day, mood: 4, energy: 4);
    expect(AiMockup.overloadReason(items, day, energy), contains('coinciden'));
    final task = AiMockup.suggestedAgendaTask(items, day)!;
    expect(task.id, 's-day-dev');
    final resolved = items.map((i) => i.id == task.id ? i.copyWith(clearTime: true) : i).toList();
    expect(AiMockup.overloadReason(resolved, day, energy), isNull);
  });
  test('la misma agenda solo recomienda un ajuste con poca energía', () {
    final day = DateTime.now();
    final items = DemoPersona.tania.createAgenda(today: day);
    final low = MoodEnergyEntry(recordedAt: day, mood: 4, energy: 2);
    final high = MoodEnergyEntry(recordedAt: day, mood: 4, energy: 4);
    expect(AiMockup.overloadReason(items, day, low), contains('poca energía'));
    expect(AiMockup.overloadReason(items, day, high), isNull);
    expect(AiMockup.visibleOverload(items, day, low), isNotNull);
    AiMockup.dismissOverload(items, day);
    expect(AiMockup.visibleOverload(items, day, low), isNull);
    expect(AiMockup.overloadReason(items, day.add(const Duration(days: 1)), low), isNull);
  });
}
