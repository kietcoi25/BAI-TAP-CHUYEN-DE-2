import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id;
  final String foodId;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final Timestamp timestamp;

  Review({
    required this.id,
    required this.foodId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.timestamp,
  });

  factory Review.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Review(
      id: doc.id,
      foodId: data['foodId'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Người dùng',
      rating: (data['rating'] ?? 0).toDouble(),
      comment: data['comment'] ?? '',
      timestamp: data['timestamp'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'foodId': foodId,
    'userId': userId,
    'userName': userName,
    'rating': rating,
    'comment': comment,
    'timestamp': FieldValue.serverTimestamp(),
  };
}