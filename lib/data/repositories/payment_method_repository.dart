import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/repositories/payment_method_repository_interface.dart';
import '../../models/payment_method_model.dart';

class PaymentMethodRepository implements IPaymentMethodRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<PaymentMethodModel>> getPaymentMethods(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('paymentMethods')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => PaymentMethodModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Future<void> addPaymentMethod(String userId, PaymentMethodModel paymentMethod) async {
    final docRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('paymentMethods')
        .doc();
    
    final newPayment = PaymentMethodModel(
      paymentId: docRef.id,
      userId: userId,
      type: paymentMethod.type,
      number: paymentMethod.number,
      holder: paymentMethod.holder,
      expiry: paymentMethod.expiry,
      logo: paymentMethod.logo,
    );

    await docRef.set(newPayment.toMap());
  }

  @override
  Future<void> deletePaymentMethod(String userId, String paymentId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('paymentMethods')
        .doc(paymentId)
        .delete();
  }
}
