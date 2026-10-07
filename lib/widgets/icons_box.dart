import 'package:flutter/material.dart';

Widget buildIconsBox(
    List<IconData> icons, {
      Color borderColor = Colors.brown,
      double width = 340,
    }) {
  final total = icons.length;
  final showAll = total <= 14;
  final maxIcons = showAll ? total : 10;

  final showIcons = icons.take(maxIcons).toList();
  final hasMore = !showAll;

  return Container(
    width: width,
    padding: const EdgeInsets.all(8),
    margin: const EdgeInsets.only(bottom: 6),
    decoration: BoxDecoration(
      border: Border.all(color: borderColor),
      borderRadius: BorderRadius.circular(80),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.check_circle, size: 16, color: borderColor),
        const SizedBox(width: 6),
        if (icons.isEmpty)
          Expanded(
            child: Text(
              "Includes: Не указано автором",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: borderColor,
              ),
            ),
          )
        else
          Expanded(
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  ":",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                ...showIcons.map(
                      (icon) => Icon(icon, size: 16, color: borderColor),
                ),
                if (hasMore)
                  Text(
                    "+${total - maxIcons} ещё",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: borderColor,
                    ),
                  ),
              ],
            ),
          ),
      ],
    ),
  );
}
