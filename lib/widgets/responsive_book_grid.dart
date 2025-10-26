import 'package:flutter/material.dart';
import '../models/book.dart';

class ResponsiveBookGrid extends StatelessWidget {
  final List<Book> books;
  final Function(Book) onBookTap;
  final Function(Book) onAddToCart;

  const ResponsiveBookGrid({
    super.key,
    required this.books,
    required this.onBookTap,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.maxWidth < 600;
        final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth <= 800;
        final bool isDesktop = constraints.maxWidth > 800;
        final bool isWide = constraints.maxWidth > 1000;

        // Calculate grid configuration
        final int crossAxisCount = isWide ? 4 : (isDesktop ? 3 : (isTablet ? 3 : 2));
        final double childAspectRatio = isWide ? 0.75 : (isDesktop ? 0.8 : (isTablet ? 0.85 : 0.9));
        final double padding = isMobile ? 16.0 : 24.0;

        return GridView.builder(
          padding: EdgeInsets.all(padding),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: isMobile ? 12.0 : 20.0,
            mainAxisSpacing: isMobile ? 12.0 : 20.0,
          ),
          itemCount: books.length,
          itemBuilder: (context, index) {
            return _buildBookCard(books[index], isMobile, onBookTap, onAddToCart);
          },
        );
      },
    );
  }

  Widget _buildBookCard(Book book, bool isMobile, Function(Book) onBookTap, Function(Book) onAddToCart) {
    return Card(
      elevation: 3,
      child: InkWell(
        onTap: () => onBookTap(book),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, // Important: don't take more space than needed
            children: [
              // Book cover placeholder - Fixed height
              Container(
                width: double.infinity,
                height: isMobile ? 50 : 70, // Further reduced height
                decoration: BoxDecoration(
                  color: _getBookColor(book.id),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    book.coverImage,
                    style: TextStyle(
                      fontSize: isMobile ? 20 : 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              // Book title with very constrained height
              SizedBox(
                height: isMobile ? 25 : 30,
                child: Text(
                  book.title,
                  style: TextStyle(
                    fontSize: isMobile ? 11 : 13,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 4),
              // Author name
              Text(
                book.author,
                style: TextStyle(
                  fontSize: isMobile ? 10 : 11,
                  color: Colors.grey[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              // Use flexible space or fixed spacer
              const SizedBox(height: 8), // Fixed space instead of Spacer
              // Price and Add to Cart button at the bottom
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${book.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
                  ),
                  Container(
                    width: isMobile ? 24 : 28,
                    height: isMobile ? 24 : 28,
                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.add_shopping_cart,
                        size: isMobile ? 14 : 16,
                        color: Colors.white,
                      ),
                      onPressed: () => onAddToCart(book),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getBookColor(String id) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];
    final index = id.hashCode % colors.length;
    return colors[index];
  }
}