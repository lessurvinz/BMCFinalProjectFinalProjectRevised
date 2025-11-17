import 'package:flutter/material.dart';

class ProductCard extends StatelessWidget {
  final String productName;
  final dynamic price; // ✅ CHANGED: Accept any type (int or double)
  final String imageUrl;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.productName,
    required this.price,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ ADDED: Convert price to double safely
    final double displayPrice = () {
      if (price == null) return 0.0;
      if (price is int) return price.toDouble();
      if (price is double) return price;
      return double.tryParse(price.toString()) ?? 0.0;
    }();

    return InkWell(
      onTap: onTap, // ✅ Make the whole card clickable
      borderRadius: BorderRadius.circular(12), // Optional ripple boundary
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Product image
            Expanded(
              flex: 3,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.broken_image, size: 40, color: Colors.grey),
                  );
                },
              ),
            ),

            // Product info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0), // ✅ Reduced from 10.0 to 8.0
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // ✅ Changed from start
                  children: [
                    Flexible( // ✅ Wrapped with Flexible
                      child: Text(
                        productName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14, // ✅ Reduced from 16 to 14
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 4), // ✅ Changed from Spacer to fixed height
                    Text(
                      '₱${displayPrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 14, // ✅ Reduced from 15 to 14
                        color: Colors.grey[800],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}