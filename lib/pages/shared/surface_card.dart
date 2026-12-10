import 'package:flutter/material.dart';
import 'package:nuliga_app/pages/shared/constants.dart';

class SquareSurfaceCard extends StatelessWidget {
  final Widget child;
  final Widget? titleTrailing;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool highlighted;

  const SquareSurfaceCard({
    super.key,
    required this.child,
    this.titleTrailing,
    this.onTap,
    this.title = "",
    this.highlighted = false,
    this.subtitle = "",
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: Constants.bigCardListSpacing),
      child: AspectRatio(
        aspectRatio: 1,
        child: SurfaceCard(
          highlighted: highlighted,
          padding: const EdgeInsets.fromLTRB(
            Constants.bigCardPadding,
            Constants.bigCardPadding,
            Constants.bigCardPadding / 2,
            Constants.bigCardPadding,
          ),
          onTap: onTap,
          title: title,
          titleTrailing: titleTrailing,
          subtitle: subtitle,
          child: child,
        ),
      ),
    );
  }
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.onTap,
    this.titleLeading,
    this.title = "",
    this.titleTrailing,
    this.subtitle = "",
    this.padding = const EdgeInsets.all(4),
    this.highlighted = false,
  });

  final VoidCallback? onTap;
  final String title;
  final Widget? titleTrailing;
  final Widget? titleLeading;
  final Widget child;
  final String subtitle;
  final bool highlighted;

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foregroundColor = theme.cardTheme.color ?? theme.colorScheme.surface;
    final greyedOutColor = highlighted
        ? foregroundColor.withAlpha(200)
        : theme.colorScheme.onPrimaryContainer.withAlpha(150);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(
        Theme.of(context).cardTheme.shape is RoundedRectangleBorder
            ? (Theme.of(context).cardTheme.shape as RoundedRectangleBorder)
                  .borderRadius
                  .resolve(TextDirection.ltr)
                  .topLeft
                  .x
            : 16.0,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: highlighted
              ? theme.colorScheme.onSurface
              : theme.cardTheme.color,
          borderRadius: BorderRadius.circular(
            Theme.of(context).cardTheme.shape is RoundedRectangleBorder
                ? (Theme.of(context).cardTheme.shape as RoundedRectangleBorder)
                      .borderRadius
                      .resolve(TextDirection.ltr)
                      .topLeft
                      .x
                : 16.0,
          ),
        ),
        child: Theme(
          data: highlighted
              ? theme.copyWith(
                  colorScheme: theme.colorScheme.copyWith(
                    surface: theme.colorScheme.onSurface,
                    onSurface: foregroundColor,
                    onSurfaceVariant: foregroundColor,
                    onPrimaryContainer: foregroundColor,
                  ),
                  textTheme: theme.textTheme.apply(
                    bodyColor: foregroundColor,
                    displayColor: foregroundColor,
                  ),
                  iconTheme: theme.iconTheme.copyWith(color: foregroundColor),
                )
              : theme,
          child: DefaultTextStyle.merge(
            style: highlighted
                ? TextStyle(color: foregroundColor)
                : const TextStyle(),
            child: Padding(
              padding: padding,
              child: Row(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ?titleLeading,
                            if (title.isNotEmpty)
                              Expanded(
                                child: Text(
                                  title,
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(color: greyedOutColor),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ?titleTrailing,
                          ],
                        ),
                        SizedBox(height: 4),
                        child,
                        if (subtitle.isNotEmpty) ...[
                          Text(
                            subtitle,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: greyedOutColor),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  // if (onTap != null) Icon(Icons.chevron_right, color: chevronColor),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
