class Quote {
  final String id;
  final String text;
  final String author;
  final String category;

  Quote({
    required this.id,
    required this.text,
    required this.author,
    required this.category,
  });

  factory Quote.fromFirestore(Map<String, dynamic> data, String id) {
    return Quote(
      id: id,
      text: data['text'] ?? '',
      author: data['author'] ?? 'Unknown',
      category: data['category'] ?? 'General',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'text': text,
      'author': author,
      'category': category,
    };
  }
}
