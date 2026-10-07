import 'package:flutter/material.dart';

Widget buildInfoBox(
    IconData icon,
    String text, {
      Color borderColor = Colors.grey,
      double width = 340,
    }) {
  return Container(
    width: width,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    margin: const EdgeInsets.only(bottom: 6),
    decoration: BoxDecoration(
      border: Border.all(color: borderColor),
      borderRadius: BorderRadius.circular(80),
    ),
    child: Row(
      children: [
        Icon(icon, size: 18, color: borderColor),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
      ],
    ),
  );
}
