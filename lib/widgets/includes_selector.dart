import 'package:flutter/material.dart';
import 'package:first_project/widgets/openAddTourBottomSheet.dart';

class IncludesSelector extends StatefulWidget {
  final List<String> includes;
  final Function(List<String>) onChanged;

  const IncludesSelector({
    super.key,
    required this.includes,
    required this.onChanged,
  });

  @override
  State<IncludesSelector> createState() => _IncludesSelectorState();
}

class _IncludesSelectorState extends State<IncludesSelector> {
  @override
  Widget build(BuildContext context) {
    final keys = includesOptions.keys.toList();

    return SizedBox(
      height: 160, // высота на 2 ряда
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: (keys.length / 2).ceil() * 120, // ширина зависит от кол-ва чипов
          child: GridView.count(
            crossAxisCount: 2, // 2 ряда
            childAspectRatio: 3, // соотношение ширины и высоты
            physics: const NeverScrollableScrollPhysics(), // убираем вложенный скролл
            children: keys.map((key) {
              return Padding(
                padding: const EdgeInsets.all(4),
                child: FilterChip(
                  avatar: Icon(includesOptions[key], size: 18),
                  label: Text(key),
                  selected: widget.includes.contains(key),
                  onSelected: (sel) {
                    setState(() {
                      sel ? widget.includes.add(key) : widget.includes.remove(key);
                      widget.onChanged(widget.includes);
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
