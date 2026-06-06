import 'package:flutter/material.dart';
import 'package:negative_harmony/src/rust/api/simple.dart';
import 'package:negative_harmony/src/rust/frb_generated.dart';

Future<void> main() async {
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
  String chordValue = "Cma";
  String keysValue = "C E G";
  List<String> btnNames = [
    "0",
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
    "10",
    "11",
  ];
  final chordController = TextEditingController();
  final keysController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        backgroundColor: Colors.pink.shade900,
        foregroundColor: Colors.white,
      ),
      body: Padding(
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
                setState(() {
                  chordValue = parseChordString(s: '$text');
                  keysValue = chordToKeys(s: parseChordString(s: '$text'));
                  keysController.text = keysValue;
                  btnNames = List.generate(12, (i) => i.toString());
                });
              },
            ),
            TextField(
              controller: keysController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Keys",
              ),
              onChanged: (text) {
                // setState(() => chord_value = parseChordString(s: '$text'));
                setState(() {
                  btnNames = List.generate(12, (i) => i.toString());
                });
              },
            ),

            const SizedBox(height: 20),

            // Row of 12 buttons (wrapped so it fits)
            Row(
              spacing: 0,
              //runSpacing: 8,
              children: List.generate(12, (i) {
                final label = "Btn ${btnNames[i]}";
                return ElevatedButton(
                  onPressed: () {
                    setState(() => chordValue = label);
                    chordController.text = label;
                  },
                  child: Text(label),
                );
              }),
            ),

            const SizedBox(height: 30),

            Text(
              '$chordValue $keysValue',
              style: const TextStyle(fontSize: 24),
            ),
          ],
        ),
      ),
    );
  }
}
