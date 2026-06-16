// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aaradhana/main.dart';
import 'package:aaradhana/models/time_slot_model.dart';
import 'package:aaradhana/widgets/slot_picker.dart';

void main() {
  testWidgets('Aaradhana app renders initial screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AaradhanaApp());

    expect(find.text('Panchangam'), findsOneWidget);
    expect(find.text('Aaradhana'), findsOneWidget);
  });

  testWidgets(
      'SlotPicker lets available slots be selected and ignores disabled ones',
      (WidgetTester tester) async {
    String? selectedId;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SlotPicker(
            slots: const [
              TimeSlotModel(
                  id: 'slot_0600',
                  time: '6:00 AM',
                  availabilityLabel: '12 spots left',
                  status: SlotStatus.available),
              TimeSlotModel(
                  id: 'slot_0800',
                  time: '8:00 AM',
                  availabilityLabel: 'Full',
                  status: SlotStatus.disabled),
            ],
            selectedSlotId: selectedId,
            onSlotSelected: (slot) => selectedId = slot.id,
          ),
        ),
      ),
    );

    await tester.tap(find.text('6:00 AM'));
    await tester.pump();
    expect(selectedId, 'slot_0600');

    await tester.tap(find.text('8:00 AM'));
    await tester.pump();
    expect(selectedId, 'slot_0600');
  });
}
