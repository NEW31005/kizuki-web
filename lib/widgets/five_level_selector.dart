import 'package:flutter/material.dart';

class FiveLevelSelector extends StatelessWidget {
  final int? selectedIndex;
  final void Function(int) onSelected;

  const FiveLevelSelector({
    Key? key,
    required this.selectedIndex,
    required this.onSelected,
  }) : super(key: key);

  static const List<String> labels = [
    'まったく当てはまらない',
    'あまり当てはまらない',
    'やや当てはまる',
    '非常によく当てはまる',
  ];

  static const List<Color> colors = [
    Colors.grey,
    Colors.blueGrey,
    Colors.amber,
    Colors.redAccent,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(labels.length, (index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: selectedIndex == index
                  ? colors[index].withValues(alpha: 0.9)
                  : colors[index].withValues(alpha: 0.5),
              minimumSize: const Size(double.infinity, 50),
            ),
            onPressed: () => onSelected(index),
            child: Text(
              labels[index],
              style: const TextStyle(fontSize: 16),
            ),
          ),
        );
      }),
    );
  }
}
