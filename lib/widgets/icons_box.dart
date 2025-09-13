import 'package:flutter/material.dart';

Widget buildIconsBox(
    List<IconData> icons, {
      Color borderColor = Colors.grey,
      double width = 340,
    }) {
  return Container(
    width: width,
    padding: const EdgeInsets.all(8),
    margin: const EdgeInsets.only(bottom: 6),
    decoration: BoxDecoration(
      border: Border.all(color: borderColor),
      borderRadius: BorderRadius.circular(80),
    ),
    child: Wrap(
      spacing: 8,
      runSpacing: 10,
      alignment: WrapAlignment.start,
      children: icons
          .map((icon) => Icon(icon, size: 16, color: borderColor))
          .toList(),
    ),
  );
}
