import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final colorScheme = Theme.of(context).colorScheme;
    if (user == null) {
      return const Center(child: Text('Not logged in'));
    }
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacementNamed(context, '/dashboard');
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Rewards'),
          backgroundColor: colorScheme.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                Navigator.pushReplacementNamed(context, '/dashboard');
              }
            },
          ),
        ),
        backgroundColor: const Color(0xFFF6FAF6),
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.only(
                  left: 0,
                  right: 0,
                  top: 0,
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        // Responsive body
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: Column(
                            children: [
                              // Points card and rewards list
                              StreamBuilder<DocumentSnapshot>(
                                stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
                                builder: (context, userSnapshot) {
                                  if (userSnapshot.hasError) {
                                    return const Center(child: Text('Error loading points'));
                                  }
                                  if (!userSnapshot.hasData) {
                                    return const Center(child: CircularProgressIndicator());
                                  }
                                  final userData = userSnapshot.data?.data() as Map<String, dynamic>?;
                                  final totalPoints = userData?['points'] ?? 0;
                                  final redeemedPoints = userData?['redeemedPoints'] ?? 0;
                                  final onTheWayPoints = userData?['onTheWayPoints'] ?? 0;
                                  final redeemablePoints = totalPoints - (redeemedPoints + onTheWayPoints);
                                  return Column(
                                    children: [
                                      // Points Card
                                      Container(
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF4CAF50),
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        padding: const EdgeInsets.all(24),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              crossAxisAlignment: CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  '$totalPoints',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 48,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                const Padding(
                                                  padding: EdgeInsets.only(bottom: 8.0),
                                                  child: Text(
                                                    'Points',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 20,
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 24),
                                            Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          const Text('Redeemed', style: TextStyle(color: Colors.white, fontSize: 16)),
                                                          const SizedBox(width: 4),
                                                          Tooltip(
                                                            message: 'Points you have already redeemed',
                                                            child: Icon(Icons.info_outline, color: Colors.white, size: 18),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 16),
                                                      const Text('On the way', style: TextStyle(color: Colors.white, fontSize: 16)),
                                                      const SizedBox(height: 16),
                                                      const Text('Redeemable', style: TextStyle(color: Colors.white, fontSize: 16)),
                                                    ],
                                                  ),
                                                ),
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.end,
                                                  children: [
                                                    Text('$redeemedPoints', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                                    const SizedBox(height: 16),
                                                    Text('$onTheWayPoints', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                                    const SizedBox(height: 16),
                                                    Text('$redeemablePoints', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 20),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: const Color(0xFFC6F7B2),
                                                  foregroundColor: Colors.black,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  elevation: 0,
                                                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                                                ),
                                                onPressed: () {
                                                  // TODO: Implement redeem action
                                                },
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    const Text('Reedem', style: TextStyle(fontWeight: FontWeight.bold)),
                                                    Container(
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFFB2F7C6),
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      padding: const EdgeInsets.all(4),
                                                      child: const Icon(Icons.arrow_forward, size: 20),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 32),
                                      // Rewards List and Last 2 Items
                                      Expanded(
                                        child: StreamBuilder<QuerySnapshot>(
                                          stream: FirebaseFirestore.instance
                                              .collection('users')
                                              .doc(user.uid)
                                              .collection('rewards')
                                              .orderBy('date', descending: true)
                                              .snapshots(),
                                          builder: (context, rewardsSnapshot) {
                                            if (rewardsSnapshot.hasError) {
                                              return const Center(child: Text('Error loading rewards'));
                                            }
                                            if (!rewardsSnapshot.hasData) {
                                              return const Center(child: CircularProgressIndicator());
                                            }
                                            final rewards = rewardsSnapshot.data!.docs;
                                            if (rewards.isEmpty) {
                                              return const Center(child: Text('No rewards yet.'));
                                            }
                                            // Main rewards list (excluding last 2)
                                            final mainRewards = rewards.length > 2 ? rewards.sublist(0, rewards.length - 2) : [];
                                            final lastTwo = rewards.length >= 2 ? rewards.sublist(rewards.length - 2) : rewards;
                                            return Column(
                                              children: [
                                                if (mainRewards.isNotEmpty)
                                                  Expanded(
                                                    child: ListView.separated(
                                                      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
                                                      itemCount: mainRewards.length,
                                                      separatorBuilder: (context, i) => const SizedBox(height: 8),
                                                      itemBuilder: (context, i) {
                                                        final reward = mainRewards[i].data() as Map<String, dynamic>;
                                                        final name = reward['name'] ?? '';
                                                        final points = reward['points'] ?? 0;
                                                        final date = reward['date'] != null
                                                            ? (reward['date'] as Timestamp).toDate()
                                                            : null;
                                                        final color = _getColorForReward(name);
                                                        return Padding(
                                                          padding: const EdgeInsets.symmetric(horizontal: 16),
                                                          child: Container(
                                                            decoration: BoxDecoration(
                                                              color: Colors.white,
                                                              borderRadius: BorderRadius.circular(16),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: Colors.black.withOpacity(0.04),
                                                                  blurRadius: 4,
                                                                  offset: const Offset(0, 2),
                                                                ),
                                                              ],
                                                            ),
                                                            child: ListTile(
                                                              leading: CircleAvatar(
                                                                backgroundColor: color,
                                                                child: Text(
                                                                  name.isNotEmpty ? name[0].toUpperCase() : '',
                                                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                                                ),
                                                              ),
                                                              title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                                              subtitle: date != null
                                                                  ? Text(DateFormat('d MMM yy').format(date), style: const TextStyle(color: Colors.grey, fontSize: 13))
                                                                  : null,
                                                              trailing: Text(
                                                                '$points pts',
                                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                              ),
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                // Last 2 items at the bottom
                                                Padding(
                                                  padding: const EdgeInsets.only(top: 8, left: 16, right: 16, bottom: 8),
                                                  child: Column(
                                                    children: [
                                                      for (final doc in lastTwo)
                                                        Builder(
                                                          builder: (context) {
                                                            final reward = doc.data() as Map<String, dynamic>;
                                                            final name = reward['name'] ?? '';
                                                            final points = reward['points'] ?? 0;
                                                            final color = _getColorForReward(name);
                                                            return Padding(
                                                              padding: const EdgeInsets.only(bottom: 8),
                                                              child: Row(
                                                                children: [
                                                                  CircleAvatar(
                                                                    backgroundColor: color,
                                                                    radius: 16,
                                                                    child: Text(
                                                                      name.isNotEmpty ? name[0].toUpperCase() : '',
                                                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                                                    ),
                                                                  ),
                                                                  const SizedBox(width: 12),
                                                                  Expanded(
                                                                    child: Text(
                                                                      name,
                                                                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    '$points pts',
                                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                                                  ),
                                                                ],
                                                              ),
                                                            );
                                                          },
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 2,
          onTap: (index) {
            switch (index) {
              case 0:
                Navigator.pushReplacementNamed(context, '/dashboard');
                break;
              case 1:
                Navigator.pushReplacementNamed(context, '/scan-item');
                break;
              case 2:
                // Already on rewards
                break;
              case 3:
                Navigator.pushReplacementNamed(context, '/profile');
                break;
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: 'Scan'),
            BottomNavigationBarItem(icon: Icon(Icons.card_giftcard), label: 'Rewards'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

Color _getColorForReward(String name) {
  // Assign a color based on the reward name (or type)
  if (name.toLowerCase().contains('laptop')) return Colors.orange;
  if (name.toLowerCase().contains('mobile')) return Colors.indigo;
  if (name.toLowerCase().contains('voucher')) return Colors.green;
  return Colors.blueGrey;
} 