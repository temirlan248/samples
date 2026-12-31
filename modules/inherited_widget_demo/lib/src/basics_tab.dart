import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'accounts.dart';
import 'app_config.dart';
import 'build_counter.dart';

/// Хранит настройки и передаёт их вниз через [AppConfig].
class BasicsTab extends StatefulWidget {
  const BasicsTab({super.key});

  @override
  State<BasicsTab> createState() => _BasicsTabState();
}

class _BasicsTabState extends State<BasicsTab> {
  String _currency = '₸';
  bool _hideBalance = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          title: const Text('Скрыть баланс'),
          value: _hideBalance,
          onChanged: (value) => setState(() => _hideBalance = value),
        ),
        SwitchListTile(
          title: const Text(r'Знак $ вместо ₸'),
          value: _currency == r'$',
          onChanged: (value) => setState(() => _currency = value ? r'$' : '₸'),
        ),
        Expanded(
          child: AppConfig(
            currency: _currency,
            hideBalance: _hideBalance,
            // const: сам _Body при setState не строится,
            // обновляются только подписчики AppConfig.
            child: const _Body(),
          ),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const BuildCounter(label: 'AppConfig.of: подписан', builder: _currency),
        const BuildCounter(
          label: 'AppConfig.read: не подписан',
          builder: _currencyOnce,
        ),
        const BuildCounter(label: 'watch: всё состояние', builder: _accounts),
        const BuildCounter(
          label: 'select: только число счетов',
          builder: _accountsCount,
        ),
        const SizedBox(height: 16),
        FilledButton(
          // read, а не watch: в обработчике подписка не нужна.
          onPressed: () => context.read<AccountsNotifier>().topUp(1000),
          child: const Text('Пополнить на 1000'),
        ),
        TextButton(
          onPressed: () => context.read<AccountsNotifier>().load(),
          child: const Text('Загрузить заново'),
        ),
      ],
    );
  }

  static Widget _currency(BuildContext context) =>
      Text('Валюта: ${AppConfig.of(context).currency}');

  static Widget _currencyOnce(BuildContext context) =>
      Text('Валюта: ${AppConfig.read(context).currency}');

  static Widget _accounts(BuildContext context) {
    final config = AppConfig.of(context);
    return switch (context.watch<AccountsNotifier>().state) {
      AccountsLoading() => const Text('Загрузка…'),
      AccountsFailed() => const Text('Не удалось загрузить счета'),
      AccountsLoaded(:final total) => Text(
        config.hideBalance ? 'Всего: •••' : 'Всего: $total ${config.currency}',
      ),
    };
  }

  static Widget _accountsCount(BuildContext context) {
    final count = context.select<AccountsNotifier, int>(
      (notifier) => switch (notifier.state) {
        AccountsLoaded(:final accounts) => accounts.length,
        _ => 0,
      },
    );
    return Text('Счетов: $count');
  }
}
