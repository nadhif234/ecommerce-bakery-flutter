import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PaymentMethodsPage extends StatefulWidget {
  const PaymentMethodsPage({super.key});

  @override
  State<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends State<PaymentMethodsPage> {
  final _inputController = TextEditingController();
  String _selectedType = "E-Wallet";

  Future<void> _tambahMetode(String uid, List<dynamic> currentList) async {
    if (_inputController.text.trim().isEmpty) return;
    
    List<dynamic> updatedList = List.from(currentList);
    updatedList.add({
      'tipe': _selectedType,
      'detail': _inputController.text.trim(),
    });

    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'payment_methods': updatedList,
    }, SetOptions(merge: true));

    _inputController.clear();
  }

  Future<void> _hapusMetode(String uid, Map<String, dynamic> item, List<dynamic> currentList) async {
    List<dynamic> updatedList = List.from(currentList);
    updatedList.removeWhere((element) => element['detail'] == item['detail'] && element['tipe'] == item['tipe']);
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'payment_methods': updatedList,
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text("Metode Pembayaran", style: TextStyle(color: Color(0xFF4E342E), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4E342E)),
      ),
      body: user == null
          ? const Center(child: Text("Silakan login"))
          : StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                List<dynamic> methodsList = [];
                if (snapshot.hasData && snapshot.data!.exists) {
                  var data = snapshot.data!.data() as Map<String, dynamic>;
                  methodsList = data['payment_methods'] ?? [];
                }

                return Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        value: _selectedType,
                        decoration: const InputDecoration(labelText: "Jenis Metode"),
                        items: ["E-Wallet", "Transfer Bank", "QRIS"].map((t) {
                          return DropdownMenuItem(value: t, child: Text(t));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedType = val);
                        },
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _inputController,
                        decoration: const InputDecoration(
                          labelText: "Nomor HP / Rekening / Detail",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => _tambahMetode(user.uid, methodsList),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC68B59)),
                        child: const Text("Simpan Metode Pembayaran", style: TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(height: 25),
                      const Text("Metode Pembayaran Saya", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF4E342E))),
                      const SizedBox(height: 10),
                      Expanded(
                        child: ListView.builder(
                          itemCount: methodsList.length,
                          itemBuilder: (context, index) {
                            var item = methodsList[index] as Map<String, dynamic>;
                            return Card(
                              color: Colors.white,
                              child: ListTile(
                                leading: Icon(
                                  item['tipe'] == "E-Wallet" ? Icons.wallet : Icons.account_balance,
                                  color: const Color(0xFFC68B59),
                                ),
                                title: Text(item['tipe'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text(item['detail'] ?? '-'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () => _hapusMetode(user.uid, item, methodsList),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}