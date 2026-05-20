import '../../models/payment_method_model.dart';

abstract class IPaymentMethodRepository {
  Stream<List<PaymentMethodModel>> getPaymentMethods(String userId);
  Future<void> addPaymentMethod(String userId, PaymentMethodModel paymentMethod);
  Future<void> deletePaymentMethod(String userId, String paymentId);
}
