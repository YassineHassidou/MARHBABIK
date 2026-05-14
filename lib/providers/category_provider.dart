import 'package:flutter/material.dart';
import 'package:marhababik360/models/category_model.dart';

class CategoryProvider with ChangeNotifier {
  final List<CategoryModel> _categories = [
    CategoryModel(id: '1', name: 'Barber', icon: Icons.content_cut),
    CategoryModel(id: '2', name: 'Women Barber', icon: Icons.face),
    CategoryModel(id: '3', name: 'Cosmetics', icon: Icons.brush),
    CategoryModel(id: '4', name: 'Mini Fast Food', icon: Icons.fastfood),
    CategoryModel(id: '5', name: 'Mini eCommerce Store', icon: Icons.store),
    CategoryModel(id: '6', name: 'Buyer/Seller', icon: Icons.shopping_bag),
  ];


  List<CategoryModel> get categories => _categories;

  CategoryModel? getCategoryByName(String name) {
    try {
      return _categories.firstWhere((c) => c.name == name);
    } catch (e) {
      return null;
    }
  }
}
