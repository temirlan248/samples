import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'accounts.dart';
import 'aspects_tab.dart';
import 'basics_tab.dart';
import 'notifier_tab.dart';
import 'traps_tab.dart';

/// Точка сборки: здесь выбирается реализация репозитория.
class InheritedWidgetScreen extends StatelessWidget {
  const InheritedWidgetScreen({
    super.key,
    this.repository = const DemoAccountsRepository(),
  });

  final AccountsRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AccountsRepository>.value(value: repository),
        ChangeNotifierProvider(
          create: (context) {
            final notifier = AccountsNotifier(
              context.read<AccountsRepository>(),
            );
            unawaited(notifier.load());
            return notifier;
          },
        ),
      ],
      child: const _Tabs(),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('InheritedWidget и DI'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Основа'),
              Tab(text: 'Аспекты'),
              Tab(text: 'Notifier'),
              Tab(text: 'Ловушки'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [BasicsTab(), AspectsTab(), NotifierTab(), TrapsTab()],
        ),
      ),
    );
  }
}
