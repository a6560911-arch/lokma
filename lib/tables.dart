/// The floor plan of every dine-in restaurant: real numbered tables with a
/// seat count and a zone, plus the time slots the app takes bookings for.
class RTable {
  final String id;
  final int seats;
  final String zone; // indoor | outdoor | family
  const RTable(this.id, this.seats, this.zone);
}

const List<String> kZones = ['indoor', 'outdoor', 'family'];

/// Each restaurant keeps its own layout: same tables every time the app runs.
final Map<String, List<RTable>> _layouts = {};

List<RTable> tablesOf(String restId) {
  final cached = _layouts[restId];
  if (cached != null) return cached;
  var seed = 7;
  for (final c in restId.codeUnits) {
    seed = (seed * 31 + c) & 0x7fffffff;
  }
  var s = (seed % 97) + 13;
  int next() {
    s = (s * 1103515245 + 12345) & 0x7fffffff;
    return s >> 8;
  }

  const seats = [2, 2, 2, 4, 4, 4, 4, 6, 6, 2, 4, 6, 8, 2];
  final offset = next() % 3;
  final list = <RTable>[];
  for (var i = 0; i < seats.length; i++) {
    list.add(RTable('T${i + 1}', seats[i], kZones[(i + offset) % 3]));
  }
  return _layouts[restId] = list;
}

/// Lunch and dinner service, every 30 minutes.
const List<String> kSlots = [
  '12:00', '12:30', '13:00', '13:30', '14:00', '14:30', '15:00', '15:30',
  '18:00', '18:30', '19:00', '19:30', '20:00', '20:30', '21:00', '21:30',
  '22:00', '22:30',
];

/// A table stays busy for this long, so neighbouring slots are blocked too.
const int kSlotHoldMinutes = 90;

int minutesOf(String slot) {
  final parts = slot.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

bool slotsOverlap(String a, String b) =>
    (minutesOf(a) - minutesOf(b)).abs() < kSlotHoldMinutes;
