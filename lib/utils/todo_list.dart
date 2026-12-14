// ============================================================================
// todo_list.dart — A REUSABLE SINGLE TASK CARD WIDGET
// Concept (Componentization):
//   Instead of stuffing all card UI inside home_page.dart, we extract one task
//   row into its own clean widget (`TodoList`). HomePage creates one `TodoList`
//   per task in `toDoList`.
// ============================================================================

// Flutter's Material UI widgets (Padding, Container, Row, Checkbox, Text, Expanded, etc.).
import 'package:flutter/material.dart';

// Third-party `flutter_slidable` package that adds swipe-to-reveal actions (like iOS Mail).
import 'package:flutter_slidable/flutter_slidable.dart';

// Concept (StatelessWidget):
// `TodoList` does NOT own or modify the task list itself.
// It simply displays whatever `taskName` and `taskCompleted` HomePage gives it,
// and notifies HomePage through `onChanged` / `deleteFunction` when the user interacts with it.
class TodoList extends StatelessWidget {
  // Constructor with named, `required` parameters.
  // `this.taskName` automatically assigns the passed argument to the `final taskName` field below.
  const TodoList({
    super.key,
    required this.taskName,
    required this.taskCompleted,
    required this.onChanged,
    required this.deleteFunction,
  });

  // `final` means these fields are set once when this widget is constructed and never mutated.
  // When a task changes in HomePage, setState() creates a brand-new TodoList with the new values.
  final String taskName; // The text displayed on this card.
  final bool taskCompleted; // `true` = checked/crossed out, `false` = active.

  // Concept (Callback Functions):
  // Functions in Dart are values you can pass into widgets like any other parameter.
  // - `Function(bool?)?` takes a nullable bool (from Checkbox) and notifies HomePage.
  // - `Function(BuildContext)?` takes a BuildContext (from SlidableAction) and notifies HomePage.
  final Function(bool?)? onChanged;
  final Function(BuildContext)? deleteFunction;

  // Builds the visual layout of ONE task card.
  @override
  Widget build(BuildContext context) {
    // Concept (Padding): Adds empty space OUTSIDE the card so cards don't touch
    // the screen edges or stick together vertically.
    return Padding(
      padding: const EdgeInsets.only(
        top: 14, // 14px vertical gap above each card.
        left: 20, // 20px left margin from screen edge.
        right: 20, // 20px right margin from screen edge.
        bottom: 0,
      ),

      // Concept (Slidable): Wraps the card so swiping right-to-left reveals hidden actions.
      child: Slidable(
        // `endActionPane` defines the action panel on the trailing (right) edge.
        endActionPane: ActionPane(
          motion: const StretchMotion(), // Action button smoothly stretches open as you swipe.
          children: [
            // The red delete button revealed behind the card.
            SlidableAction(
              onPressed: deleteFunction, // Triggers HomePage's `deleteTask(index)` callback.
              icon: Icons.delete_outline, // Trash can icon.
              backgroundColor: const Color(0xFFDC2626), // Crimson red for destructive delete action.
              foregroundColor: Colors.white, // Crisp white icon on red background.
              borderRadius: BorderRadius.circular(18), // Matches the card's rounded corners.
            ),
          ],
        ),

        // Concept (Container + BoxDecoration):
        // `Container` is a general-purpose box; `BoxDecoration` styles its background,
        // rounded corners (`borderRadius`), outline (`border`), and drop shadow (`boxShadow`).
        child: Container(
          // Inner spacing between the card's edges and its checkbox/text content.
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            // Concept (Ternary Operator: `condition ? valueIfTrue : valueIfFalse`):
            // Short inline if/else. When `taskCompleted` is true, use a slightly darker,
            // subtler surface (`0xFF141720`) so unfinished tasks visually stand out.
            color: taskCompleted
                ? const Color(0xFF141720)
                : const Color(0xFF1C202B),
            borderRadius: BorderRadius.circular(18), // Smooth rounded card corners.
            // Thin 1px border around the card, also dimmed slightly when completed.
            border: Border.all(
              color: taskCompleted
                  ? const Color(0xFF1F2430)
                  : const Color(0xFF2A3040),
            ),
            // Drop shadow giving the card subtle depth above the dark background.
            boxShadow: const [
              BoxShadow(
                // `0x33` = ~20% opacity black (`000000`) so the shadow stays soft.
                color: Color(0x33000000),
                blurRadius: 12, // How wide/soft the shadow spreads.
                offset: Offset(0, 4), // Moves the shadow 0px right, 4px down.
              ),
            ],
          ),

          // Concept (Row): Arranges its children side-by-side horizontally (left to right).
          child: Row(
            children: [
              // Built-in Material Checkbox widget.
              Checkbox(
                value: taskCompleted, // Displays checked if true, unchecked if false.
                onChanged: onChanged, // Calls HomePage's `checkBoxChanged(index)` when tapped.
                checkColor: const Color(0xFF0F1117), // Dark checkmark inside the amber box.
                activeColor: const Color(0xFFF59E0B), // Warm amber box fill when checked.
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6), // Gently rounded checkbox corners.
                ),
                // Border drawn around the empty box when unchecked.
                side: const BorderSide(
                  color: Color(0xFF64748B),
                  width: 1.5,
                ),
              ),

              // Small 6px horizontal gap between the checkbox and the task text.
              const SizedBox(width: 6),

              // Concept (Expanded):
              // Inside a Row, Text doesn't know where the right edge is — a long task name
              // would overflow off-screen with yellow/black warning stripes.
              // Wrapping Text in `Expanded` constrains it to the remaining horizontal space
              // so long text wraps cleanly onto multiple lines instead.
              Expanded(
                child: Text(
                  taskName, // The task title string passed in from HomePage.
                  style: TextStyle(
                    // Dimmed muted slate when done, bright off-white when active.
                    color: taskCompleted
                        ? const Color(0xFF64748B)
                        : const Color(0xFFF1F5F9),
                    fontSize: 16,
                    fontWeight: FontWeight.w500, // Medium weight for clean legibility.
                    // Draws a strike-through line across completed tasks.
                    decoration: taskCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: const Color(0xFF64748B), // Color of the strike-through line.
                    decorationThickness: 2, // Makes the strike-through line clearly visible.
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
