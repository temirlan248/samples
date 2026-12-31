import 'package:animations_demo/animations_demo.dart';
import 'package:async_demo/async_demo.dart';
import 'package:inherited_widget_demo/inherited_widget_demo.dart';
import 'package:isolates_streams_demo/isolates_streams_demo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platform_channels_demo/platform_channels_demo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  installGlobalErrorHandlers();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.home = const HomeScreen()});

  /// Сценарии записи открывают сразу нужное демо.
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Демо ИПР',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: home,
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final _demos = <(String, String, WidgetBuilder)>[
    ('Async', 'Цель 1', (_) => const AsyncDemoScreen()),
    ('Изоляты и стримы', 'Цель 2', (_) => const IsolatesStreamsScreen()),
    ('Анимации', 'Цель 3', (_) => const AnimationsGallery()),
    ('InheritedWidget и DI', 'Цель 4', (_) => const InheritedWidgetScreen()),
    ('Platform channels', 'Цель 5', (_) => const PlatformChannelsScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Демо ИПР')),
      body: ListView(
        children: [
          for (final (title, goal, builder) in _demos)
            ListTile(
              title: Text(title),
              subtitle: Text(goal),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: builder)),
            ),
        ],
      ),
    );
  }
}
