import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:orbitask/core/app_icons.dart';
import 'package:orbitask/core/list_icons.dart';
import 'package:orbitask/widgets/today_icon.dart';

void main() {
  group('Iconos de listas', () {
    test('cada lista tiene contorno y relleno distintos', () {
      for (final option in listIconOptions) {
        final regular = listIconData(option.key);
        final filled = listIconData(option.key, filled: true);
        expect(regular, isNot(filled), reason: option.key);
        expect(regular.fontFamily, 'FluentSystemIcons-Regular');
        expect(filled.fontFamily, 'FluentSystemIcons-Filled');
      }
    });

    test('las claves antiguas con emoji siguen funcionando', () {
      expect(listIconData('📚'), AppIcons.school);
      expect(listIconData('📚', filled: true), AppIcons.schoolFilled);
    });

    test('una clave desconocida usa la carpeta', () {
      expect(listIconData('no-existe'), AppIcons.folder);
      expect(listIconData('no-existe', filled: true), AppIcons.folderFilled);
    });
  });

  test('los iconos del menú tienen su versión rellena', () {
    const pairs = [
      (AppIcons.home, AppIcons.homeFilled),
      (AppIcons.today, AppIcons.todayFilled),
      (AppIcons.star, AppIcons.starFilled),
      (AppIcons.completed, AppIcons.completedFilled),
      (AppIcons.trash, AppIcons.trashFilled),
    ];
    for (final (regular, filled) in pairs) {
      expect(
        regular.codePoint == filled.codePoint &&
            regular.fontFamily == filled.fontFamily,
        isFalse,
      );
    }
  });

  testWidgets('el icono de Hoy muestra el día del mes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Row(
          children: [
            TodayIcon(now: DateTime(2026, 12, 10)),
            TodayIcon(filled: true, now: DateTime(2026, 12, 3)),
          ],
        ),
      ),
    );
    expect(find.text('10'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.byIcon(AppIcons.today), findsOneWidget);
    expect(find.byIcon(AppIcons.todayFilled), findsOneWidget);
  });
}
