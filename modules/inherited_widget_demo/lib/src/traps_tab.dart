import 'package:demo_kit/demo_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'app_config.dart';

class TrapsTab extends StatelessWidget {
  const TrapsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        _NearestSection(),
        _WrongContextSection(),
        _LifecycleSection(),
      ],
    );
  }
}

class _NearestSection extends StatelessWidget {
  const _NearestSection();

  @override
  Widget build(BuildContext context) {
    return const DemoSection(
      title: 'Побеждает ближайший',
      hint: 'Так Theme меняет цвета только у части экрана.',
      children: [
        AppConfig(
          currency: '₸',
          hideBalance: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CurrencyText('Снаружи'),
              AppConfig(
                currency: '€',
                hideBalance: false,
                child: _CurrencyText('Внутри второго AppConfig'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CurrencyText extends StatelessWidget {
  const _CurrencyText(this.label);

  final String label;

  @override
  Widget build(BuildContext context) =>
      Text('$label: ${AppConfig.of(context).currency}');
}

class _WrongContextSection extends StatelessWidget {
  const _WrongContextSection();

  static String _describe(BuildContext context) =>
      AppConfig.maybeOf(context)?.currency ?? 'не найден';

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'Не тот context',
      hint: 'Поиск идёт только вверх от context.',
      children: [
        AppConfig(
          currency: '₸',
          hideBalance: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Этот context принадлежит виджету ВЫШЕ AppConfig.
              Text('context из build: ${_describe(context)}'),
              Builder(
                // А этот уже под AppConfig.
                builder: (inner) =>
                    Text('context из Builder: ${_describe(inner)}'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Где реагировать на смену зависимости, например загрузить данные заново.
class _LifecycleSection extends StatefulWidget {
  const _LifecycleSection();

  @override
  State<_LifecycleSection> createState() => _LifecycleSectionState();
}

class _LifecycleSectionState extends State<_LifecycleSection> {
  String _currency = '₸';

  @override
  Widget build(BuildContext context) {
    return DemoSection(
      title: 'initState и didChangeDependencies',
      hint: 'initState один раз, didChangeDependencies при каждой смене.',
      children: [
        AppConfig(
          currency: _currency,
          hideBalance: false,
          child: const _RateLoader(),
        ),
        OutlinedButton(
          onPressed: () =>
              setState(() => _currency = _currency == '₸' ? '€' : '₸'),
          child: const Text('Сменить валюту'),
        ),
      ],
    );
  }
}

class _RateLoader extends StatefulWidget {
  const _RateLoader();

  @override
  State<_RateLoader> createState() => _RateLoaderState();
}

class _RateLoaderState extends State<_RateLoader> {
  final _log = <String>[];

  @override
  void initState() {
    super.initState();
    // AppConfig.of(context) здесь вызовет ошибку в debug:
    // подписка есть, а повторно initState не вызовется.
    _log.add('initState');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // setState не нужен: build всё равно будет следующим.
    _log.add('didChangeDependencies: ${AppConfig.of(context).currency}');
  }

  @override
  Widget build(BuildContext context) => Text(_log.join('\n'));
}
