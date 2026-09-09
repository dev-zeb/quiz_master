import 'package:flutter/material.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';

class TopicPalette {
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color glow;

  const TopicPalette({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.glow,
  });
}

TopicPalette paletteForCategory(String category) {
  final hue = stableHue(category);

  return TopicPalette(
    primary: HSLColor.fromAHSL(1, hue, 0.62, 0.38).toColor(),
    secondary: HSLColor.fromAHSL(1, (hue + 44) % 360, 0.58, 0.32).toColor(),
    accent: HSLColor.fromAHSL(1, (hue + 112) % 360, 0.84, 0.68).toColor(),
    glow: HSLColor.fromAHSL(1, hue, 0.88, 0.66).toColor(),
  );
}

IconData iconForCategory(String category, List<Topic> topics) {
  for (final topic in topics) {
    if (topic.category == category && topic.icon.trim().isNotEmpty) {
      return iconForTopic(topic.icon);
    }
  }

  return Icons.auto_awesome_rounded;
}

IconData iconForTopic(String icon) {
  return switch (icon) {
    'route' => Icons.route_rounded,
    'code' => Icons.code_rounded,
    'device' => Icons.devices_rounded,
    'web' => Icons.web_rounded,
    'server' => Icons.dns_rounded,
    'storage' => Icons.storage_rounded,
    'cloud' => Icons.cloud_sync_rounded,
    'network' => Icons.hub_rounded,
    'graph' => Icons.schema_rounded,
    'brain' => Icons.psychology_rounded,
    'shield' => Icons.shield_rounded,
    'terminal' => Icons.terminal_rounded,
    'design' => Icons.design_services_rounded,
    _ => Icons.auto_awesome_rounded,
  };
}

double stableHue(String value) {
  var hash = 0;

  for (final codeUnit in value.codeUnits) {
    hash = (hash * 31 + codeUnit) & 0x7fffffff;
  }

  return (hash % 360).toDouble();
}
