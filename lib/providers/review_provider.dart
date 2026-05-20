import 'package:flutter/material.dart';
import '../models/review_model.dart';
import '../core/repositories/review_repository_interface.dart';
import 'dart:async';

class ReviewProvider with ChangeNotifier {
  final IReviewRepository _reviewRepository;
  List<ReviewModel> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription? _reviewsSubscription;

  ReviewProvider(this._reviewRepository);

  List<ReviewModel> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  @override
  void dispose() {
    _reviewsSubscription?.cancel();
    super.dispose();
  }

  void fetchReviews(String userId) {
    if (userId.isEmpty) {
      _reviews = [];
      notifyListeners();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _reviewsSubscription?.cancel();
    _reviewsSubscription = _reviewRepository.getReviews(userId).listen(
      (reviewList) {
        _reviews = reviewList;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> addReview(ReviewModel review) async {
    try {
      await _reviewRepository.addReview(review);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteReview(String reviewId) async {
    try {
      await _reviewRepository.deleteReview(reviewId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
