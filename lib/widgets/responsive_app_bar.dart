import 'package:flutter/material.dart';

class ResponsiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? onHomeTap;
  final VoidCallback? onCategoriesTap;
  final VoidCallback? onCartTap;
  final VoidCallback? onMenuTap;
  final int cartItemCount;

  const ResponsiveAppBar({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.onHomeTap,
    this.onCategoriesTap,
    this.onCartTap,
    this.onMenuTap,
    this.cartItemCount = 0,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.maxWidth < 600;
        final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth <= 800;
        final bool isDesktop = constraints.maxWidth > 800;

        return AppBar(
          leading: showBackButton
              ? IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          )
              : null,
          title: Text(
            title,
            style: TextStyle(
              fontSize: isMobile ? 20.0 : 28.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: _buildAppBarActions(isMobile, isTablet, isDesktop, context),
        );
      },
    );
  }

  List<Widget> _buildAppBarActions(bool isMobile, bool isTablet, bool isDesktop, BuildContext context) {
    if (isMobile) {
      return [
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: onCartTap ?? () => _showCartDialog(context),
            ),
            if (cartItemCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    cartItemCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.menu),
          onPressed: onMenuTap ?? () => _showMobileMenu(context),
        ),
      ];
    } else {
      return [
        TextButton(
          onPressed: onHomeTap ?? () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Welcome to Book Store!')),
            );
          },
          child: const Text('Home'),
        ),
        TextButton(
          onPressed: onCategoriesTap ?? () => _showCategoriesDialog(context),
          child: const Text('Categories'),
        ),
        Stack(
          children: [
            TextButton(
              onPressed: onCartTap ?? () => _showCartDialog(context),
              child: const Text('Cart'),
            ),
            if (cartItemCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    cartItemCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 16),
      ];
    }
  }

  void _showMobileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
                if (onHomeTap != null) {
                  onHomeTap!();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Welcome to Book Store!')),
                  );
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.category),
              title: const Text('Categories'),
              onTap: () {
                Navigator.pop(context);
                if (onCategoriesTap != null) {
                  onCategoriesTap!();
                } else {
                  _showCategoriesDialog(context);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text('Cart'),
              trailing: cartItemCount > 0 ? Text('$cartItemCount') : null,
              onTap: () {
                Navigator.pop(context);
                if (onCartTap != null) {
                  onCartTap!();
                } else {
                  _showCartDialog(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCategoriesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Book Categories'),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCategoryItem(context, 'All Books', Icons.library_books),
              _buildCategoryItem(context, 'Programming', Icons.code),
              _buildCategoryItem(context, 'Fiction', Icons.menu_book),
              _buildCategoryItem(context, 'Science', Icons.science),
              _buildCategoryItem(context, 'Business', Icons.business_center),
              _buildCategoryItem(context, 'History', Icons.history),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(BuildContext context, String name, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(name),
      onTap: () {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Selected category: $name')),
        );
      },
    );
  }

  void _showCartDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Shopping Cart'),
        content: const SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('Your cart is empty', style: TextStyle(fontSize: 16)),
              SizedBox(height: 8),
              Text('Add some books to get started!', textAlign: TextAlign.center),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Continue Shopping'),
          ),
        ],
      ),
    );
  }
}