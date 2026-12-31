import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'demo_server.dart';
import 'file_tab.dart';
import 'posts_api.dart';
import 'posts_tab.dart';
import 'speed_tab.dart';

class AsyncDemoScreen extends StatefulWidget {
  const AsyncDemoScreen({super.key});

  @override
  State<AsyncDemoScreen> createState() => _AsyncDemoScreenState();
}

class _AsyncDemoScreenState extends State<AsyncDemoScreen> {
  final _client = http.Client();

  // Future создаётся один раз. Если создать его в build,
  // FutureBuilder начинал бы заново при каждом перестроении.
  late final Future<DemoServer> _server = DemoServer.start();

  @override
  void dispose() {
    _client.close();
    unawaited(_server.then((server) => server.close()));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Async'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'API'),
              Tab(text: 'Скорость'),
              Tab(text: 'Файл'),
            ],
          ),
        ),
        body: FutureBuilder(
          future: _server,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Сервер: ${snapshot.error}'));
            }
            final server = snapshot.data;
            if (server == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final api = PostsApi(_client, baseUri: server.uri);
            return TabBarView(
              children: [
                PostsTab(api: api),
                SpeedTab(api: api),
                const FileTab(),
              ],
            );
          },
        ),
      ),
    );
  }
}
