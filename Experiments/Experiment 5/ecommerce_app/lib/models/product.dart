import 'package:flutter/material.dart';

// Model class representing a Product
class Product {
  final String id;
  final String name;
  final double price;
  final String category;
  final String description;
  final IconData icon;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.description,
    required this.icon,
  });
}

