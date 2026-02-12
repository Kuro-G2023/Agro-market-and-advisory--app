import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import '../models/advisory_request.dart';
import 'notification_provider.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdvisoryProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();
  List<AdvisoryRequest> _requests = [];
  bool _isLoading = false;

  List<AdvisoryRequest> get requests => _requests;
  bool get isLoading => _isLoading;

  Future<void> fetchRequests(String userId, bool isAdvisor) async {
    try {
      _isLoading = true;
      notifyListeners();
      QuerySnapshot snapshot;
      if (isAdvisor) {
        snapshot = await _firestore
            .collection('advisory_requests')
            .where('status', isEqualTo: 'pending')
            .get();
      } else {
        snapshot = await _firestore
            .collection('advisory_requests')
            .where('userId', isEqualTo: userId)
            .get();
      }
      _requests = snapshot.docs
          .map((doc) => AdvisoryRequest.fromFirestore(doc))
          .toList();
      _logger.i('Fetched ${_requests.length} advisory requests');
    } catch (e) {
      _logger.e('Error fetching requests: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addRequest(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    try {
      _isLoading = true;
      notifyListeners();
      final docRef = _firestore.collection('advisory_requests').doc();
      final request = AdvisoryRequest(
        id: docRef.id,
        question: data['question'],
        userId: data['userId'],
        username: data['username'],
        status: data['status'],
        createdAt: data['createdAt'],
      );
      await docRef.set(request.toFirestore());
      if (!context.mounted) return;
      await Provider.of<NotificationProvider>(
        context,
        listen: false,
      ).addNotification(
        title: 'New Advisory Request',
        body: '${data['username']} submitted a new question',
        recipientId:
            'all_advisors', // Note: This assumes a mechanism to handle 'all_advisors'
        requestId: docRef.id,
      );
      _logger.i('Advisory request added: ${docRef.id}');
    } catch (e) {
      _logger.e('Error adding request: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error adding request: $e')));
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> respondToRequest({
    required BuildContext context,
    required String requestId,
    required String response,
    required String advisorId,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();
      final docRef = _firestore.collection('advisory_requests').doc(requestId);
      final doc = await docRef.get();
      if (doc.exists) {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) throw Exception('User not authenticated');
        await docRef.update({
          'response': response,
          'advisorId': advisorId,
          'advisorUsername':
              user.displayName ?? user.email?.split('@')[0] ?? 'Advisor',
          'status': 'answered',
        });
        final request = AdvisoryRequest.fromFirestore(doc);
        if (!context.mounted) return;
        await Provider.of<NotificationProvider>(
          context,
          listen: false,
        ).addNotification(
          title: 'Advisory Response',
          body: 'Your question has been answered',
          recipientId: request.userId,
          requestId: requestId,
        );
        _logger.i('Response submitted for request: $requestId');
      }
    } catch (e) {
      _logger.e('Error responding to request: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error responding to request: $e')),
      );
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
