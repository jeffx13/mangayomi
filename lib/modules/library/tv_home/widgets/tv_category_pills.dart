import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/categories/widgets/custom_textfield.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// Selecting keeps the focus on the pill.
class TvCategoryPills extends StatefulWidget {
  const TvCategoryPills({
    super.key,
    required this.selected,
    required this.categories,
    required this.hidden,
    required this.onSelect,
  });
  final int? selected;
  final List<Category> categories;
  final List<Category> hidden;
  final ValueChanged<int?> onSelect;

  @override
  State<TvCategoryPills> createState() => _CategoryPillsState();
}

class _CategoryPillsState extends State<TvCategoryPills> {
  /// Where focus goes when the pill that had it leaves the tree.
  final _allNode = FocusNode(debugLabel: 'tvPillAll');

  @override
  void dispose() {
    _allNode.dispose();
    super.dispose();
  }

  void _focusAll() {
    Future<void>.microtask(() {
      if (mounted) _allNode.requestFocus();
    });
  }

  /// Not asked first: the message that names the way back also undoes.
  void _hide(Category category) {
    categoryRepository.setHidden(category, true);
    if (widget.selected == category.id) widget.onSelect(null);
    _focusAll();
    botToast(context.l10n.tv_category_hidden(category.name ?? ''));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            // Centers the pills when they fit, and scrolls when they don't.
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: FocusTraversalGroup(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TvPill(
                    label: context.l10n.all,
                    focusNode: _allNode,
                    selected: widget.selected == null,
                    autofocus: true,
                    onTap: () => widget.onSelect(null),
                    onLongPress: () =>
                        _showHiddenCategoriesDialog(context, widget.hidden),
                    onMenu: () =>
                        _showHiddenCategoriesDialog(context, widget.hidden),
                  ),
                  for (final c in widget.categories)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      child: TvPill(
                        label: c.name ?? '',
                        selected: widget.selected == c.id,
                        onTap: () => widget.onSelect(c.id),
                        onLongPress: () => _hide(c),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8),
                    child: TvPill(
                      label: context.l10n.category,
                      icon: Symbols.add_rounded,
                      onTap: () =>
                          _showAddCategoryDialog(context, widget.categories),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Nothing on screen leads here: a button would tell of what is hidden.
Future<void> _showHiddenCategoriesDialog(
  BuildContext context,
  List<Category> hidden,
) async {
  if (hidden.isEmpty) {
    botToast(context.l10n.tv_no_hidden_categories);
    return;
  }
  // Picking one shows it again.
  final category = await showShioriChoice<Category>(
    context,
    title: context.l10n.hidden_categories,
    options: [
      for (final c in hidden)
        ShioriChoice(c, c.name ?? '', icon: Symbols.visibility_rounded),
    ],
  );
  if (category != null) categoryRepository.setHidden(category, false);
}

Future<void> _showAddCategoryDialog(
  BuildContext context,
  List<Category> existing,
) async {
  final name = await promptCategoryName(
    context,
    title: context.l10n.new_category,
    confirmLabel: context.l10n.add,
    existing: existing,
  );
  if (name == null) return;
  categoryRepository.create(
    Category(
      forItemType: ItemType.anime,
      name: name,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    ),
  );
}
