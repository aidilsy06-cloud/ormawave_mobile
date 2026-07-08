import 'package:flutter/material.dart';
import '../core/network/api_client.dart';

class StudentProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<dynamic> _elections = [];
  Map<String, dynamic>? _selectedElection;
  List<dynamic> _documentRequests = [];
  List<dynamic> _joinedOrmawas = [];
  List<dynamic> _pointClaims = [];
  int _totalApprovedPoints = 0;
  List<dynamic> _myOrganizations = [];
  List<dynamic> _myApplications = [];

  bool _isLoading = false;
  String? _error;

  List<dynamic> get elections => _elections;
  Map<String, dynamic>? get selectedElection => _selectedElection;
  List<dynamic> get documentRequests => _documentRequests;
  List<dynamic> get joinedOrmawas => _joinedOrmawas;
  List<dynamic> get pointClaims => _pointClaims;
  int get totalApprovedPoints => _totalApprovedPoints;
  List<dynamic> get myOrganizations => _myOrganizations;
  List<dynamic> get myApplications => _myApplications;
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

  // E-Voting: Fetch elections list
  Future<void> fetchElections() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/elections');
      if (response != null && response['data'] != null) {
        _elections = response['data'];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // E-Voting: Fetch specific election details
  Future<void> fetchElectionDetails(int electionId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/elections/$electionId');
      if (response != null && response['data'] != null) {
        _selectedElection = response['data'];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // E-Voting: Cast a vote
  Future<bool> castVote(int electionId, int candidateId) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/elections/$electionId/vote', {
        'candidate_id': candidateId,
      });
      if (response != null && response['status'] == 'success') {
        _setLoading(false);
        // Refresh election details
        await fetchElectionDetails(electionId);
        return true;
      }
      throw response?['message'] ?? 'Gagal menyalurkan suara.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // E-Surat: Fetch document requests & joined organizations
  Future<void> fetchDocuments() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/documents');
      if (response != null && response['data'] != null) {
        _documentRequests = response['data']['requests'] ?? [];
        _joinedOrmawas = response['data']['joined_ormawas'] ?? [];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // E-Surat: Store new document request
  Future<bool> submitDocumentRequest(int ormawaId, String purpose, String content) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/documents', {
        'ormawa_id': ormawaId,
        'purpose': purpose,
        'content': content,
      });
      if (response != null && response['status'] == 'success') {
        _setLoading(false);
        await fetchDocuments();
        return true;
      }
      throw response?['message'] ?? 'Gagal mengajukan permohonan surat.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Activity Points: Fetch claims & approved points
  Future<void> fetchPoints() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/points');
      if (response != null && response['data'] != null) {
        _pointClaims = response['data']['claims'] ?? [];
        _totalApprovedPoints = response['data']['total_approved_points'] ?? 0;
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Activity Points: Submit point claim
  Future<bool> submitPointClaim(String title, String category, String proofPath) async {
    _setLoading(true);
    _setError(null);
    try {
      final fields = {
        'title': title,
        'category': category,
      };
      final response = await _apiClient.postMultipart(
        '/points',
        fields,
        imagePath: proofPath,
        imageKey: 'proof',
      );
      if (response != null && response['status'] == 'success') {
        _setLoading(false);
        await fetchPoints();
        return true;
      }
      throw response?['message'] ?? 'Gagal mengajukan klaim poin.';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Joined Organizations
  Future<void> fetchMyOrganizations() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/my-organizations');
      if (response != null && response['data'] != null) {
        _myOrganizations = response['data'];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Recruitment Applications
  Future<void> fetchApplications() async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.get('/applications');
      if (response != null && response['data'] != null) {
        _myApplications = response['data'];
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }
}
