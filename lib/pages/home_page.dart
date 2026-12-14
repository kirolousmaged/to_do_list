// ============================================================================
// home_page.dart — THE BRAIN & MAIN SCREEN OF THE APP
// Responsibilities:
//   1. Holds the live list of tasks (`toDoList`) in memory.
//   2. Loads saved tasks from phone storage on startup & saves on every change.
//   3. Draws the screen (AppBar, scrollable task list, bottom input + Add button).
//   4. Pattern: "Data flows DOWN" (HomePage -> TodoList) and
//               "Events flow UP"  (TodoList calls callbacks -> HomePage updates state).
// ================================================================mak============

// `dart:convert` is a built-in Dart library that provides `jsonEncode()` and `jsonDecode()`.
// Phone storage (SharedPreferences) can only store simple types like String/int/bool,
// so we use JSON to turn our List into a String when saving, and back into a List when loading.
import 'dart:convert';

// Flutter's Material UI toolkit (Scaffold, AppBar, ListView, TextField, ElevatedButton, etc.).
import 'package:flutter/material.dart';

// Third-party package that stores key-value data permanently on the device
// so tasks stay saved even after the user closes and reopens the app.
import 'package:shared_preferences/shared_preferences.dart';

// Imports our reusable single-task card widget (`TodoList`) from lib/utils/todo_list.dart.
import 'package:to_do_list/utils/todo_list.dart';

// Concept (StatefulWidget):
// Unlike a StatelessWidget ("printed poster"), a StatefulWidget is like a "whiteboard" —
// its content changes while the app is running (adding, checking, or deleting tasks).
// A StatefulWidget always comes in TWO classes:
//   1. `HomePage` (the outer widget shell, immutable)
//   2. `_HomePageState` (the companion memory/state object that holds changing data)
class HomePage extends StatefulWidget {
  // Constructor forwarding the optional widget key to StatefulWidget.
  const HomePage({super.key});

  // `createState()` creates and links the `_HomePageState` object to this `HomePage`.
  // `=>` (arrow syntax) is shorthand for `{ return _HomePageState(); }`.
  @override
  State<HomePage> createState() => _HomePageState();
}

// Holds all mutable data and logic for HomePage.
// Concept (Privacy in Dart): Starting a name with `_` (like `_HomePageState`,
// `_controller`, `_storageKey`, `_loadTasks`) makes it PRIVATE to this file only.
class _HomePageState extends State<HomePage> {
  // The label/key name we use inside SharedPreferences (like the name written on a storage box).
  // `static const` means one fixed, compile-time constant shared across the class.
  static const String _storageKey = 'todo_list';

  // Concept (TextEditingController):
  // Acts like a remote control for our TextField:
  //   - `_controller.text` reads whatever the user typed.
  //   - `_controller.clear()` empties the text box after adding a task.
  final _controller = TextEditingController();

  // Our in-memory list of tasks.
  // Each task is a 2-element List: [0] = task name (String), [1] = completed? (bool).
  // Example: `toDoList[0][0]` is 'Code With Otabek', `toDoList[0][1]` is `true`.
  // These 4 items are only used on the very first launch before anything is saved on the phone.
  List toDoList = [
    ['Code With Otabek', true],
    ['Learn Flutter', true],
    ['Drink Coffee', false],
    ['Explore Firebase', false],
  ];

  // Concept (Widget Lifecycle — initState):
  // Flutter calls `initState()` ONCE automatically right when HomePage is created,
  // before `build()` draws the first frame. Ideal for loading initial data from storage.
  @override
  void initState() {
    super.initState(); // Required: lets Flutter finish its own setup first.
    _loadTasks(); // Kick off loading any saved tasks from phone storage.
  }

  // Concept (Widget Lifecycle — dispose):
  // Flutter calls `dispose()` when HomePage is permanently removed from memory.
  // Controllers hold listeners/memory, so we must dispose them to prevent memory leaks.
  @override
  void dispose() {
    _controller.dispose(); // Release TextEditingController resources.
    super.dispose(); // Required: always call super.dispose() at the end.
  }

  // Concept (Asynchronous Programming — Future, async, await):
  // Reading from phone storage takes a few milliseconds. Marking the function `async`
  // lets us `await` slow disk operations in the background WITHOUT freezing the UI.
  // `Future<void>` means "this will finish later and won't return a value."
  Future<void> _loadTasks() async {
    // Open the phone's SharedPreferences storage (pauses this function until ready).
    final prefs = await SharedPreferences.getInstance();

    // Try to read the saved JSON string using our key `'todo_list'`.
    // Returns `null` if the user has never saved anything yet.
    final savedData = prefs.getString(_storageKey);

    // Safety check:
    //   - `savedData != null`: we actually have saved tasks to load.
    //   - `mounted`: this screen is still open (prevents calling setState on a closed screen).
    if (savedData != null && mounted) {
      // `jsonDecode()` parses the JSON text string back into a Dart List of Lists.
      final List decoded = jsonDecode(savedData);

      // Concept (setState):
      // Simply changing `toDoList = ...` does NOT update the screen!
      // Wrapping the change in `setState(() { ... })` notifies Flutter:
      // "State changed — please call build() again to redraw the screen."
      setState(() {
        // Convert each decoded item into a mutable List so we can toggle [1] later.
        toDoList = decoded.map((item) => List.from(item)).toList();
      });
    }
  }

  // Writes the current `toDoList` permanently to phone storage.
  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    // `jsonEncode(toDoList)` converts our Dart List into a single JSON text string,
    // e.g. `[["Learn Flutter",true],["Drink Coffee",false]]`, and stores it under `_storageKey`.
    await prefs.setString(_storageKey, jsonEncode(toDoList));
  }

  // Runs when the user taps a task's checkbox. `index` tells us WHICH task was tapped.
  void checkBoxChanged(int index) {
    setState(() {
      // `!` (logical NOT) flips `true` -> `false` and `false` -> `true`.
      toDoList[index][1] = !toDoList[index][1];
    });
    _saveTasks(); // Immediately save the updated state to phone storage.
  }

  // Runs when the user taps the "Add Task" button or presses Done on the keyboard.
  void saveNewTask() {
    // `.trim()` strips accidental spaces from the start/end of what the user typed.
    final text = _controller.text.trim();
    // Guard clause: if the box is empty (or only spaces), exit early and don't add a blank task.
    if (text.isEmpty) return;

    setState(() {
      // Add the new task to the end of the list, starting as not completed (`false`).
      toDoList.add([text, false]);
      // Clear the input field so it's ready for the next task.
      _controller.clear();
    });
    _saveTasks(); // Save the new task to phone storage.
  }

  // Runs when the user swipes a card left and taps the red delete button.
  void deleteTask(int index) {
    setState(() {
      // Removes the task at position `index` and shifts remaining items up.
      toDoList.removeAt(index);
    });
    _saveTasks(); // Save the updated list to phone storage.
  }

  // `build()` describes the entire UI of HomePage.
  // Flutter automatically re-runs `build()` every time `setState()` is called.
  @override
  Widget build(BuildContext context) {
    // Concept (Scaffold):
    // Gives a screen its standard Material layout slots: `appBar` (top),
    // `body` (main scrollable area), and `floatingActionButton` (floating bottom area).
    return Scaffold(
      // Hex color format in Flutter: `0x` + `FF` (100% opacity) + `0F1117` (RGB hex).
      backgroundColor: const Color(0xFF0F1117),

      // Top header bar of the screen.
      appBar: AppBar(
        title: const Text(
          'Simple Todo',
          style: TextStyle(
            fontWeight: FontWeight.w700, // Bold font weight (w400 = normal, w700 = bold).
            letterSpacing: 0.6, // Slightly widens space between letters for a cleaner title.
          ),
        ),
        centerTitle: true, // Centers the title horizontally on both Android and iOS.
        elevation: 0, // Removes the shadow below the AppBar for a sleek flat dark look.
        backgroundColor: const Color(0xFF161922), // Dark slate header background.
        foregroundColor: const Color(0xFFF8FAFC), // Off-white color for title text & icons.
      ),

      // Concept (ListView.builder):
      // Unlike a regular Column, ListView scrolls automatically AND `.builder` builds
      // items LAZILY (only creates the cards currently visible on screen — fast even for 1000+ tasks).
      body: ListView.builder(
        // Extra 160px empty space at the bottom so the last task can scroll above the input + button.
        padding: const EdgeInsets.only(bottom: 160),
        // Tells ListView how many total items to build (0 up to `toDoList.length - 1`).
        itemCount: toDoList.length,
        // Builder callback: Flutter calls this function once for each visible row `index`.
        itemBuilder: (BuildContext context, index) {
          // Creates one `TodoList` card widget for the task at `index`.
          // Data flows DOWN (`taskName`, `taskCompleted`),
          // Events flow UP via callback functions (`onChanged`, `deleteFunction`).
          return TodoList(
            taskName: toDoList[index][0], // Pass the task's String title.
            taskCompleted: toDoList[index][1], // Pass the task's bool done status.
            // Anonymous arrow function: when Checkbox fires `onChanged`, call `checkBoxChanged(index)`.
            onChanged: (value) => checkBoxChanged(index),
            // Anonymous arrow function: when delete fires, call `deleteTask(index)`.
            deleteFunction: (contex) => deleteTask(index),
          );
        },
      ),

      // Positions the `floatingActionButton` slot centered at the bottom instead of bottom-right.
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      // Floating bottom area holding our stacked TextField + full-width "Add Task" button.
      floatingActionButton: Padding(
        // 20px horizontal margin on left & right so it aligns neatly with the task cards above.
        padding: const EdgeInsets.symmetric(horizontal: 20),
        // Concept (Column): Arranges child widgets vertically (top to bottom).
        child: Column(
          // `MainAxisSize.min` tells the Column to wrap tightly around its children's height
          // instead of expanding vertically to fill the entire screen.
          mainAxisSize: MainAxisSize.min,
          children: [
            // Input field where the user types a new task.
            TextField(
              controller: _controller, // Links this input box to `_controller` so we can read/clear it.
              style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 15), // Color & size of typed text.
              cursorColor: const Color(0xFFF59E0B), // Warm amber blinking text cursor.
              textInputAction: TextInputAction.done, // Sets the keyboard's return key to "Done".
              // Pressing "Done" on the keyboard also triggers `saveNewTask()`.
              // `_` means "ignore the string argument passed by onSubmitted".
              onSubmitted: (_) => saveNewTask(),
              // `InputDecoration` controls the visual appearance of the TextField.
              decoration: InputDecoration(
                hintText: 'Write a new task...', // Faint guide text shown when the box is empty.
                hintStyle: const TextStyle(color: Color(0xFF64748B)), // Muted slate hint color.
                // Decorative icon placed inside the left edge of the text box.
                prefixIcon: const Icon(
                  Icons.edit_outlined,
                  color: Color(0xFF64748B),
                  size: 20,
                ),
                filled: true, // Required for `fillColor` to paint the inside of the text box.
                fillColor: const Color(0xFF1C202B), // Elevated dark surface color.
                // Inner padding between the text and the outer border.
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                // Border style when the TextField is NOT currently tapped/focused.
                enabledBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFF2A3040),
                  ),
                  borderRadius: BorderRadius.circular(30), // Pill-shaped rounded corners.
                ),
                // Border style when the user taps into the TextField to type.
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(
                    color: Color(0xFFF59E0B), // Highlights in warm amber when active.
                    width: 1.8,
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),

            // Invisible 12px vertical spacer between the TextField and the Add Task button.
            const SizedBox(height: 12),

            // Concept (SizedBox): Forces its child to an exact width and height.
            SizedBox(
              // `double.infinity` means "stretch as wide as the parent Column allows"
              // so the button matches the exact width of the TextField above it.
              width: double.infinity,
              height: 52, // Fixed height for a comfortable mobile tap target.
              // `ElevatedButton.icon` builds a raised Material button with an icon + text label.
              child: ElevatedButton.icon(
                onPressed: saveNewTask, // Passing the function reference directly (no `()` so it runs on tap).
                icon: const Icon(Icons.add_rounded, size: 22), // Plus icon on the left of the label.
                label: const Text(
                  'Add Task',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600, // Semi-bold button label.
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF59E0B), // Warm amber button fill.
                  foregroundColor: const Color(0xFF0F1117), // Dark text/icon for crisp contrast on amber.
                  elevation: 4, // Shadow depth lifting the button off the background.
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30), // Matches the pill shape of the TextField.
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
