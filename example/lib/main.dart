import 'package:gooey_nav_bar/gooey_nav_bar.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

/// Demo application for `gooey_nav_bar`.
class ExampleApp extends StatelessWidget {
  /// Creates the app.
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'gooey_nav_bar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      home: const DemoPage(),
    );
  }
}

/// A color set to try in the demo.
class Palette {
  /// Creates a palette.
  const Palette(this.name, this.background, this.style);

  /// Name shown in the selector.
  final String name;

  /// Page color.
  final Color background;

  /// Style of the bar.
  final GooeyNavStyle style;
}

const List<Palette> _palettes = <Palette>[
  // The defaults of the package.
  Palette('Grape', Color(0xFF3B2A72), GooeyNavStyle()),
  Palette(
    'Ocean',
    Color(0xFF0B2233),
    GooeyNavStyle(
      barColor: Color(0xFF17475F),
      fabGradient: LinearGradient(
        colors: <Color>[Color(0xFF2EE6C5), Color(0xFF1FA2FF)],
      ),
      fabOpenColor: Color(0xFF10344A),
      fabBorderColor: Color(0xFF2B6A85),
      glowColor: Color(0x802EE6C5),
      inactiveItemColor: Color(0xFF6FA8C0),
    ),
  ),
  Palette(
    'Sunset',
    Color(0xFFFDF1EA),
    GooeyNavStyle(
      barColor: Color(0xFFFFFFFF),
      barShadows: <BoxShadow>[
        BoxShadow(color: Color(0x22000000), blurRadius: 18),
      ],
      fabGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[Color(0xFFFFA63D), Color(0xFFFF4F5E)],
      ),
      fabOpenColor: Color(0xFFFFE3D6),
      fabBorderColor: Color(0xFFFF8A65),
      fabOpenIconColor: Color(0xFFE8434F),
      glowColor: Color(0x66FF6B4A),
      rippleColor: Color(0xFFFF6B4A),
      activeItemColor: Color(0xFFFF4F5E),
      inactiveItemColor: Color(0xFFB9AAA4),
    ),
  ),
];

/// Lets you play with the options of the bar.
class DemoPage extends StatefulWidget {
  /// Creates the page.
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  int _index = 0;
  int _actions = 3;
  double _milliseconds = 900;
  double _gooeyness = 0.5;
  Palette _palette = _palettes.first;

  static const List<(IconData, String)> _allActions = <(IconData, String)>[
    (Icons.videocam_outlined, 'Video call'),
    (Icons.edit_calendar_outlined, 'New event'),
    (Icons.sensors, 'Go live'),
    (Icons.photo_camera_outlined, 'Photo'),
    (Icons.mic_none, 'Audio'),
  ];

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 1),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final bool light = _palette.background.computeLuminance() > 0.5;
    final Color text = light ? Colors.black87 : Colors.white;

    return Scaffold(
      backgroundColor: _palette.background,
      // Shows the page behind the notch.
      extendBody: true,
      body: SafeArea(
        child: DefaultTextStyle.merge(
          style: TextStyle(color: text),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: <Widget>[
              Text(
                _index == 0 ? 'Agenda' : 'People',
                style: TextStyle(color: text, fontSize: 32),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  for (final Palette palette in _palettes)
                    ChoiceChip(
                      label: Text(palette.name),
                      selected: palette == _palette,
                      onSelected: (_) => setState(() => _palette = palette),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Actions: $_actions'),
              Slider(
                value: _actions.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                onChanged: (v) => setState(() => _actions = v.round()),
              ),
              Text('Opening: ${_milliseconds.round()} ms'),
              Slider(
                value: _milliseconds,
                min: 300,
                max: 2500,
                onChanged: (v) => setState(() => _milliseconds = v),
              ),
              Text('Gooeyness: ${_gooeyness.toStringAsFixed(2)}'),
              Slider(
                value: _gooeyness,
                onChanged: (v) => setState(() => _gooeyness = v),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: GooeyNavBar(
        currentIndex: _index,
        onItemTap: (index) => setState(() => _index = index),
        style: _palette.style.copyWith(
          openDuration: Duration(milliseconds: _milliseconds.round()),
          gooeyness: _gooeyness,
        ),
        items: const <GooeyNavItem>[
          GooeyNavItem(
            icon: Icons.calendar_today_outlined,
            activeIcon: Icons.calendar_today,
            label: 'Agenda',
          ),
          GooeyNavItem(
            icon: Icons.people_outline,
            activeIcon: Icons.people,
            label: 'People',
          ),
        ],
        actions: <GooeyNavAction>[
          for (final (IconData icon, String label) in _allActions.take(
            _actions,
          ))
            GooeyNavAction(
              icon: icon,
              label: label,
              onPressed: () => _say(label),
            ),
        ],
      ),
    );
  }
}
