import 'package:flutter/material.dart';

enum ItemModel {
  notes(5, Icons.description_rounded),
  book(10, Icons.menu_book_rounded),
  coffee(15, Icons.local_cafe_rounded),
  phone(20, Icons.smartphone_rounded),
  laptop(30, Icons.laptop_mac_rounded),
  studentCard(50, Icons.badge_rounded);

  const ItemModel(this.value, this.icon);
  final int value;
  final IconData icon;
}
