import 'package:material_ui/material_ui.dart';

/// The Flutter counterpart of DartNative's `showAlert`: the index of the
/// tapped action, or -1 when dismissed. The last action is the confirming one.
Future<int> showAlert({
  required BuildContext context,
  required String title,
  String? message,
  required List<String> actions,
}) async {
  final picked = await showDialog<int>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        for (var i = 0; i < actions.length; i++)
          TextButton(onPressed: () => Navigator.pop(context, i), child: Text(actions[i])),
      ],
    ),
  );
  return picked ?? -1;
}
