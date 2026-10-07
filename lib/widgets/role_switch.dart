import 'package:flutter/material.dart';

class RoleSwitch extends StatefulWidget {
  final int initialIndex;
  final ValueChanged<int>? onChanged;
  final double rightPadding; // 🔹 отступ, чтобы доска не доходила до конца

  const RoleSwitch({
    super.key,
    this.initialIndex = 0,
    this.onChanged,
    this.rightPadding = 10.0, // по умолчанию 10 пикселей
  });

  @override
  State<RoleSwitch> createState() => _RoleSwitchState();
}

class _RoleSwitchState extends State<RoleSwitch>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Animation<double>? _animation;
  VoidCallback? _animListener;
  void Function(AnimationStatus)? _statusListener;

  double _left = 0.0; // текущая позиция левого края синей доски
  int _currentIndex = 0;
  bool _initialized = false;

  double _maxLeft = 0.0;
  double _buttonWidth = 0.0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 260));
  }

  @override
  void dispose() {
    if (_animListener != null) _controller.removeListener(_animListener!);
    if (_statusListener != null) {
      _controller.removeStatusListener(_statusListener!);
    }
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(double targetLeft, int targetIndex) {
    if (_animListener != null) _controller.removeListener(_animListener!);
    if (_statusListener != null) _controller.removeStatusListener(_statusListener!);

    _animation = Tween<double>(begin: _left, end: targetLeft).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _animListener = () {
      setState(() {
        _left = _animation!.value;
      });
    };

    _statusListener = (status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _currentIndex = targetIndex;
          _left = targetLeft;
        });
        widget.onChanged?.call(_currentIndex);
        if (_animListener != null) {
          _controller.removeListener(_animListener!);
          _animListener = null;
        }
        if (_statusListener != null) {
          _controller.removeStatusListener(_statusListener!);
          _statusListener = null;
        }
      }
    };

    _controller.addListener(_animListener!);
    _controller.addStatusListener(_statusListener!);
    _controller.reset();
    _controller.forward();
  }

  void _snap() {
    final middle = _maxLeft / 2;
    if (_left >= middle) {
      _animateTo(_maxLeft, 1);
    } else {
      _animateTo(0.0, 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        _buttonWidth = totalWidth / 2;
        // 🔹 учитываем отступ справа
        _maxLeft = _buttonWidth - widget.rightPadding;

        if (!_initialized) {
          _left = widget.initialIndex == 0 ? 0.0 : _maxLeft;
          _currentIndex = widget.initialIndex;
          _initialized = true;
        }

        return GestureDetector(
          onHorizontalDragUpdate: (details) {
            setState(() {
              _left = (_left + details.delta.dx).clamp(0.0, _maxLeft);
            });
          },
          onHorizontalDragEnd: (_) => _snap(),
          child: Container(
            width: totalWidth,
            height: 42,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.blue.shade200, width: 1),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: _left,
                  top: 0,
                  child: Container(
                    width: _buttonWidth,
                    height: 35,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(36),
                    ),
                  ),
                ),
                Row(
                  children: [
                    _buildButton("Профиль", 0),
                    _buildButton("Организатор", 1),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildButton(String text, int index) {
    final showWhite = (_left + _buttonWidth / 2) > (index * _buttonWidth);
    final textColor = showWhite ? Colors.white : Colors.black87;

    return Expanded(
      child: InkWell(
        onTap: () {
          final targetLeft = index == 0 ? 0.0 : _maxLeft;
          _animateTo(targetLeft, index);
        },
        child: SizedBox(
          height: 42,
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
