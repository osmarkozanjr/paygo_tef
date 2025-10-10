import 'package:flutter/material.dart';

class ChoiceAlertWarning extends StatefulWidget {
  final Color titleBgColor;
  final IconData icon;
  final Color iconColor;
  final String textTitle;
  final String textBold;
  final String subtext;
  final String submitText;
  final String deniedText;
  final Function() submitCallback;
  final Function() deniedCallback;
  const ChoiceAlertWarning({
    super.key,
    this.titleBgColor = Colors.red,
    this.icon = Icons.warning,
    this.iconColor = Colors.yellow,
    required this.textTitle,
    required this.textBold,
    this.subtext = '',
    required this.submitText,
    required this.deniedText,
    required this.submitCallback,
    required this.deniedCallback,
  });

  @override
  State<ChoiceAlertWarning> createState() => _ChoiceAlertWarningState();
}

class _ChoiceAlertWarningState extends State<ChoiceAlertWarning> {
  @override
  Widget build(BuildContext context) {
    const borderRadius = Radius.circular(8);

    return AlertDialog(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(borderRadius),
      ),
      titlePadding: EdgeInsets.zero,
      title: Container(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 10),
        decoration: BoxDecoration(
          color: widget.titleBgColor,
          borderRadius: const BorderRadius.only(
            topLeft: borderRadius,
            topRight: borderRadius,
          ),
        ),
        child: Row(
          children: [
            Icon(
              widget.icon,
              size: 30,
              color: widget.iconColor,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Text(
                widget.textTitle,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              widget.textBold,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            widget.subtext,
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 5, 0, 8),
          child: TextButton(
            onPressed: () {
              widget.deniedCallback();
              Navigator.pop(context);
            },
            child: Text(
              widget.deniedText,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 5, 22, 8),
          child: TextButton(
            onPressed: () {
              widget.submitCallback();
              Navigator.pop(context);
            },
            child: Text(
              widget.submitText,
              style: const TextStyle(
                color: Colors.redAccent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
