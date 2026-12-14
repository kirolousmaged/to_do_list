// ============================================================================
// main.dart — THE STARTING POINT OF THE ENTIRE APP
// Flow when you tap the app icon:
//   main() -> runApp(MyApp) -> MaterialApp -> HomePage (in home_page.dart)
// ============================================================================

// Imports Flutter's built-in Material Design library.
// This gives us access to MaterialApp, Widget, BuildContext, colors, icons, etc.
import 'package:flutter/material.dart';

// Imports our custom HomePage screen from lib/pages/home_page.dart
// so we can display it as the first screen when the app opens.
import 'package:to_do_list/pages/home_page.dart';

// `main()` is the mandatory entry point of every Dart/Flutter program.
// `void` means this function does not return any value when it finishes.
void main() {
  // Everything in Flutter is a "Widget" (text, buttons, padding, entire screens).
  // `runApp()` hands our root widget (MyApp) to Flutter so it can draw it on screen.
  // `const` means "create this widget once at compile time and reuse it forever"
  // which improves performance and saves memory.
  runApp(const MyApp());
}

// `class MyApp extends StatelessWidget`:
// - `extends` means MyApp inherits all the abilities of Flutter's StatelessWidget.
// - Concept (StatelessWidget): Think of a StatelessWidget like a printed poster.
//   Once drawn, it does not store changing data or redraw itself on its own.
//   MyApp doesn't hold tasks or counters, so StatelessWidget is all it needs.
class MyApp extends StatelessWidget {
  // Constructor: how Dart creates a `MyApp` object.
  // `{super.key}` accepts an optional ID tag (`key`) and forwards it to the parent
  // `StatelessWidget` class so Flutter can efficiently identify this widget in the tree.
  const MyApp({super.key});

  // `@override` tells Dart we are intentionally replacing the parent class's
  // default `build()` method with our own custom UI blueprint.
  @override
  // `build()` is called by Flutter whenever it needs to draw this widget.
  // `BuildContext context` is like a GPS location: it tells this widget where it
  // sits inside the widget tree (used for finding themes, screen size, navigation, etc.).
  Widget build(BuildContext context) {
    // `MaterialApp` is the outer shell of the whole app.
    // It sets up Material Design styling, default fonts, text direction, and navigation.
    // Widgets like Scaffold, AppBar, and TextField require a MaterialApp above them.
    return MaterialApp(
      // Turns off the red "DEBUG" ribbon in the top-right corner during development.
      debugShowCheckedModeBanner: false,
      // `home:` sets the very first screen the user sees when the app launches.
      home: HomePage(),
    );
  }
}
