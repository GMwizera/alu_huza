import 'package:flutter/material.dart';

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 40,
    this.fontSize,
  });
  final String name;
  final double size;
  final double? fontSize;

  static const _palette = [
    Color(0xFF6C4DFF), Color(0xFFFF8A65), Color(0xFF26C6DA),
    Color(0xFF66BB6A), Color(0xFFFFA726), Color(0xFFEC407A),
    Color(0xFF7E57C2), Color(0xFF29B6F6), Color(0xFFAB47BC),
  ];

  String get _initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  Color get _bg {
    var hash = 0;
    for (final code in name.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    return _palette[hash % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: _bg, shape: BoxShape.circle),
      child: Text(
        _initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize ?? size * 0.4,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
