import 'package:flutter_test/flutter_test.dart';
import 'package:studdybuddy/app.dart';

void main() {
  testWidgets('renders the login placeholder on start', (tester) async {
    // Arrange / Act
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    // Assert
    expect(find.text('Login'), findsWidgets);
  });
}
