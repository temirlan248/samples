import 'package:demo_kit/demo_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'build_counter.dart';

/// Поля, на которые можно подписаться по отдельности.
enum ProfileAspect { name, balance }

/// InheritedModel = InheritedWidget с частичной подпиской.
class ProfileModel extends InheritedModel<ProfileAspect> {
  const ProfileModel({
    super.key,
    required this.name,
    required this.balance,
    required super.child,
  });

  final String name;
  final int balance;

  static String nameOf(BuildContext context) =>
      InheritedModel.inheritFrom<ProfileModel>(
        context,
        aspect: ProfileAspect.name,
      )!.name;

  static int balanceOf(BuildContext context) =>
      InheritedModel.inheritFrom<ProfileModel>(
        context,
        aspect: ProfileAspect.balance,
      )!.balance;

  /// Без аспекта: подписка на всю модель.
  static ProfileModel of(BuildContext context) =>
      InheritedModel.inheritFrom<ProfileModel>(context)!;

  /// Шаг 1: изменилось ли хоть что-нибудь.
  @override
  bool updateShouldNotify(ProfileModel oldWidget) =>
      name != oldWidget.name || balance != oldWidget.balance;

  /// Шаг 2, для каждого подписчика: изменилось ли то, что ему нужно.
  @override
  bool updateShouldNotifyDependent(
    ProfileModel oldWidget,
    Set<ProfileAspect> dependencies,
  ) =>
      (name != oldWidget.name && dependencies.contains(ProfileAspect.name)) ||
      (balance != oldWidget.balance &&
          dependencies.contains(ProfileAspect.balance));
}

class AspectsTab extends StatefulWidget {
  const AspectsTab({super.key});

  @override
  State<AspectsTab> createState() => _AspectsTabState();
}

class _AspectsTabState extends State<AspectsTab> {
  String _name = 'Алия';
  int _balance = 1000;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DemoSection(
          title: 'InheritedModel: подписка на одно поле',
          hint:
              'Меняем баланс: подписчик имени не перестраивается. '
              'Так же устроены MediaQuery.sizeOf и paddingOf.',
          children: [
            ProfileModel(
              name: _name,
              balance: _balance,
              child: const Column(
                children: [
                  BuildCounter(label: 'Аспект name', builder: _nameText),
                  BuildCounter(label: 'Аспект balance', builder: _balanceText),
                  BuildCounter(label: 'Вся модель', builder: _allText),
                ],
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                FilledButton(
                  onPressed: () => setState(() => _balance += 500),
                  child: const Text('Изменить баланс'),
                ),
                OutlinedButton(
                  onPressed: () => setState(
                    () => _name = _name == 'Алия' ? 'Данияр' : 'Алия',
                  ),
                  child: const Text('Изменить имя'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static Widget _nameText(BuildContext context) =>
      Text(ProfileModel.nameOf(context));

  static Widget _balanceText(BuildContext context) =>
      Text('${ProfileModel.balanceOf(context)} ₸');

  static Widget _allText(BuildContext context) {
    final profile = ProfileModel.of(context);
    return Text('${profile.name}, ${profile.balance} ₸');
  }
}
