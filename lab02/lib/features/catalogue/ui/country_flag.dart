import 'package:flutter/material.dart';

class CountryFlag extends StatelessWidget {
  const CountryFlag({super.key, required this.url, this.width = 48});

  final String? url;
  final double width;

  @override
  Widget build(BuildContext context) {
    final link = url;
    const fallback = Icon(Icons.flag_outlined);
    if (link == null) {
      return SizedBox(width: width, child: fallback);
    }
    return SizedBox(
      width: width,
      child: Image.network(
        link,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }
}
