import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_master/core/theme/app_radius.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';
import 'package:quiz_master/core/router/app_router.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_card_style.dart';
import 'package:quiz_master/features/topic/presentation/widgets/topic_visuals.dart';

class TopicQuestCard extends StatefulWidget {
  final Topic topic;
  final TopicCardStyle? style;
  final VoidCallback? onTap;

  const TopicQuestCard({
    super.key,
    required this.topic,
    this.style,
    this.onTap,
  });

  @override
  State<TopicQuestCard> createState() => _TopicQuestCardState();
}

class _TopicQuestCardState extends State<TopicQuestCard> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final topic = widget.topic;
    final customStyle = widget.style;
    final palette = paletteForCategory(topic.category);
    final mainIcon = customStyle?.icon ?? iconForTopic(topic.icon);
    final watermarkIcon = customStyle?.watermarkIcon ?? mainIcon;

    final gradient =
        customStyle?.backgroundGradient ??
        LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.primary.withValues(alpha: 0.96),
            palette.secondary.withValues(alpha: 0.78),
            context.colors.surface,
          ],
        );

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap ?? () => context.push(AppRoutes.topic(topic.id)),
        child: AnimatedScale(
          scale: _pressed ? 0.98 : (_hovered ? 1.012 : 1),
          duration: const Duration(milliseconds: 130),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: customStyle?.backgroundColor,
              gradient: customStyle?.backgroundColor == null ? gradient : null,
              borderRadius: BorderRadius.circular(
                customStyle?.borderRadius ?? 21,
              ),
              border: Border.all(
                color:
                    customStyle?.borderColor ??
                    context.appColors.onDecorative.withValues(
                      alpha: _hovered ? 0.32 : 0.15,
                    ),
              ),
              boxShadow: [
                BoxShadow(
                  color: (customStyle?.glowColor ?? palette.glow).withValues(
                    alpha: _hovered ? 0.30 : 0.17,
                  ),
                  blurRadius: _hovered ? 24 : 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -14,
                  top: -14,
                  child: Icon(
                    watermarkIcon,
                    size: 104,
                    color: context.appColors.onDecorative.withValues(
                      alpha: 0.075,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _TopicEmblem(icon: mainIcon),
                        const Spacer(),
                        _DifficultyBadge(label: topic.difficulty),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      topic.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          customStyle?.titleStyle ??
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: context.appColors.onDecorative,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      topic.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          customStyle?.descriptionStyle ??
                          context.textTheme.bodySmall?.copyWith(
                            color: context.appColors.onDecorativeMuted,
                            height: 1.2,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const Spacer(),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _TopicMiniStat(
                          icon: Icons.account_tree_rounded,
                          label: '${topic.chapters.length} chapters',
                        ),
                        _TopicMiniStat(
                          icon: Icons.timer_rounded,
                          label: '${topic.estimatedHours}h',
                        ),
                        _TopicMiniStat(
                          icon: Icons.check_circle_rounded,
                          label: '${topic.completedCount} done',
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _TopicProgressBar(
                            value: topic.progress,
                            color: customStyle?.progressColor ?? palette.accent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${topic.progressPercentage}%',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: context.appColors.onDecorative,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopicEmblem extends StatelessWidget {
  final IconData icon;

  const _TopicEmblem({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.appColors.decorativeSurface,
        border: Border.all(
          color: context.appColors.onDecorative.withValues(alpha: 0.22),
        ),
      ),
      child: Icon(icon, color: context.appColors.onDecorative, size: 23),
    );
  }
}

class _DifficultyBadge extends StatelessWidget {
  final String label;

  const _DifficultyBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.appColors.warning.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label.toUpperCase(),
        style: context.textTheme.labelSmall?.copyWith(
          color: context.colors.onTertiary,
          fontSize: 9.5,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _TopicMiniStat extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TopicMiniStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: context.appColors.shadow.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: context.appColors.onDecorative.withValues(alpha: 0.09),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: context.appColors.onDecorativeMuted, size: 13),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: context.appColors.onDecorative,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicProgressBar extends StatelessWidget {
  final double value;
  final Color color;

  const _TopicProgressBar({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1).toDouble()),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Stack(
            children: [
              Container(
                height: 8,
                color: context.appColors.shadow.withValues(alpha: 0.25),
              ),
              FractionallySizedBox(
                widthFactor: animatedValue,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[color, context.appColors.warning],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
