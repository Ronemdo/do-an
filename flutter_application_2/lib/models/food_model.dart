import 'dart:math';
//Các lớp FoodItem:1 món ăn bao gồm
class FoodItem {
  final String id;
  final String name;
  final String image;
  final int price;
  final String category;
  final String description;

  FoodItem({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.category,
    required this.description,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    List<String> categories = ["Cơm", "Món nước", "Lẩu", "Salad", "Khai vị"];
    return FoodItem(
      id: json['id'].toString(),
      name: json['name'] ?? "Món chưa đặt tên",
      image: (json['image'] != null && json['image'].toString().isNotEmpty) 
          ? json['image'] 
          : "https://via.placeholder.com/150",
      price: json['price'] is int ? json['price'] * 1000 : int.parse(json['price'].toString()) * 1000, 
      description: json['description'] ?? "",
      category: categories[Random().nextInt(categories.length)],
    );
  }
}