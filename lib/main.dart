import 'package:flutter/material.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/services.dart'; // For clipboard functionality
import 'package:share_plus/share_plus.dart'; // For sharing functionality
import 'dart:io'; // For platform check

void main() {
  runApp(const MaterialApp(
    home: BottomTabbarExample(),
    debugShowCheckedModeBanner: false, // This removes the debug banner
  ));
}

class BottomTabbarExample extends StatefulWidget {
  const BottomTabbarExample({super.key});

  @override
  State<StatefulWidget> createState() => _BottomTabbarExampleState();
}

class _BottomTabbarExampleState extends State<BottomTabbarExample>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final TextEditingController _encryptMessageController =
      TextEditingController();
  final TextEditingController _encryptKeyController = TextEditingController();
  final TextEditingController _decryptMessageController =
      TextEditingController();
  final TextEditingController _decryptKeyController = TextEditingController();
  String _encryptedText = '';
  String _decryptedText = '';

  void encryptMessage() {
    try {
      final key =
          encrypt.Key.fromUtf8(_encryptKeyController.text.padRight(32, '0'));
      final iv = encrypt.IV.fromLength(16);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      final encrypted =
          encrypter.encrypt(_encryptMessageController.text, iv: iv);
      setState(() {
        _encryptedText = '${iv.base64}:${encrypted.base64}';
      });
    } catch (e) {
      showSnackbar('Error encrypting message: $e');
    }
  }

  void decryptMessage() {
    try {
      final parts = _decryptMessageController.text.split(':');
      if (parts.length != 2) {
        throw Exception('Invalid encrypted message format');
      }
      final iv = encrypt.IV.fromBase64(parts[0]);
      final encryptedText = parts[1];
      final key =
          encrypt.Key.fromUtf8(_decryptKeyController.text.padRight(32, '0'));
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      final decrypted = encrypter.decrypt64(encryptedText, iv: iv);
      setState(() {
        _decryptedText = decrypted;
      });
    } catch (e) {
      showSnackbar('Error decrypting message: $e');
    }
  }

  void clearFields() {
    setState(() {
      _encryptMessageController.clear();
      _encryptKeyController.clear();
      _decryptMessageController.clear();
      _decryptKeyController.clear();
      _encryptedText = '';
      _decryptedText = '';
    });
    showSnackbar('All fields cleared!');
  }

  void pasteToController(TextEditingController controller) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data != null && data.text != null) {
      controller.text = data.text!;
    } else {
      showSnackbar('Clipboard is empty!');
    }
  }

  void showSnackbar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> shareText(String text) async {
    try {
      // Check if platform supports sharing
      if (Platform.isAndroid || Platform.isIOS) {
        await Share.share(text);
      } else {
        showSnackbar('Sharing is not supported on this platform!');
      }
    } catch (e) {
      showSnackbar('Error while sharing: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        elevation: 4,
        toolbarHeight: 90, // Proper height for 3 lines without overlap
        title: const Text(
          'Encryption & Decryption\nMessaging Application\n(EDMA)',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
            height: 1.3, // line spacing
          ),
        ),
        backgroundColor: Colors.blue,
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.lock), text: 'Encryption'),
            Tab(icon: Icon(Icons.lock_open), text: 'Decryption'),
          ],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.red,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Encryption Tab
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Encryption',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Colors.red),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _encryptMessageController,
                              maxLines: 5,
                              decoration: const InputDecoration(
                                labelText: 'Enter Message to Encrypt',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.message),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                pasteToController(_encryptMessageController),
                            icon: const Icon(Icons.paste),
                            tooltip: 'Paste',
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _encryptKeyController,
                              decoration: const InputDecoration(
                                labelText: 'Enter Encryption Key',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.key),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                pasteToController(_encryptKeyController),
                            icon: const Icon(Icons.paste),
                            tooltip: 'Paste',
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: encryptMessage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Encrypt Message'),
                      ),
                      const SizedBox(height: 20),
                      if (_encryptedText.isNotEmpty)
                        Card(
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          elevation: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Encrypted Text:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                SelectableText(
                                  _encryptedText,
                                  style: const TextStyle(color: Colors.blue),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      onPressed: () {
                                        Clipboard.setData(ClipboardData(
                                            text: _encryptedText));
                                        showSnackbar('Copied to clipboard!');
                                      },
                                      icon: const Icon(Icons.copy),
                                      tooltip: 'Copy',
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          shareText(_encryptedText),
                                      icon: const Icon(Icons.share),
                                      tooltip: 'Share',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Decryption Tab
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Decryption',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Colors.green),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _decryptMessageController,
                              maxLines: 5,
                              decoration: const InputDecoration(
                                labelText: 'Enter Encrypted Message',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.lock_open),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                pasteToController(_decryptMessageController),
                            icon: const Icon(Icons.paste),
                            tooltip: 'Paste',
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _decryptKeyController,
                              decoration: const InputDecoration(
                                labelText: 'Enter Decryption Key',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.vpn_key),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                pasteToController(_decryptKeyController),
                            icon: const Icon(Icons.paste),
                            tooltip: 'Paste',
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: decryptMessage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Decrypt Message'),
                      ),
                      const SizedBox(height: 20),
                      if (_decryptedText.isNotEmpty)
                        Card(
                          margin: const EdgeInsets.symmetric(vertical: 8.0),
                          elevation: 4,
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Decrypted Text:',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                SelectableText(
                                  _decryptedText,
                                  style: const TextStyle(color: Colors.green),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      onPressed: () {
                                        Clipboard.setData(ClipboardData(
                                            text: _decryptedText));
                                        showSnackbar('Copied to clipboard!');
                                      },
                                      icon: const Icon(Icons.copy),
                                      tooltip: 'Copy',
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          shareText(_decryptedText),
                                      icon: const Icon(Icons.share),
                                      tooltip: 'Share',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Designed by P Radhakrishnan',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: const Color.fromARGB(255, 37, 6, 77),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: clearFields,
        child: const Icon(Icons.clear),
        tooltip: 'Clear All',
      ),
    );
  }
}
