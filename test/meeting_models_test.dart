import 'package:flutter_test/flutter_test.dart';
import 'package:workforce_employee_app/features/meetings/data/meeting_models.dart';

void main() {
  Map<String, dynamic> booking(Map<String, dynamic> extra) => {
        'id': 'b1',
        'title': 'Client meeting',
        'startsAt': '2026-11-20T07:00:00.000Z',
        'endsAt': '2026-11-20T08:00:00.000Z',
        'status': 'BOOKED',
        'room': {'name': 'Board room'},
        'office': {'name': 'HQ'},
        ...extra,
      };

  test('bookings made by an external app show the app name', () {
    final b = MeetingBooking.fromJson(booking({
      'source': 'API',
      'integration': {'id': 'i1', 'name': 'SPX booking app'},
    }));
    expect(b.bookedVia, 'SPX booking app');
  });

  test('normal bookings have no bookedVia', () {
    expect(MeetingBooking.fromJson(booking({'source': 'APP'})).bookedVia, isNull);
    expect(MeetingBooking.fromJson(booking({})).bookedVia, isNull);
  });
}
