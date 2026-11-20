import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Lazy Loading & Builder Virtualization (Item 6)', () {
    testWidgets(
        'ListView.builder only builds visible items, not off-screen items',
        (WidgetTester tester) async {
      final builtIndices = <int>{};

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView.builder(
              itemCount: 100,
              itemExtent: 80, // Fixed height per item
              itemBuilder: (context, index) {
                builtIndices.add(index);
                return SizedBox(
                  height: 80,
                  child: Text('Item $index'),
                );
              },
            ),
          ),
        ),
      );

      // On an 800px high viewport, only ~10-12 items should be built
      expect(builtIndices.contains(0), isTrue);
      expect(builtIndices.contains(5), isTrue);

      // Off-screen items MUST NOT be built
      expect(builtIndices.contains(50), isFalse,
          reason: 'Item 50 is off-screen and must not be instantiated');
      expect(builtIndices.contains(99), isFalse,
          reason: 'Item 99 is off-screen and must not be instantiated');

      // Scroll down
      await tester.drag(find.byType(ListView), const Offset(0, -1000));
      await tester.pump();

      // After scrolling down, off-screen items further down become built
      expect(
          builtIndices.contains(50) || builtIndices.any((i) => i > 15), isTrue);
    });
  });
}
