
import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_hub/main.dart';

void main() {
  testWidgets('RecipeHub app displays welcome message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RecipeHubApp());

    expect(
      find.text('RecipeHub is Connected to Firebase!'),
      findsOneWidget,
    );
  });
}
