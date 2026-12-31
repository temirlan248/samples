import 'package:flutter_test/flutter_test.dart';
import 'package:inherited_widget_demo/src/accounts.dart';
import 'package:inherited_widget_demo/src/inherited_widget_screen.dart';
import 'package:material_ui/material_ui.dart';

class FakeAccountsRepository implements AccountsRepository {
  bool fail = false;

  @override
  Future<List<Account>> loadAccounts() async {
    if (fail) throw Exception('нет сети');
    return const [
      Account(name: 'A', balance: 10),
      Account(name: 'B', balance: 20),
    ];
  }
}

void main() {
  test('notifier загружает счета из подменённого репозитория', () async {
    final notifier = AccountsNotifier(FakeAccountsRepository());
    addTearDown(notifier.dispose);

    await notifier.load();

    expect(
      notifier.state,
      isA<AccountsLoaded>().having((s) => s.total, 'total', 30),
    );
  });

  test('ошибка репозитория становится состоянием', () async {
    final notifier = AccountsNotifier(FakeAccountsRepository()..fail = true);
    addTearDown(notifier.dispose);

    await notifier.load();

    expect(notifier.state, isA<AccountsFailed>());
  });

  test('ответ после dispose не вызывает ошибку', () async {
    final notifier = AccountsNotifier(FakeAccountsRepository());
    final loading = notifier.load();
    notifier.dispose();

    await expectLater(loading, completes);
  });

  testWidgets('экран берёт данные из фейка и обновляется', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: InheritedWidgetScreen(repository: FakeAccountsRepository()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Всего: 30 ₸'), findsOneWidget);
    expect(find.text('Счетов: 2'), findsOneWidget);

    await tester.ensureVisible(find.text('Пополнить на 1000'));
    await tester.tap(find.text('Пополнить на 1000'));
    await tester.pumpAndSettle();
    expect(find.text('Всего: 1030 ₸'), findsOneWidget);

    await tester.tap(find.text('Скрыть баланс'));
    await tester.pumpAndSettle();
    expect(find.text('Всего: •••'), findsOneWidget);
  });
}
