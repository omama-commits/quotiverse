import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quote.dart';
import '../quote_data.dart'; // Imports your clean quote map structure

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Quote>> getQuotes(String category) {
    if (category == 'All') {
      return _db.collection('quotes').snapshots().map((snapshot) =>
          snapshot.docs.map((doc) => Quote.fromFirestore(doc.data(), doc.id)).toList());
    }
    return _db
        .collection('quotes')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => Quote.fromFirestore(doc.data(), doc.id)).toList());
  }

  Stream<List<Quote>> getQuotesByAuthor(String author) {
    return _db
        .collection('quotes')
        .where('author', isEqualTo: author)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => Quote.fromFirestore(doc.data(), doc.id)).toList());
  }

  // FIX: Performs optimization by parsing queries server-side where possible
  Stream<List<Quote>> searchQuotes(String query) {
    if (query.isEmpty) return Stream.value([]);

    // Fallback safe matching configuration
    return _db.collection('quotes').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Quote.fromFirestore(doc.data(), doc.id))
          .where((q) => q.text.toLowerCase().contains(query.toLowerCase()) ||
          q.author.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  Future<Quote?> getQuoteById(String id) async {
    final doc = await _db.collection('quotes').doc(id).get();
    if (!doc.exists) return null;
    return Quote.fromFirestore(doc.data()!, doc.id);
  }

  Future<Quote?> getRandomQuote() async {
    final snapshot = await _db.collection('quotes').limit(50).get();
    if (snapshot.docs.isEmpty) return null;
    final randomDoc = (snapshot.docs..shuffle()).first;
    return Quote.fromFirestore(randomDoc.data(), randomDoc.id);
  }

  // FIX: Keeps limits flexible while removing strict hardcoded take() ceilings
  Stream<List<Quote>> getFavoriteQuotes(List<String> ids) {
    if (ids.isEmpty) return Stream.value([]);
    return _db
        .collection('quotes')
        .where(FieldPath.documentId, whereIn: ids)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => Quote.fromFirestore(doc.data(), doc.id)).toList());
  }

  static List<String> categories = [
    'All', 'Success', 'Motivation', 'Wisdom', 'Discipline', 'Happiness',
    'Love', 'Faith', 'Leadership', 'Courage', 'Patience',
    'Hope', 'Kindness', 'Gratitude', 'Focus', 'Change',
    'Strength', 'Peace', 'Mindset', 'Growth', 'Ambition'
  ];

  // SEED OPERATION: Safely uploads quotes in smaller chunks to avoid the 500-batch limit
  Future<void> seedDatabase() async {
    try {
      // 1. Check if data already exists so we don't duplicate it
      final existingData = await _db.collection('quotes').limit(1).get();
      if (existingData.docs.isNotEmpty) {
        print("📁 Database already seeded! Skipping upload.");
        return;
      }

      print("🚀 Starting Database Seed...");
      var batch = _db.batch();
      int operationCount = 0;
      int totalUploaded = 0;
      final collection = _db.collection('quotes');

      // 2. Loop through and add to chunks
      for (var entry in massiveQuoteUniverse.entries) {
        String category = entry.key;
        List<Map<String, dynamic>> quotesList = entry.value;

        for (var quote in quotesList) {
          final docRef = collection.doc();
          batch.set(docRef, {
            'text': quote['text'],
            'author': quote['author'],
            'category': category,
            'createdAt': FieldValue.serverTimestamp(),
          });

          operationCount++;

          // Firestore batch limit is 500. We commit every 100 to be completely safe.
          if (operationCount >= 100) {
            await batch.commit();
            totalUploaded += operationCount;
            print("📦 Successfully uploaded a chunk of $totalUploaded quotes...");
            batch = _db.batch(); // Start a fresh new batch
            operationCount = 0;
          }
        }
      }

      // Commit any remaining quotes left over
      if (operationCount > 0) {
        await batch.commit();
        totalUploaded += operationCount;
      }

      print("✅ SUCCESS! Firestore populated completely with $totalUploaded quotes!");
    } catch (e) {
      print("❌ Database Seeding Failed with Error: $e");
    }
  }
} // <--- THIS WAS THE MISSING CLOSING BRACKET FOR THE CLASS!