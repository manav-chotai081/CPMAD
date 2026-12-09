import 'package:flutter/material.dart';

class ProductItem {
  final String id;
  final String title;
  final double price;
  final String description;
  final IconData icon;

  const ProductItem({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.icon,
  });
}

