import 'dart:async';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

import '../models/chat_message.dart';
import '../models/credit.dart';
import '../models/customer.dart';
import '../models/expense.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../services/analytics_service.dart';
import '../services/firestore_service.dart';
import '../services/voice_service.dart';

class DukaanProvider extends ChangeNotifier {
  FirestoreService? _firestoreService;
  VoiceService? _voiceService;
  AnalyticsService? _analyticsService;

  final List<Product> _products = [];
  final List<Sale> _sales = [];
  final List<Expense> _expenses = [];
  final List<Customer> _customers = [];
  final List<Credit> _credits = [];
  final List<ChatMessage> _chatMessages = [];

  StreamSubscription<List<Product>>? _productsSub;
  StreamSubscription<List<Sale>>? _salesSub;
  StreamSubscription<List<Expense>>? _expensesSub;
  StreamSubscription<List<Customer>>? _customersSub;
  StreamSubscription<List<Credit>>? _creditsSub;

  bool _isConfigured = false;
  bool _voiceAvailable = false;
  bool _isListening = false;
  int _selectedTab = 0;

  final String _userId = 'demo_user';

  List<Product> get products => List.unmodifiable(_products);
  List<Sale> get sales => List.unmodifiable(_sales);
  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<Customer> get customers => List.unmodifiable(_customers);
  List<Credit> get credits => List.unmodifiable(_credits);
  List<ChatMessage> get chatMessages => List.unmodifiable(_chatMessages);
  bool get isListening => _isListening;
  bool get voiceAvailable => _voiceAvailable;
  int get selectedTab => _selectedTab;

  double get todaysSales => _analyticsService?.todaysSales(_sales) ?? 0.0;
  double get weeklySales => _analyticsService?.weeklySales(_sales) ?? 0.0;

  double get dailyProfit =>
      _analyticsService?.dailyProfit(sales: _sales, expenses: _expenses) ?? 0.0;

  Map<String, double> get stockPrediction =>
      _analyticsService?.movingAverageStockPrediction(
        products: _products,
        sales: _sales,
      ) ??
      {};

  Product? get lowestStockItem {
    if (_products.isEmpty) return null;
    _products.sort((a, b) => a.stock.compareTo(b.stock));
    return _products.first;
  }

  void configure({
    required FirestoreService firestoreService,
    required VoiceService voiceService,
    required AnalyticsService analyticsService,
  }) {
    _firestoreService = firestoreService;
    _voiceService = voiceService;
    _analyticsService = analyticsService;

    if (_isConfigured) return;
    _isConfigured = true;
    _initialize();
  }

  Future<void> _initialize() async {
    _voiceAvailable = await _voiceService?.initialize() ?? false;

    _productsSub = _firestoreService?.streamProducts(_userId).listen((items) {
      _products
        ..clear()
        ..addAll(items);
      notifyListeners();
    });

    _salesSub = _firestoreService?.streamSales(_userId).listen((items) {
      _sales
        ..clear()
        ..addAll(items);
      notifyListeners();
    });

    _expensesSub = _firestoreService?.streamExpenses(_userId).listen((items) {
      _expenses
        ..clear()
        ..addAll(items);
      notifyListeners();
    });

    _customersSub = _firestoreService?.streamCustomers(_userId).listen((items) {
      _customers
        ..clear()
        ..addAll(items);
      notifyListeners();
    });

    _creditsSub = _firestoreService?.streamCredits(_userId).listen((items) {
      _credits
        ..clear()
        ..addAll(items);
      notifyListeners();
    });

    _seedDemoData();
    notifyListeners();
  }

  void setTab(int index) {
    _selectedTab = index;
    notifyListeners();
  }

  Future<void> toggleListening() async {
    if (!_voiceAvailable || _voiceService == null) return;

    if (_voiceService!.isListening) {
      await _voiceService!.stopListening();
      _isListening = false;
      notifyListeners();
      return;
    }

    _isListening = true;
    notifyListeners();

    await _voiceService!.startListening(onResult: _onSpeechResult);
  }

  Future<void> _onSpeechResult(SpeechRecognitionResult result) async {
    if (result.recognizedWords.trim().isEmpty) return;

    if (result.finalResult) {
      final text = result.recognizedWords.trim();
      _isListening = false;
      _addChat(text: text, isUser: true);
      await processVoiceCommand(text);
      notifyListeners();
    }
  }

  Future<void> processVoiceCommand(String input) async {
    final normalized = input.toLowerCase().trim();

    final addStockRegex = RegExp(r'add\s+(\d+)\s+.*of\s+(.+)\s+to\s+stock');
    final saleRegex = RegExp(r'sold\s+(\d+)\s+(.+)\s+for\s+(\d+)');
    final expenseRegex = RegExp(r'expense\s+(\d+)\s+(.+)');
    final udharRegex = RegExp(r'udhar\s+(\d+)\s+to\s+(.+)');

    if (addStockRegex.hasMatch(normalized)) {
      final match = addStockRegex.firstMatch(normalized)!;
      final qty = int.parse(match.group(1)!);
      final name = _title(match.group(2)!);

      final existing = _products.where((product) =>
          product.name.toLowerCase() == name.toLowerCase());
      if (existing.isNotEmpty) {
        final item = existing.first;
        final updated = Product(
          id: item.id,
          userId: item.userId,
          name: item.name,
          stock: item.stock + qty,
          unitPrice: item.unitPrice,
          updatedAt: DateTime.now(),
        );
        _replaceProduct(updated);
        await _firestoreService?.updateProductStock(
          productId: updated.id,
          stock: updated.stock,
        );
      } else {
        final newProduct = Product(
          id: _id('prod'),
          userId: _userId,
          name: name,
          stock: qty,
          unitPrice: 0,
          updatedAt: DateTime.now(),
        );
        _products.add(newProduct);
        await _firestoreService?.addProduct(newProduct);
      }
      await _respond('Got it! $qty packets of $name added to stock.');
      return;
    }

    if (saleRegex.hasMatch(normalized)) {
      final match = saleRegex.firstMatch(normalized)!;
      final qty = int.parse(match.group(1)!);
      final productName = _title(match.group(2)!);
      final amount = double.parse(match.group(3)!);

      final product = _products.where((item) =>
          item.name.toLowerCase() == productName.toLowerCase());
      String productId = _id('prod');

      if (product.isNotEmpty) {
        final existing = product.first;
        productId = existing.id;
        _replaceProduct(Product(
          id: existing.id,
          userId: existing.userId,
          name: existing.name,
          stock: (existing.stock - qty).clamp(0, 1 << 20),
          unitPrice: existing.unitPrice,
          updatedAt: DateTime.now(),
        ));
      }

      final sale = Sale(
        id: _id('sale'),
        userId: _userId,
        productId: productId,
        productName: productName,
        quantity: qty,
        totalAmount: amount,
        createdAt: DateTime.now(),
      );
      _sales.insert(0, sale);
      await _firestoreService?.addSale(sale);

      await _respond('Sale recorded: $qty $productName for ₹${amount.toStringAsFixed(0)}.');
      return;
    }

    if (expenseRegex.hasMatch(normalized)) {
      final match = expenseRegex.firstMatch(normalized)!;
      final amount = double.parse(match.group(1)!);
      final title = _title(match.group(2)!);
      final expense = Expense(
        id: _id('exp'),
        userId: _userId,
        title: title,
        amount: amount,
        createdAt: DateTime.now(),
      );
      _expenses.insert(0, expense);
      await _firestoreService?.addExpense(expense);
      await _respond('Expense noted: ₹${amount.toStringAsFixed(0)} for $title.');
      return;
    }

    if (udharRegex.hasMatch(normalized)) {
      final match = udharRegex.firstMatch(normalized)!;
      final amount = double.parse(match.group(1)!);
      final customerName = _title(match.group(2)!);

      Customer customer;
      final found = _customers.where((c) =>
          c.name.toLowerCase() == customerName.toLowerCase());
      if (found.isNotEmpty) {
        customer = found.first;
      } else {
        customer = Customer(
          id: _id('cus'),
          userId: _userId,
          name: customerName,
          phone: '',
        );
        _customers.add(customer);
        await _firestoreService?.addCustomer(customer);
      }

      final credit = Credit(
        id: _id('cred'),
        userId: _userId,
        customerId: customer.id,
        amount: amount,
        isSettled: false,
        note: 'Voice udhar entry',
        createdAt: DateTime.now(),
      );
      _credits.insert(0, credit);
      await _firestoreService?.addCredit(credit);
      await _respond('Udhar added: ₹${amount.toStringAsFixed(0)} to $customerName.');
      return;
    }

    await _respond('Command not recognized. Try: add stock, sold, expense, or udhar.');
  }

  void _replaceProduct(Product updated) {
    final index = _products.indexWhere((element) => element.id == updated.id);
    if (index == -1) return;
    _products[index] = updated;
  }

  Future<void> _respond(String text) async {
    _addChat(text: text, isUser: false);
    await _voiceService?.speak(text);
    notifyListeners();
  }

  void _addChat({required String text, required bool isUser}) {
    _chatMessages.insert(
      0,
      ChatMessage(
        id: _id('chat'),
        text: text,
        isUser: isUser,
        timestamp: DateTime.now(),
      ),
    );
    if (_chatMessages.length > 12) {
      _chatMessages.removeRange(12, _chatMessages.length);
    }
  }

  void _seedDemoData() {
    if (_products.isNotEmpty || _chatMessages.isNotEmpty) return;

    _products.addAll([
      Product(
        id: _id('prod'),
        userId: _userId,
        name: 'Soap',
        stock: 42,
        unitPrice: 28,
        updatedAt: DateTime.now(),
      ),
      Product(
        id: _id('prod'),
        userId: _userId,
        name: 'Chips',
        stock: 5,
        unitPrice: 20,
        updatedAt: DateTime.now(),
      ),
    ]);

    _sales.addAll([
      Sale(
        id: _id('sale'),
        userId: _userId,
        productId: _products.first.id,
        productName: 'Soap',
        quantity: 10,
        totalAmount: 12500,
        createdAt: DateTime.now(),
      ),
      Sale(
        id: _id('sale'),
        userId: _userId,
        productId: _products.first.id,
        productName: 'Soap',
        quantity: 8,
        totalAmount: 59800,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ]);

    _chatMessages.addAll([
      ChatMessage(
        id: _id('chat'),
        text: 'Add 20 packets of Soap to stock.',
        isUser: true,
        timestamp: DateTime.now(),
      ),
      ChatMessage(
        id: _id('chat'),
        text: 'Got it! 20 packets of Soap added to stock.',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    ]);
  }

  String _id(String prefix) => '${prefix}_${DateTime.now().microsecondsSinceEpoch}';

  String _title(String text) {
    if (text.isEmpty) return text;
    final trimmed = text.trim();
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }

  @override
  void dispose() {
    _productsSub?.cancel();
    _salesSub?.cancel();
    _expensesSub?.cancel();
    _customersSub?.cancel();
    _creditsSub?.cancel();
    super.dispose();
  }
}
