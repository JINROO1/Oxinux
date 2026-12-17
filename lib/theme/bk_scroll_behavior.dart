import 'package:flutter/material.dart';

/// A single themed scrollbar per scrollable on every supported platform.
class BkScrollBehavior extends MaterialScrollBehavior {
  const BkScrollBehavior();

  @override
  Widget buildScrollbar(
      BuildContext context, Widget child, ScrollableDetails details) {
    return Scrollbar(
      controller: details.controller,
      thickness: 4,
      radius: const Radius.circular(8),
      child: child,
    );
  }
}
