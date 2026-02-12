import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart' as app;
import '../providers/advisory_provider.dart';

class AdvisoryScreen extends StatefulWidget {
  const AdvisoryScreen({super.key});

  @override
  AdvisoryScreenState createState() => AdvisoryScreenState();
}

class AdvisoryScreenState extends State<AdvisoryScreen> {
  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _responseController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<app.AuthProvider>(
        context,
        listen: false,
      );
      if (authProvider.isAuthenticated && authProvider.userId != null) {
        Provider.of<AdvisoryProvider>(context, listen: false).fetchRequests(
          authProvider.userId!,
          authProvider
              .userProfile!
              .isAdvisorRole, // FIX: Removed unnecessary ?? false
        );
      }
    });
  }

  Future<void> _submitQuestion() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<app.AuthProvider>(context, listen: false);
    final advisoryProvider = Provider.of<AdvisoryProvider>(
      context,
      listen: false,
    );

    try {
      await advisoryProvider.addRequest(context, {
        'question': _questionController.text.trim(),
        'userId': authProvider.userId!,
        'username': authProvider.userProfile!.username ?? 'Unknown User',
        'status': 'pending',
        'createdAt': Timestamp.now(),
      });
      if (!mounted) return;
      _questionController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Question submitted successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error submitting question: $e')));
    }
  }

  Future<void> _submitResponse(String requestId) async {
    if (_responseController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a response')));
      return;
    }

    final authProvider = Provider.of<app.AuthProvider>(context, listen: false);
    final advisoryProvider = Provider.of<AdvisoryProvider>(
      context,
      listen: false,
    );

    try {
      await advisoryProvider.respondToRequest(
        context: context,
        requestId: requestId,
        response: _responseController.text.trim(),
        advisorId: authProvider.userId!,
      );
      if (!mounted) return;
      _responseController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Response submitted successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error submitting response: $e')));
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _responseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<app.AuthProvider>(context);
    final advisoryProvider = Provider.of<AdvisoryProvider>(context);

    if (!authProvider.isAuthenticated) {
      return const Scaffold(
        body: Center(child: Text('Please log in to access advisory')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Advisory'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!(authProvider.userProfile?.isAdvisorRole ?? false)) ...[
              Text(
                'Ask a Question',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _questionController,
                      decoration: const InputDecoration(
                        labelText: 'Your Question',
                        prefixIcon: Icon(Icons.question_answer),
                      ),
                      maxLines: 4,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Question is required'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    advisoryProvider.isLoading
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: _submitQuestion,
                            child: const Text('Submit Question'),
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
            Text(
              (authProvider.userProfile?.isAdvisorRole ?? false)
                  ? 'Advise Requests'
                  : 'Your Questions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            advisoryProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : advisoryProvider.requests.isEmpty
                ? const Center(child: Text('No requests available'))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: advisoryProvider.requests.length,
                    itemBuilder: (context, index) {
                      final request = advisoryProvider.requests[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Question from ${request.username}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(request.question),
                              if (request.response != null) ...[
                                const SizedBox(height: 8),
                                const Text(
                                  'Response:',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(request.response!),
                              ],
                              if ((authProvider.userProfile?.isAdvisorRole ??
                                      false) &&
                                  request.status == 'pending') ...[
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _responseController,
                                  decoration: const InputDecoration(
                                    labelText: 'Your Response',
                                    prefixIcon: Icon(Icons.reply),
                                  ),
                                  maxLines: 4,
                                ),
                                const SizedBox(height: 16),
                                advisoryProvider.isLoading
                                    ? const CircularProgressIndicator()
                                    : ElevatedButton(
                                        onPressed: () =>
                                            _submitResponse(request.id),
                                        child: const Text('Submit Response'),
                                      ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
