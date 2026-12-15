import 'package:flutter_test/flutter_test.dart';
import 'package:classic_car_catalog/app/app.dart';
import 'package:classic_car_catalog/services/compare_service.dart';
import 'package:classic_car_catalog/services/local_storage_service.dart';

void main() {
  testWidgets('Classic Archive smoke test & navigation tabs render',
      (WidgetTester tester) async {
    final storageService = LocalStorageService(null);
    final compareService = CompareService();

    await tester.pumpWidget(ClassicCarApp(
      storageService: storageService,
      compareService: compareService,
    ));
    await tester.pumpAndSettle();

    // Verify app title appears
    expect(find.text('Classic Archive'), findsOneWidget);

    // Verify 4 bottom navigation items exist
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Cari'), findsOneWidget);
    expect(find.text('Favorit'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });
}
