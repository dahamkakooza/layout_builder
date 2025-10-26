import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/cart.dart';
import '../widgets/responsive_app_bar.dart';
import '../widgets/responsive_book_grid.dart';
import 'book_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Cart _cart = Cart();
  int _cartItemCount = 0;
  List<Book> _filteredBooks = [];
  String _selectedCategory = 'All Books';

  @override
  void initState() {
    super.initState();
    _filteredBooks = _getSampleBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ResponsiveAppBar(
        title: 'Book Store',
        onHomeTap: _showHomeMessage,
        onCategoriesTap: _showCategoriesBottomSheet,
        onCartTap: _showCartBottomSheet,
        onMenuTap: _showMobileMenu,
        cartItemCount: _cartItemCount,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final bool isMobile = constraints.maxWidth < 600;
          final bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth <= 800;
          final bool isDesktop = constraints.maxWidth > 800;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with category filter
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isMobile ? 16.0 : 24.0,//Left
                  isMobile ? 16.0 : 24.0,//top
                  isMobile ? 16.0 : 24.0,//right
                  8.0,//bottom
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Featured Books',
                      style: TextStyle(
                        fontSize: isMobile ? 24.0 : 32.0,//adaptive font size
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    if (!isMobile)
                      OutlinedButton.icon(
                        onPressed: _showCategoriesBottomSheet,
                        icon: const Icon(Icons.filter_list),
                        label: Text(_selectedCategory),
                      ),
                  ],
                ),
              ),
              // Mobile category chip
              if (isMobile) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Wrap(
                    children: [
                      InputChip(
                        label: Text(_selectedCategory),
                        onPressed: _showCategoriesBottomSheet,
                        avatar: const Icon(Icons.filter_list, size: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              // Book Grid
              Expanded(
                child: ResponsiveBookGrid(
                  books: _filteredBooks,
                  onBookTap: _navigateToBookDetail,
                  onAddToCart: _addToCart,
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: _cartItemCount > 0
          ? FloatingActionButton(
        onPressed: _showCartBottomSheet,
        child: Stack(
          children: [
            const Icon(Icons.shopping_cart),
            if (_cartItemCount > 0)
              Positioned(
                right: 0,
                top: 0,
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
                    _cartItemCount > 9 ? '9+' : _cartItemCount.toString(),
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
      )
          : null,
    );
  }

  void _navigateToBookDetail(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailScreen(
          book: book,
          onAddToCart: () => _addToCart(book),
        ),
      ),
    );
  }

  void _addToCart(Book book) {
    setState(() {
      _cart.addItem(book);
      _cartItemCount = _cart.itemCount;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${book.title}" added to cart'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              _cart.removeItem(book.id);
              _cartItemCount = _cart.itemCount;
            });
          },
        ),
      ),
    );
  }

  void _showHomeMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Welcome to Book Store!')),
    );
  }

  void _showCategoriesBottomSheet() {
    final categories = [
      'All Books',
      'Programming',
      'Design',
      'Business',
      'Fiction',
      'Science',
    ];

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Categories',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categories.map((category) {
                return FilterChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (selected) {
                    Navigator.of(context).pop();
                    setState(() {
                      _selectedCategory = category;
                      _filterBooksByCategory(category);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _filterBooksByCategory(String category) {
    if (category == 'All Books') {
      setState(() {
        _filteredBooks = _getSampleBooks();
      });
    } else {
      setState(() {
        _filteredBooks = _getSampleBooks().where((book) => book.category == category).toList();
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Showing: $category')),
    );
  }

  void _showCartBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(
          children: [
            const Text(
              'Shopping Cart',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_cart.isEmpty)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Your cart is empty',
                      style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add some books to get started!',
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Continue Shopping'),
                    ),
                  ],
                ),
              )
            else
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: _cart.items.length,
                        itemBuilder: (context, index) {
                          final item = _cart.items[index];
                          return Card(
                            child: ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: _getBookColor(item.book.id),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Center(
                                  child: Text(
                                    item.book.coverImage,
                                    style: const TextStyle(fontSize: 16, color: Colors.white),
                                  ),
                                ),
                              ),
                              title: Text(item.book.title),
                              subtitle: Text('\$${item.book.price.toStringAsFixed(2)} each'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove),
                                    onPressed: () {
                                      setState(() {
                                        if (item.quantity > 1) {
                                          _cart.updateQuantity(item.book.id, item.quantity - 1);
                                        } else {
                                          _cart.removeItem(item.book.id);
                                        }
                                        _cartItemCount = _cart.itemCount;
                                      });
                                    },
                                  ),
                                  Text('${item.quantity}'),
                                  IconButton(
                                    icon: const Icon(Icons.add),
                                    onPressed: () {
                                      setState(() {
                                        _cart.updateQuantity(item.book.id, item.quantity + 1);
                                        _cartItemCount = _cart.itemCount;
                                      });
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () {
                                      setState(() {
                                        _cart.removeItem(item.book.id);
                                        _cartItemCount = _cart.itemCount;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total: \$${_cart.totalPrice.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '$_cartItemCount items',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          FilledButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _showCheckoutDialog();
                            },
                            child: const Text('Checkout'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showCheckoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Checkout'),
        content: Text('Proceed with purchase of ${_cart.itemCount} items for \$${_cart.totalPrice.toStringAsFixed(2)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                _cart.clear();
                _cartItemCount = 0;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Purchase completed successfully!')),
              );
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showMobileMenu() {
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
                _showHomeMessage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.category),
              title: const Text('Categories'),
              onTap: () {
                Navigator.pop(context);
                _showCategoriesBottomSheet();
              },
            ),
            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text('Cart'),
              trailing: _cartItemCount > 0 ? Text('$_cartItemCount') : null,
              onTap: () {
                Navigator.pop(context);
                _showCartBottomSheet();
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('About'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Responsive Book Store v1.0')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  List<Book> _getSampleBooks() {
    return [
      Book(
        id: '1',
        title: 'Flutter Guide',
        author: 'John Doe',
        price: 29.99,
        coverImage: '📱',
        description: 'Complete guide to Flutter development with advanced concepts and examples for building modern mobile applications.',
        category: 'Programming',
      ),
      Book(
        id: '2',
        title: 'Dart Programming',
        author: 'Jane Smith',
        price: 24.99,
        coverImage: '🎯',
        description: 'Master Dart programming language with practical examples and best practices for Flutter development.',
        category: 'Programming',
      ),
      Book(
        id: '3',
        title: 'UI/UX Design',
        author: 'Mike Johnson',
        price: 34.99,
        coverImage: '🎨',
        description: 'Learn modern UI/UX design principles and create beautiful, user-friendly interfaces for mobile apps.',
        category: 'Design',
      ),
      Book(
        id: '4',
        title: 'Advanced Flutter',
        author: 'Sarah Wilson',
        price: 39.99,
        coverImage: '🚀',
        description: 'Advanced Flutter concepts including state management, animations, and performance optimization.',
        category: 'Programming',
      ),
      Book(
        id: '5',
        title: 'State Management',
        author: 'David Brown',
        price: 27.99,
        coverImage: '🔄',
        description: 'Comprehensive guide to state management in Flutter using various approaches and best practices.',
        category: 'Programming',
      ),
      Book(
        id: '6',
        title: 'Firebase Integration',
        author: 'Emily Davis',
        price: 31.99,
        coverImage: '🔥',
        description: 'Learn how to integrate Firebase services with Flutter for backend functionality and real-time features.',
        category: 'Programming',
      ),
    ];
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