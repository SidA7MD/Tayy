import 'package:tayy_ui/tayy_ui.dart';

void main() {
  runApp(const TayyApp());
}

/// The customer app. Its screens arrive with their tasks; for now it shows that the Tayy theme and font load.
class TayyApp extends StatelessWidget {
  const TayyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tayy',
      theme: tayyTheme(),
      home: Scaffold(
        body: Center(child: Text('طيّ · Tayy', style: TayyText.title)),
      ),
    );
  }
}
