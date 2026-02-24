import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/credit.dart';
import '../models/customer.dart';
import '../models/expense.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../models/user_profile.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection('products');
  CollectionReference<Map<String, dynamic>> get _sales => _db.collection('sales');
  CollectionReference<Map<String, dynamic>> get _expenses =>
      _db.collection('expenses');
  CollectionReference<Map<String, dynamic>> get _customers =>
      _db.collection('customers');
  CollectionReference<Map<String, dynamic>> get _credits =>
      _db.collection('credits');

  Future<void> upsertUser(UserProfile profile) {
    return _users.doc(profile.id).set(profile.toMap(), SetOptions(merge: true));
  }

  Future<void> addProduct(Product product) {
    return _products.doc(product.id).set(product.toMap());
  }

  Future<void> updateProductStock({
    required String productId,
    required int stock,
  }) {
    return _products.doc(productId).update({'stock': stock});
  }

  Future<void> addSale(Sale sale) => _sales.doc(sale.id).set(sale.toMap());

  Future<void> addExpense(Expense expense) {
    return _expenses.doc(expense.id).set(expense.toMap());
  }

  Future<void> addCustomer(Customer customer) {
    return _customers.doc(customer.id).set(customer.toMap());
  }

  Future<void> addCredit(Credit credit) => _credits.doc(credit.id).set(credit.toMap());

  Stream<List<Product>> streamProducts(String userId) {
    return _products.where('user_id', isEqualTo: userId).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Product.fromMap(doc.data()))
              .toList(growable: false),
        );
  }

  Stream<List<Sale>> streamSales(String userId) {
    return _sales.where('user_id', isEqualTo: userId).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Sale.fromMap(doc.data()))
              .toList(growable: false),
        );
  }

  Stream<List<Expense>> streamExpenses(String userId) {
    return _expenses.where('user_id', isEqualTo: userId).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Expense.fromMap(doc.data()))
              .toList(growable: false),
        );
  }

  Stream<List<Customer>> streamCustomers(String userId) {
    return _customers.where('user_id', isEqualTo: userId).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Customer.fromMap(doc.data()))
              .toList(growable: false),
        );
  }

  Stream<List<Credit>> streamCredits(String userId) {
    return _credits.where('user_id', isEqualTo: userId).snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Credit.fromMap(doc.data()))
              .toList(growable: false),
        );
  }
}
