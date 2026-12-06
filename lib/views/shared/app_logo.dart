import 'package:flutter/material.dart';

/// The Open Door logo: a door icon in a plum badge next to the app name.
class AppLogo extends StatelessWidget {
  /// Creates the logo.
  const AppLogo({super.key});

  /// Builds the badge and name, read by screen readers as one label.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'OpenDoor',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              Icons.door_front_door_outlined,
              size: 19,
              color: scheme.secondary,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'OpenDoor',
            style: TextStyle(
              color: scheme.primary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
