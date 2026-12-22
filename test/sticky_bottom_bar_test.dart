import 'package:feedkhata/core/theme/app_theme.dart';
import 'package:feedkhata/core/widgets/sticky_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpBar(
    WidgetTester tester, {
    required String? summary,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          bottomNavigationBar: StickyBottomBar(
            buttonLabel: 'Save sale',
            summary: summary,
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders without summary', (tester) async {
    await pumpBar(tester, summary: null);
    expect(find.text('Save sale'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders with summary without layout exception', (tester) async {
    await pumpBar(tester, summary: 'Rs 100.00');
    expect(find.text('Save sale'), findsOneWidget);
    expect(find.text('Rs 100.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
