import 'package:flutter/material.dart';
import '../database/database.dart';
import '../models/review.dart';

class ReviewPage extends StatefulWidget {
  final String customerName;
  final bool Admin;

  const ReviewPage({
    super.key,
    required this.customerName,
    this.Admin = false
  });

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final _commentController = TextEditingController();

  late Future<List<Review>> _reviewsFuture;
  int _rating = 5;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.customerName);
    _reviewsFuture = AppDatabase.instance.getReviews();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final review = Review(
        customerName: _nameController.text.trim(),
        rating: _rating,
        comment: _commentController.text.trim(),
        createdAt: DateTime.now().toIso8601String(),
      );

      await AppDatabase.instance.insertReview(review);

      if (!mounted) return;

      _nameController.clear();
      _commentController.clear();

      setState(() {
        _reviewsFuture = AppDatabase.instance.getReviews();
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save review.')),
      );
    }
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);
    if (date == null) return value;

    final localDate = date.toLocal();
    return '${localDate.year}-'
        '${localDate.month.toString().padLeft(2, '0')}-'
        '${localDate.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!widget.Admin) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Write a Review',
                        style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        readOnly: true,
                        decoration: const InputDecoration(labelText: 'Your Name'),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: _rating,
                        decoration:
                        const InputDecoration(labelText: 'Rating'),
                        items: List.generate(
                          5,
                              (index) {
                            final value = index + 1;
                            return DropdownMenuItem(
                              value: value,
                              child: Text('$value stars'),
                            );
                          },
                        ),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _rating = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _commentController,
                        decoration:
                        const InputDecoration(labelText: 'Comment'),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _submitReview,
                        child: const Text('Submit Review'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFD84315),
                          foregroundColor: Colors.white)
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'Customer Reviews',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<Review>>(
            future: _reviewsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return const Text('Could not load reviews.');
              }

              final reviews = snapshot.data ?? [];

              if (reviews.isEmpty) {
                return const Text('No reviews yet.');
              }

              return Column(
                children: reviews.map((review) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            review.customerName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Row(
                            children: List.generate(
                              5,
                                  (index) => Icon(
                                index < review.rating
                                    ? Icons.star
                                    : Icons.star_border,
                                color: Colors.amber,
                                size: 20,
                              ),
                            ),
                          ),
                          if (review.comment.isNotEmpty)
                            Text(review.comment),
                          const SizedBox(height: 6),
                          Text(
                            _formatDate(review.createdAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}