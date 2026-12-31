import 'package:material_ui/material_ui.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });

  final int id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
}

const demoProducts = [
  Product(
    id: 1,
    name: 'Дебетовая карта',
    description: 'Бесплатное обслуживание и кешбэк',
    icon: Icons.credit_card,
    color: Color(0xFF2E7D32),
  ),
  Product(
    id: 2,
    name: 'Депозит',
    description: 'Пополнение и снятие в любой день',
    icon: Icons.savings,
    color: Color(0xFF1565C0),
  ),
  Product(
    id: 3,
    name: 'Рассрочка',
    description: 'Платёж делится на равные части',
    icon: Icons.shopping_bag,
    color: Color(0xFFAD1457),
  ),
];
