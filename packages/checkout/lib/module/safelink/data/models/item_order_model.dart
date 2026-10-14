class ItemModel {
  ItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.quantity,
    required this.discount,
    required this.value,
  });

  final int id;
  final String name;
  final String description;
  final num quantity;
  final num discount;
  final num value;
}
