// osprey: namespace=flutter_app
// osprey: module=App

import 'package:flutter/material.dart';

/// Verbatim Flutter Counter App written in Dart-flavor Osprey ([FLAVOR-DART-FLUTTER]).
class CounterApp extends StatefulWidget {
  const CounterApp({super.key});

  @override
  State<CounterApp> createState() => AppState();
}

class AppState extends State<CounterApp> {
  int count = 0;
  bool darkMode = false;

  void increment() => setState(() { count = satAdd(count, 1); });
  void decrement() => setState(() { count = count > 0 ? satSub(count, 1) : 0; });
  void reset() => setState(() { count = 0; });
  void toggleTheme() => setState(() { darkMode = !darkMode; });

  Widget buildActions(String themeLabel) => Row(
    mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      ElevatedButton(onPressed: () => decrement(), child: const Text('- 1')),
      ElevatedButton(onPressed: () => reset(), child: const Text('Reset')),
      ElevatedButton(onPressed: () => toggleTheme(), child: Text(themeLabel)),
    ],
  );
  @override
  Widget build(BuildContext _context) {
    final theme = darkMode ? ThemeData.dark() : ThemeData.light();
    final scheme = theme.colorScheme;
    final captionStyle = TextStyle(fontSize: 16.0, color: scheme.onSurface, weight: 400);
    final countStyle = TextStyle(fontSize: 64.0, color: scheme.primary, weight: 700);
    final titleStyle = TextStyle(fontSize: 24.0, color: scheme.onPrimary, weight: 700);
    final body = Column(
      mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center,
      children: [Text('You have pushed the button this many times:', style: captionStyle), Text('$count', style: countStyle), buildActions(darkMode ? 'Light Theme' : 'Dark Theme')],
    );
    return MaterialApp(
      title: 'Flutter Demo', theme: theme,
      home: Scaffold(
        appBar: AppBar(title: Text('Flutter Counter (Osprey Dart)', style: titleStyle), backgroundColor: scheme.primary),
        body: Center(child: Padding(padding: EdgeInsets.all(24.0), child: body)),
        floatingActionButton: FloatingActionButton(tooltip: '+ Increment', child: const Icon(Icons.add, size: 24.0), onPressed: () => increment()),
      ),
    );
  }
}

void main() {
  runApp(const CounterApp());
}
