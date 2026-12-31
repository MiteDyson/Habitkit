import 'package:flutter_test/flutter_test.dart';
import 'package:habitkit/models/habit.dart';

// The full app needs native plugins (database, widgets), so test the model.
void main() {
  test('a new entry starts empty', () {
    final entry = HabitEntry();
    expect(entry.status, HabitStatus.empty);
    expect(entry.currentCompletions, 0);
  });
}
