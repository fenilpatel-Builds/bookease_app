import 'package:flutter/material.dart';

class PinLockDialog extends StatefulWidget {
  final String expectedPin;
  final String title;

  const PinLockDialog({
    super.key,
    this.expectedPin = '1234',
    this.title = 'Enter Admin PIN',
  });

  static Future<bool> verify(
    BuildContext context, {
    String expectedPin = '1234',
    String title = 'Enter Admin PIN',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PinLockDialog(expectedPin: expectedPin, title: title),
    );
    return result ?? false;
  }

  @override
  State<PinLockDialog> createState() => _PinLockDialogState();
}

class _PinLockDialogState extends State<PinLockDialog> {
  final _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _ctrl,
        keyboardType: TextInputType.number,
        obscureText: true,
        maxLength: 4,
        autofocus: true,
        decoration: InputDecoration(
          labelText: '4-Digit PIN (default: 1234)',
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Unlock')),
      ],
    );
  }

  void _submit() {
    if (_ctrl.text.trim() == widget.expectedPin) {
      Navigator.pop(context, true);
    } else {
      setState(() => _error = 'Incorrect PIN');
    }
  }
}
