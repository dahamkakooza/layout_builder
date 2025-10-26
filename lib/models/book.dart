class Book {
  final String id;
  final String title;
  final String author;
  final double price;
  final String coverImage;
  final String description;
  final String category;
  final String? imageUrl;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.coverImage,
    required this.description,
    this.category = 'Programming',
    this.imageUrl,
  });

  // Convert Book to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'price': price,
      'coverImage': coverImage,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
    };
  }

  // Create Book from Firestore Document
  factory Book.fromFirestore(String id, Map<String, dynamic> data) {
    return Book(
      id: id,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      coverImage: data['coverImage'] ?? '📚',
      description: data['description'] ?? '',
      category: data['category'] ?? 'Programming',
      imageUrl: data['imageUrl'],
    );
  }
}