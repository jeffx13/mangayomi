import 'package:mangayomi/modules/widgets/cover_view_widget.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

const double _cardWidth = 98;

class RelatedCards extends StatelessWidget {
  const RelatedCards(this.cards, {super.key});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    // Room for the ring of a focused cover.
    padding: const EdgeInsets.symmetric(
      horizontal: ShioriSpace.s16,
      vertical: ShioriSpace.s4,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ShioriSpace.s12,
      children: cards,
    ),
  );
}

class RelatedCard extends StatelessWidget {
  const RelatedCard({
    super.key,
    required this.image,
    required this.title,
    required this.subtitle,
    required this.autofocus,
    required this.onTap,
  });

  final String? image;
  final String title;
  final String? subtitle;

  final bool autofocus;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    hint: subtitle,
    child: CoverTile(
      width: context.shiori.scaled(_cardWidth),
      image: (image ?? '').isEmpty ? null : coverProvider(image!),
      title: title,
      subtitle: subtitle,
      autofocus: isTv && autofocus,
      onTap: onTap,
    ),
  );
}
