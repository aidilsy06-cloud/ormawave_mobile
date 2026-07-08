import 'package:flutter/material.dart';
import '../core/network/api_client.dart';

class OrmawaFinanceProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<dynamic> _transactions = [];
  int _totalDebit = 0;
  int _totalCredit = 0;
  int _balance = 0;

  bool _isLoading = false;
  String? _error;

  List<dynamic> get transactions => _transactions;
  int get totalDebit => _totalDebit;
  int get totalCredit => _totalCredit;
  int get balance => _balance;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  // Admin: Fetch all transactions
  Future<void> fetchAdminTransactions({String? search, String? type}) async {
    _setLoading(true);
    _setError(null);
    try {
      String query = '';
      final List<String> params = [];
      if (search != null && search.isNotEmpty) {
        params.add('search=$search');
      }
      if (type != null && type.isNotEmpty && type != 'all') {
        params.add('type=$type');
      }
      if (params.isNotEmpty) {
        query = '?' + params.join('&');
      }

      final response = await _apiClient.get('/admin/finance$query');
      if (response != null) {
        _transactions = response['transactions'] ?? [];
        _totalDebit = response['total_debit'] ?? 0;
        _totalCredit = response['total_credit'] ?? 0;
        _balance = response['balance'] ?? 0;
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Admin: Add new transaction
  Future<bool> addTransaction(
    String type,
    int amount,
    String description,
    String date, {
    String? receiptPath,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final fields = {
        'type': type,
        'amount': amount.toString(),
        'description': description,
        'transaction_date': date,
      };

      dynamic response;
      if (receiptPath != null && receiptPath.isNotEmpty) {
        response = await _apiClient.postMultipart(
          '/admin/finance',
          fields,
          imagePath: receiptPath,
          imageKey: 'receipt',
        );
      } else {
        response = await _apiClient.post('/admin/finance', fields);
      }

      if (response != null) {
        _setLoading(false);
        await fetchAdminTransactions();
        return true;
      }
      throw 'Gagal menambahkan transaksi.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Admin: Update transaction
  Future<bool> updateTransaction(
    int transactionId,
    String type,
    int amount,
    String description,
    String date, {
    String? receiptPath,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final fields = {
        'type': type,
        'amount': amount.toString(),
        'description': description,
        'transaction_date': date,
      };

      dynamic response;
      if (receiptPath != null && receiptPath.isNotEmpty) {
        response = await _apiClient.postMultipart(
          '/admin/finance/$transactionId/update',
          fields,
          imagePath: receiptPath,
          imageKey: 'receipt',
        );
      } else {
        response = await _apiClient.post('/admin/finance/$transactionId/update', fields);
      }

      if (response != null) {
        _setLoading(false);
        await fetchAdminTransactions();
        return true;
      }
      throw 'Gagal memperbarui transaksi.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Admin: Delete transaction
  Future<bool> deleteTransaction(int transactionId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.delete('/admin/finance/$transactionId');
      if (response != null) {
        _setLoading(false);
        await fetchAdminTransactions();
        return true;
      }
      throw 'Gagal menghapus transaksi.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Student: Fetch transparency cash flow list of an Ormawa
  Future<void> fetchStudentTransactions(int ormawaId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/ormawas/$ormawaId/finance');
      if (response != null && response['data'] != null) {
        final data = response['data'];
        _transactions = data['transactions'] ?? [];
        _totalDebit = data['total_debit'] ?? 0;
        _totalCredit = data['total_credit'] ?? 0;
        _balance = data['balance'] ?? 0;
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
}
