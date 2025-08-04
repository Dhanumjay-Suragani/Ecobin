import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MigrateScansScreen extends StatefulWidget {
  const MigrateScansScreen({super.key});

  @override
  State<MigrateScansScreen> createState() => _MigrateScansScreenState();
}

class _MigrateScansScreenState extends State<MigrateScansScreen> {
  bool _isMigrating = false;
  int _migrated = 0;
  int _total = 0;
  String? _status;

  Future<void> _migrateOldScans() async {
    setState(() {
      _isMigrating = true;
      _migrated = 0;
      _total = 0;
      _status = null;
    });
    final firestore = FirebaseFirestore.instance;
    try {
      final scansSnapshot = await firestore.collection('scans').get();
      setState(() {
        _total = scansSnapshot.docs.length;
      });
      for (final doc in scansSnapshot.docs) {
        final data = doc.data();
        final userId = data['userId'];
        if (userId == null) continue;
        await firestore
            .collection('users')
            .doc(userId)
            .collection('scans')
            .doc(doc.id)
            .set(data);
        setState(() {
          _migrated++;
        });
      }
      setState(() {
        _status = 'Migration complete!';
        _isMigrating = false;
      });
    } catch (e) {
      setState(() {
        _status = 'Migration failed: $e';
        _isMigrating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Migrate Old Scans'),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'This will migrate all scans from the old top-level "scans" collection to the new user subcollections.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (_isMigrating)
              Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text('Migrated $_migrated of $_total scans...'),
                ],
              )
            else ...[
              ElevatedButton(
                onPressed: _migrateOldScans,
                child: const Text('Start Migration'),
              ),
              if (_status != null) ...[
                const SizedBox(height: 24),
                Text(
                  _status!,
                  style: TextStyle(
                    color: _status!.contains('complete')
                        ? Colors.green
                        : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ]
            ],
          ],
        ),
      ),
    );
  }
} 