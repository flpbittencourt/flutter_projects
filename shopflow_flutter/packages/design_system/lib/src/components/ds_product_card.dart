import 'package:material_ui/material_ui.dart';

import '../theme/ds_theme.dart';
import '../tokens/ds_spacing.dart';
import 'ds_network_image.dart';

/// Card de produto para vitrines.
///
/// Recebe apenas dados de exibição já formatados (ex.: `priceLabel`), para
/// que o Design System não dependa de nenhuma entidade de domínio.
class DsProductCard extends StatelessWidget {
  const DsProductCard({
    required this.title,
    required this.priceLabel,
    this.imageUrl,
    this.subtitle,
    this.badge,
    this.onTap,
    super.key,
  });

  final String title;
  final String priceLabel;
  final String? imageUrl;
  final String? subtitle;

  /// Selo opcional sobre a imagem (ex.: "Esgotado").
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = this.subtitle;
    final badge = this.badge;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DsNetworkImage(url: imageUrl, semanticLabel: title),
                  if (badge != null)
                    Positioned(
                      top: DsSpacing.xs,
                      left: DsSpacing.xs,
                      child: Chip(
                        label: Text(badge),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(DsSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: DsSpacing.xxs),
                  Text(
                    priceLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: context.dsColors.price,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
