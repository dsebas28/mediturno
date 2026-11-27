import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediturno/features/doctors/domain/doctor_models.dart'
    show PageResult;
import 'package:mediturno/shared/widgets/paged_list_view.dart';

/// Servidor simulado: 3 páginas de 20 elementos.
Future<PageResult<int>> _fetch(List<int> calls, int page) async {
  calls.add(page);
  return PageResult(
    content: [for (var i = 0; i < 20; i++) page * 20 + i],
    page: page,
    totalElements: 60,
    last: page == 2,
  );
}

Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('pide la página siguiente al acercarse al final, y no más', (
    tester,
  ) async {
    final calls = <int>[];
    await tester.pumpWidget(
      _app(
        PagedListView<int>(
          fetch: (p) => _fetch(calls, p),
          itemBuilder: (_, n) => SizedBox(height: 60, child: Text('Fila $n')),
          empty: const Text('Vacío'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, [0]);
    expect(find.text('Fila 0'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Fila 59'),
      find.byType(ListView),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    expect(calls, [0, 1, 2]);

    // Ya en la última página: seguir desplazando no hace más peticiones.
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(calls, [0, 1, 2]);
  });

  testWidgets('muestra el estado vacío y se reinicia al cambiar la key', (
    tester,
  ) async {
    var empty = true;
    final calls = <int>[];
    Future<PageResult<int>> fetch(int page) async {
      calls.add(page);
      return empty
          ? const PageResult(content: [], page: 0, totalElements: 0, last: true)
          : _fetch([], page);
    }

    Widget list(String key) => _app(
      PagedListView<int>(
        key: ValueKey(key),
        fetch: fetch,
        itemBuilder: (_, n) => Text('Fila $n'),
        empty: const Text('Sin resultados'),
      ),
    );

    await tester.pumpWidget(list('a'));
    await tester.pumpAndSettle();
    expect(find.text('Sin resultados'), findsOneWidget);

    empty = false;
    await tester.pumpWidget(list('b'));
    await tester.pumpAndSettle();
    expect(find.text('Fila 0'), findsOneWidget);
    // La nueva key reinicia en la página 0. Como las filas son bajas y no llenan la pantalla,
    // pide la siguiente sin necesidad de desplazarse; con 40 filas ya se llena y se detiene.
    expect(calls, [0, 0, 1]);
  });
}
