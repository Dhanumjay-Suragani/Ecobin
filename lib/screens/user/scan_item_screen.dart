import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import '../../services/user_service.dart';

class ScanItemScreen extends StatefulWidget {
  const ScanItemScreen({super.key});

  @override
  State<ScanItemScreen> createState() => _ScanItemScreenState();
}

class _ScanItemScreenState extends State<ScanItemScreen> {
  String? scannedCode;
  String? itemType;
  String? itemName;
  String? condition;
  bool? isWorking;
  bool? allPartsIncluded;
  String? description;
  List<XFile> images = [];
  bool isSubmitting = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  final List<Map<String, dynamic>> itemTypes = [
    {'label': 'Mobile Phone', 'icon': Icons.phone_android},
    {'label': 'Laptop', 'icon': Icons.laptop},
    {'label': 'Monitor', 'icon': Icons.desktop_windows},
    {'label': 'Printer', 'icon': Icons.print},
    {'label': 'Cables/Wires', 'icon': Icons.cable},
    {'label': 'Batteries', 'icon': Icons.battery_full},
    {'label': 'TV', 'icon': Icons.tv},
    {'label': 'Others', 'icon': Icons.settings},
  ];

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void dispose() {
    _itemNameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> scanBarcode() async {
    try {
      final code = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const BarcodeScannerView(),
        ),
      );
      if (code != null && code is String) {
        setState(() {
          scannedCode = code;
        });
        await _audioPlayer.play(AssetSource('sounds/success.mp3'));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Scan successful!')),
        );
      } else {
        await _audioPlayer.play(AssetSource('sounds/error.mp3'));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Scan failed. Please try again.')),
        );
      }
    } catch (e) {
      await _audioPlayer.play(AssetSource('sounds/error.mp3'));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Scan error: $e')),
      );
    }
  }

  Future<void> pickImage() async {
    if (images.length >= 3) return;
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.camera);
    if (img != null) {
      setState(() {
        images.add(img);
      });
    }
  }

  Future<bool> canScan(String code) async {
    final query = await FirebaseFirestore.instance
        .collection('scans')
        .where('code', isEqualTo: code)
        .get();
    return query.docs.isEmpty;
  }

  Future<bool> canScanNow() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    final query = await FirebaseFirestore.instance
        .collection('scans')
        .where('userId', isEqualTo: uid)
        .orderBy('timestamp', descending: true)
        .limit(1)
        .get();
    if (query.docs.isEmpty) return true;
    final last = query.docs.first['timestamp'] as Timestamp;
    return DateTime.now().difference(last.toDate()).inSeconds > 60;
  }

  Future<void> submit() async {
    if (scannedCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please scan a barcode/QR code.')),
      );
      return;
    }
    // Check for duplicate scan
    final existingScan = await FirebaseFirestore.instance
        .collection('scans')
        .where('code', isEqualTo: scannedCode)
        .limit(1)
        .get();
    if (existingScan.docs.isNotEmpty) {
      final scanData = existingScan.docs.first.data();
      final userId = scanData['userId'];
      final timestamp = scanData['timestamp'] as Timestamp?;
      String userName = 'Unknown';
      if (userId != null) {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
        final userData = userDoc.data();
        if (userData != null) {
          userName = userData['userName'] ?? userData['firstName'] ?? 'User';
        }
      }
      String timeAgo = '';
      if (timestamp != null) {
        final now = DateTime.now();
        final diff = now.difference(timestamp.toDate());
        if (diff.inDays > 0) {
          timeAgo = '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
        } else if (diff.inHours > 0) timeAgo = '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
        else if (diff.inMinutes > 0) timeAgo = '${diff.inMinutes} minute${diff.inMinutes > 1 ? 's' : ''} ago';
        else timeAgo = 'just now';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('This item was already scanned by $userName $timeAgo.')),
      );
      return;
    }
    if (itemType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an item type.')),
      );
      return;
    }
    if (itemName == null || itemName!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the item name.')),
      );
      return;
    }
    if (condition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select the item condition.')),
      );
      return;
    }
    if (isWorking == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please specify if the item is working.')),
      );
      return;
    }
    if (allPartsIncluded == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please specify if all parts are included.')),
      );
      return;
    }
    if (images.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please take 3 images of the item.')),
      );
      return;
    }
    setState(() => isSubmitting = true);

    final canScanItem = await canScan(scannedCode!);
    if (!canScanItem) {
      setState(() => isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This item has already been scanned.')),
      );
      return;
    }
    final canScanTime = await canScanNow();
    if (!canScanTime) {
      setState(() => isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait 1 minute before scanning another item.')),
      );
      return;
    }

    // Store the scan
    final uid = FirebaseAuth.instance.currentUser?.uid;
    // Calculate points (example logic)
    int points = 10;
    if (condition == 'Good') points += 5;
    if (isWorking == true) points += 5;
    if (allPartsIncluded == true) points += 5;
    await FirebaseFirestore.instance.collection('scans').add({
      'userId': uid,
      'code': scannedCode,
      'itemType': itemType,
      'itemName': itemName,
      'condition': condition,
      'isWorking': isWorking,
      'allPartsIncluded': allPartsIncluded,
      'description': description,
      'timestamp': FieldValue.serverTimestamp(),
      'points': points,
    });
    // Update user points
    if (uid != null) {
      await UserService().addPoints(points);
    }
    setState(() {
      isSubmitting = false;
      scannedCode = null;
      itemType = null;
      itemName = null;
      condition = null;
      isWorking = null;
      allPartsIncluded = null;
      description = null;
      images.clear();
      _itemNameController.clear();
      _descriptionController.clear();
    });
    await _audioPlayer.play(AssetSource('sounds/success.mp3'));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Scan submitted! You earned $points points.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Item'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                onPressed: scanBarcode,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan Bar/QR Code'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              if (scannedCode != null) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Scanned Code',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          scannedCode!,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              // Item Type Dropdown with icons
              DropdownButtonFormField<String>(
                value: itemType,
                decoration: const InputDecoration(
                  labelText: 'Item Type *',
                  border: OutlineInputBorder(),
                ),
                items: itemTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type['label'],
                    child: Row(
                      children: [
                        Icon(type['icon'], color: Colors.green),
                        const SizedBox(width: 8),
                        Text(type['label']),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) => setState(() => itemType = val),
                validator: (val) => val == null ? 'Select item type' : null,
              ),
              const SizedBox(height: 16),
              // Item Name Input
              TextFormField(
                controller: _itemNameController,
                decoration: const InputDecoration(
                  labelText: 'Item Name *',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) => itemName = val,
                validator: (val) => (val == null || val.isEmpty) ? 'Enter item name' : null,
              ),
              const SizedBox(height: 16),
              // Description Input
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (Optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onChanged: (val) => description = val,
              ),
              const SizedBox(height: 16),
              // Condition (Radio buttons in a row)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Condition *', style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          const Text('Good'),
                          Radio<String>(
                            value: 'Good',
                            groupValue: condition,
                            onChanged: (val) => setState(() => condition = val),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Fair'),
                          Radio<String>(
                            value: 'Fair',
                            groupValue: condition,
                            onChanged: (val) => setState(() => condition = val),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Poor'),
                          Radio<String>(
                            value: 'Poor',
                            groupValue: condition,
                            onChanged: (val) => setState(() => condition = val),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Checkboxes in a row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      const Text('Is the item\nworking?', textAlign: TextAlign.center),
                      Checkbox(
                        value: isWorking ?? false,
                        onChanged: (val) => setState(() => isWorking = val),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      const Text('Are all parts\nincluded?', textAlign: TextAlign.center),
                      Checkbox(
                        value: allPartsIncluded ?? false,
                        onChanged: (val) => setState(() => allPartsIncluded = val),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Image Picker Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(3, (i) {
                  return GestureDetector(
                    onTap: images.length > i ? null : pickImage,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green, width: 1),
                      ),
                      child: images.length > i
                          ? Image.file(
                              File(images[i].path),
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.camera_alt, color: Colors.green, size: 32),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Submit Item', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        currentIndex: 1,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/dashboard');
              break;
            case 1:
              // Already on scan
              break;
            case 2:
              Navigator.pushReplacementNamed(context, '/rewards');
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
    );
  }
}

class BarcodeScannerView extends StatelessWidget {
  const BarcodeScannerView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Code')),
      body: MobileScanner(
        onDetect: (capture) {
          final barcode = capture.barcodes.first.rawValue;
          if (barcode != null) {
            Navigator.pop(context, barcode);
          }
        },
      ),
    );
  }
}

class _ConditionSection extends StatefulWidget {
  final void Function(String condition, bool isWorking, bool allPartsIncluded) onChanged;
  const _ConditionSection({required this.onChanged});
  @override
  State<_ConditionSection> createState() => _ConditionSectionState();
}

class _ConditionSectionState extends State<_ConditionSection> {
  String? _condition;
  bool? _isWorking;
  bool? _allPartsIncluded;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Condition *', style: TextStyle(fontWeight: FontWeight.bold)),
        Row(
          children: ['Good', 'Fair', 'Poor'].map((c) {
            return Expanded(
              child: RadioListTile<String>(
                title: Text(c),
                value: c,
                groupValue: _condition,
                onChanged: (val) {
                  setState(() => _condition = val);
                  widget.onChanged(_condition!, _isWorking ?? false, _allPartsIncluded ?? false);
                },
              ),
            );
          }).toList(),
        ),
        Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                title: const Text('Is the item working?'),
                value: _isWorking ?? false,
                onChanged: (val) {
                  setState(() => _isWorking = val);
                  widget.onChanged(_condition ?? '', _isWorking ?? false, _allPartsIncluded ?? false);
                },
              ),
            ),
            Expanded(
              child: CheckboxListTile(
                title: const Text('Are all parts included?'),
                value: _allPartsIncluded ?? false,
                onChanged: (val) {
                  setState(() => _allPartsIncluded = val);
                  widget.onChanged(_condition ?? '', _isWorking ?? false, _allPartsIncluded ?? false);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
} 