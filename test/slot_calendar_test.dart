import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:customer_app/features/booking/flow/widgets/slot_calendar.dart';

/// Only the server's open days can be tapped (client, 15-12-2026).
void main() {
  testWidgets('a closed day cannot be picked, an open one can', (tester) async {
    final picked = <DateTime>[];
    final open = DateTime(2030, 1, 16);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SlotCalendar(
              month: DateTime(2030),
              selected: null,
              openDays: {open},
              onMonth: (_) {},
              onPick: picked.add,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('17'));
    expect(picked, isEmpty);

    await tester.tap(find.text('16'));
    expect(picked, [open]);
  });
}
