import 'book.dart';

class CartItem {
  final Book book;
  int quantity;

  CartItem({
    required this.book,
    this.quantity = 1,
  });

  double get totalPrice => book.price * quantity;
}

class Cart {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  void addItem(Book book) {
    final existingIndex = _items.indexWhere((item) => item.book.id == book.id);
    if (existingIndex >= 0) {
      _items[existingIndex].quantity++;
    } else {
      _items.add(CartItem(book: book));
    }
  }

  void removeItem(String bookId) {
    _items.removeWhere((item) => item.book.id == bookId);
  }

  void updateQuantity(String bookId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(bookId);
      return;
    }

    final existingIndex = _items.indexWhere((item) => item.book.id == bookId);
    if (existingIndex >= 0) {
      _items[existingIndex].quantity = newQuantity;
    }
  }

  void clear() {
    _items.clear();
  }

  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;
}