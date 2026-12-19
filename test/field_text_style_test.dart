import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush/core/theme/app_text_styles.dart';
import 'package:rush/core/theme/app_theme.dart';
import 'package:rush/shared/widgets/app_text_field.dart';

void main() {
  testWidgets('typed field text is dark and readable', (tester) async {
    final controller = TextEditingController(text: '501234567');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppTextField(
            controller: controller,
            label: 'Mobile',
          ),
        ),
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.style?.color, const Color(0xFF171717));
    expect(field.style?.fontWeight, FontWeight.w400);
    expect(AppTextStyles.input.color, const Color(0xFF171717));
    expect(find.text('501234567'), findsOneWidget);

    final label = tester.widget<Text>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text && widget.textSpan?.toPlainText() == 'Mobile',
      ),
    );
    expect(label.textSpan?.style?.color, const Color(0xFF171717));
  });
}
