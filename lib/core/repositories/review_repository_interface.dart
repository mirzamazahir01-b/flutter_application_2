import '../../models/review_model.dart';

abstract class IReviewRepository {
  Stream<List<ReviewModel>> getReviews(String userId);
  Future<void> addReview(ReviewModel review);
  Future<void> deleteReview(String reviewId);
}
