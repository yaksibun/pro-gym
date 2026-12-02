import 'package:flutter_test/flutter_test.dart';
import 'package:pro_gym/core/time/gym_time.dart';

void main() {
  test('an instant late in the UTC evening is already the next day in Tashkent', () {
    final wall = GymTime.fromInstant(DateTime.utc(2026, 12, 1, 20, 30));
    expect([wall.year, wall.month, wall.day, wall.hour, wall.minute], [2026, 12, 2, 1, 30]);
    expect(wall.isUtc, isFalse);
  });

  test('gym time does not depend on how the instant was written', () {
    final utc = DateTime.utc(2026, 12, 1, 4, 0);
    expect(GymTime.fromInstant(utc), GymTime.fromInstant(utc.toLocal()));
    expect(GymTime.fromInstant(utc).hour, 9);
  });

  test('wall time and database timestamp convert both ways', () {
    final wall = DateTime(2026, 12, 1, 9, 15, 30);
    expect(GymTime.encode(wall), '2026-12-01T04:15:30.000Z');
    expect(GymTime.parse('2026-12-01T04:15:30+00:00'), wall);
    expect(GymTime.fromInstant(GymTime.toInstant(wall)), wall);
  });
}
