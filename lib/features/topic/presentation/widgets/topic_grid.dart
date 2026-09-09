import 'package:flutter/material.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_card_style.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_quest_card.dart';

class TopicGrid extends StatelessWidget {
  final List<Topic> topics;
  final TopicCardStyle Function(Topic topic)? styleBuilder;

  const TopicGrid({super.key, required this.topics, this.styleBuilder});

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final crossAxisCount = width >= 980 ? 3 : (width >= 640 ? 2 : 1);
        final aspectRatio = switch (crossAxisCount) {
          1 => 1.52,
          2 => 1.12,
          _ => 1.08,
        };

        return SliverGrid(
          delegate: SliverChildBuilderDelegate((context, index) {
            final topic = topics[index];
            return TopicQuestCard(
              topic: topic,
              style: styleBuilder?.call(topic),
            );
          }, childCount: topics.length),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: aspectRatio,
          ),
        );
      },
    );
  }
}
