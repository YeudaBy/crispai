import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';

/// The signed-in person's shopping list, the same one as the website's /shopping. Widgets use
/// [ShoppingItem], never the generated API models.

class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.text,
    required this.checked,
    required this.createdAt,
    this.recipeId,
    this.recipeTitle,
  });

  final String id;
  final String text;
  final bool checked;
  final DateTime createdAt;

  /// The recipe it was added from, if any, and that recipe's title when it was added.
  final String? recipeId;
  final String? recipeTitle;

  ShoppingItem copyWith({bool? checked}) => ShoppingItem(
    id: id,
    text: text,
    checked: checked ?? this.checked,
    createdAt: createdAt,
    recipeId: recipeId,
    recipeTitle: recipeTitle,
  );
}

final shoppingRepositoryProvider = Provider<ShoppingRepository>(
  (ref) => ApiShoppingRepository(ref.watch(apiProvider)),
);

abstract class ShoppingRepository {
  Future<List<ShoppingItem>> list();

  /// Adds lines, optionally from a recipe. Returns only the rows that were new: the server
  /// skips a line that is already on the list.
  Future<List<ShoppingItem>> add(List<String> texts, {String? recipeId});

  Future<void> setChecked(String id, bool checked);
  Future<void> remove(String id);

  /// Removes the ticked items, or everything.
  Future<void> clear({required bool checkedOnly});
}

/// The website caps a line at 300 characters; so does the API.
const shoppingTextMax = 300;

class ApiShoppingRepository implements ShoppingRepository {
  ApiShoppingRepository(this._api);
  final api.CrispaiApi _api;

  api.ShoppingApi get _shopping => _api.getShoppingApi();

  @override
  Future<List<ShoppingItem>> list() async =>
      (await _shopping.shoppingList()).data!.map(shoppingItemFrom).toList();

  @override
  Future<List<ShoppingItem>> add(List<String> texts, {String? recipeId}) async {
    final response = await _shopping.shoppingAdd(
      shoppingItemsIn: api.ShoppingItemsIn(
        (b) => b.items.addAll([
          for (final text in texts)
            api.ShoppingItemIn(
              (i) => i
                ..text = text.length > shoppingTextMax ? text.substring(0, shoppingTextMax) : text
                ..recipeId = recipeId,
            ),
        ]),
      ),
    );
    return response.data!.map(shoppingItemFrom).toList();
  }

  @override
  Future<void> setChecked(String id, bool checked) => _shopping.shoppingUpdate(
    itemId: id,
    shoppingItemUpdate: api.ShoppingItemUpdate((b) => b.checked = checked),
  );

  @override
  Future<void> remove(String id) => _shopping.shoppingDelete(itemId: id);

  @override
  Future<void> clear({required bool checkedOnly}) =>
      _shopping.shoppingClear(checkedOnly: checkedOnly);
}

ShoppingItem shoppingItemFrom(api.ShoppingItemOut i) => ShoppingItem(
  id: i.id,
  text: i.text,
  checked: i.checked,
  createdAt: i.createdAt,
  recipeId: i.recipeId,
  recipeTitle: i.recipeTitle,
);
