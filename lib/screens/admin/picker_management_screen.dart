import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_header.dart';

class PickerManagementScreen extends StatelessWidget {
  const PickerManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    if (!authService.isAdmin) {
      return const Scaffold(
        body: Center(child: Text('Access Denied')),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Column(
        children: [
          const AppHeader(title: 'Picker Management'),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('role', isEqualTo: 'picker')
                  .orderBy('name')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final pickers = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: pickers.length,
                  itemBuilder: (context, index) {
                    final pickerData = pickers[index].data() as Map<String, dynamic>;
                    final pickerId = pickers[index].id;
                    final name = pickerData['name'] ?? 'Anonymous';
                    final email = pickerData['email'] ?? '';
                    final assignedZones = pickerData['assignedZones'] ?? [];
                    final todayCollections = pickerData['todayCollections'] ?? 0;
                    final targetCollections = pickerData['targetCollections'] ?? 0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: Text(
                            name[0].toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(name),
                        subtitle: Text(email),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$todayCollections/$targetCollections',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  // TODO: Implement edit picker
                                } else if (value == 'assign_zone') {
                                  // TODO: Implement assign zone
                                } else if (value == 'view_stats') {
                                  // TODO: Implement view stats
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit Picker'),
                                ),
                                const PopupMenuItem(
                                  value: 'assign_zone',
                                  child: Text('Assign Zone'),
                                ),
                                const PopupMenuItem(
                                  value: 'view_stats',
                                  child: Text('View Stats'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Assigned Zones',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                if (assignedZones.isEmpty)
                                  const Text('No zones assigned')
                                else
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: assignedZones.map<Widget>((zone) {
                                      return Chip(
                                        label: Text(zone),
                                        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                        labelStyle: TextStyle(
                                          color: Theme.of(context).colorScheme.primary,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Implement add new picker
        },
        child: const Icon(Icons.add),
      ),
    );
  }
} 