import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../provider/category_provider.dart';

class CategoryItem extends StatelessWidget {
  final String category;
  final IconData icon;

  const CategoryItem({super.key, required this.category, required this.icon});

  @override
  Widget build(BuildContext context) {
    final selectedCategory = context.watch<CategoryProvider>().selectedCategory;

    return GestureDetector(
      onTap: () {
        context.read<CategoryProvider>().selectCategory(category);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          decoration: BoxDecoration(
            color: selectedCategory == category
                ? Colors.blue
                : Colors.grey[200],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: selectedCategory == category
                    ? Colors.white
                    : Colors.black,
              ),
              const SizedBox(width: 8),
              Text(
                category,
                style: TextStyle(
                  color: selectedCategory == category
                      ? Colors.white
                      : Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
