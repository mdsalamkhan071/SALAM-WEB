
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SalamWeb());
}

class SalamWeb extends StatelessWidget {
  const SalamWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SALAM WEB',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, String>> links = [];

  @override
  void initState() {
    super.initState();
    loadLinks();
  }

  Future<void> loadLinks() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('links') ?? [];

    setState(() {
      links = saved.map((item) {
        final parts = item.split('|');
        return {'name': parts[0], 'url': parts[1]};
      }).toList();
    });
  }

  Future<void> saveLinks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'links',
      links.map((e) => '${e['name']}|${e['url']}').toList(),
    );
  }

  void addLink() {
    final name = TextEditingController();
    final url = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Website'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Website Name'),
            ),
            TextField(
              controller: url,
              decoration: const InputDecoration(labelText: 'Website URL'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              String address = url.text.trim();
              if (!address.startsWith('http://') &&
                  !address.startsWith('https://')) {
                address = 'https://$address';
              }
              if (name.text.trim().isEmpty || address.length < 9) return;

              setState(() {
                links.add({
                  'name': name.text.trim(),
                  'url': address,
                });
              });
              saveLinks();
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void openWebsite(String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BrowserPage(url: url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SALAM WEB',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: links.isEmpty
          ? const Center(child: Text('No websites added yet'))
          : ListView.builder(
              itemCount: links.length,
              itemBuilder: (context, index) {
                final link = links[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(link['name']!),
                    subtitle: Text(link['url']!),
                    onTap: () => openWebsite(link['url']!),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        setState(() => links.removeAt(index));
                        saveLinks();
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: addLink,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class BrowserPage extends StatefulWidget {
  final String url;

  const BrowserPage({super.key, required this.url});

  @override
  State<BrowserPage> createState() => _BrowserPageState();
}

class _BrowserPageState extends State<BrowserPage> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Website'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.reload(),
          ),
        ],
      ),
      body: WebViewWidget(controller: controller),
    );
  }
}
