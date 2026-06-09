import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:negative_harmony/src/rust/api/simple.dart';
import 'package:negative_harmony/src/rust/frb_generated.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // persisted values
  String chordValue = "Cma";
  String keysValue = "C E G";
  Change change = Change.new();

  @override
  void initState() {
    super.initState();
    _loadSavedValues();
  }

  Future<void> _loadSavedValues() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      chordValue = prefs.getString('chordValue') ?? chordValue;
      keysValue = prefs.getString('keysValue') ?? keysValue;
    });
  }

  Future<void> _saveValues() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('chordValue', chordValue);
    await prefs.setString('keysValue', keysValue);
  }

  void _updateValues({String? chord, String? keys}) {
    setState(() {
      if (chord != null) chordValue = chord;
      if (keys != null) keysValue = keys;
    });
    _saveValues();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Image.asset(
                  'assets/images/FCircle_2048_small_trans.png',
                  fit: BoxFit.contain,
                  height: AppBar().preferredSize.height,
                ),
                const SizedBox(width: 8),
                const Text("Negative Harmony Calculator "),
              ],
            ),
          ),
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.yellow,
            dividerColor: Colors.red,

            tabs: [
              Tab(text: 'Chords'),
              Tab(text: 'Index', icon: Icon(Icons.view_list)),
              Tab(text: 'Settings', icon: Icon(Icons.settings)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Chords
            ChordsTab(
              initialChord: chordValue,
              initialKeys: keysValue,
              onChanged: (chord, keys) =>
                  _updateValues(chord: chord, keys: keys),
            ),

            // Tab 2: Keys
            KeysTab(
              initialKeys: keysValue,
              onChanged: (keys) => _updateValues(keys: keys),
            ),

            // Tab 3: Settings or debug view
            SettingsTab(
              chordValue: chordValue,
              keysValue: keysValue,
              onClear: () {
                _updateValues(chord: "Cma", keys: "C E G");
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Example Chords tab that keeps its state alive across tab switches
class ChordsTab extends StatefulWidget {
  final String initialChord;
  final String initialKeys;
  final void Function(String chord, String keys) onChanged;

  const ChordsTab({
    super.key,
    required this.initialChord,
    required this.initialKeys,
    required this.onChanged,
  });

  @override
  State<ChordsTab> createState() => _ChordsTabState();
}

class _ChordsTabState extends State<ChordsTab>
    with AutomaticKeepAliveClientMixin {
  late TextEditingController chordController;
  late TextEditingController keysController;
  List<String> btnNames = List.generate(12, (i) => i.toString());

  @override
  void initState() {
    super.initState();
    chordController = TextEditingController(text: widget.initialChord);
    keysController = TextEditingController(text: widget.initialKeys);
  }

  @override
  void dispose() {
    chordController.dispose();
    keysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // required for AutomaticKeepAliveClientMixin
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          TextField(
            controller: chordController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: "Chord",
            ),
            onChanged: (text) {
              final parsed = parseChordString(s: text);
              final keys = chordToKeys(s: parsed);
              setState(() {
                btnNames = List.generate(12, (i) => i.toString());
                keysController.text = keys;
              });
              widget.onChanged(parsed, keys);
            },
          ),
          const SizedBox(height: 8),
          TextField(
            controller: keysController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: "Keys",
            ),
            onChanged: (text) {
              setState(() {
                btnNames = List.generate(12, (i) => i.toString());
              });
              widget.onChanged(chordController.text, text);
            },
          ),
          const SizedBox(height: 20),
          // Wrap or Grid of buttons
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(12, (i) {
              final label = "Btn ${btnNames[i]}";
              return ElevatedButton(
                onPressed: () {
                  setState(() {
                    chordController.text = label;
                  });
                  widget.onChanged(label, keysController.text);
                },
                child: Text(label),
              );
            }),
          ),
          const SizedBox(height: 30),
          Text(
            '${chordController.text} ${keysController.text}',
            style: const TextStyle(fontSize: 24),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

/// Example Keys tab that keeps its state alive
class KeysTab extends StatefulWidget {
  final String initialKeys;
  final void Function(String keys) onChanged;

  const KeysTab({
    super.key,
    required this.initialKeys,
    required this.onChanged,
  });

  @override
  State<KeysTab> createState() => _KeysTabState();
}

class _KeysTabState extends State<KeysTab> with AutomaticKeepAliveClientMixin {
  late TextEditingController keysController;

  @override
  void initState() {
    super.initState();
    keysController = TextEditingController(text: widget.initialKeys);
  }

  @override
  void dispose() {
    keysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          TextField(
            controller: keysController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: "Keys",
            ),
            onChanged: (text) {
              widget.onChanged(text);
            },
          ),
          const SizedBox(height: 20),
          // Example content that benefits from keep-alive
          Expanded(
            child: ListView.builder(
              key: const PageStorageKey('keys_list'),
              itemCount: 2048,
              padding: EdgeInsets.only(
                top: 8,
                bottom: MediaQuery.of(context).padding.bottom + 8,
              ),
              itemExtent: 32,
              itemBuilder: (context, index) =>
                  ListTile(title: Text('Key item $index')),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}

/// Simple settings tab
class SettingsTab extends StatelessWidget {
  final String chordValue;
  final String keysValue;
  final VoidCallback onClear;

  const SettingsTab({
    super.key,
    required this.chordValue,
    required this.keysValue,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Chord: $chordValue', style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          Text('Keys: $keysValue', style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onClear,
            child: const Text('Reset to defaults'),
          ),
        ],
      ),
    );
  }
}
