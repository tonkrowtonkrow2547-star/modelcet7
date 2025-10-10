import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DisplayScreen extends StatefulWidget {
  const DisplayScreen({super.key});

  @override
  State<DisplayScreen> createState() => _DisplayScreenState();
}

class _DisplayScreenState extends State<DisplayScreen> {
  final _firestore = FirebaseFirestore.instance;

  Future<void> deleteStudent(String documentId) async {
    await _firestore.collection('student').doc(documentId).delete();
  }

  Future<void> editStudent(
    String documentId,
    String fname,
    String lname,
    String email,
    String score,
  ) async {
    final fnameCtrl = TextEditingController(text: fname);
    final lnameCtrl = TextEditingController(text: lname);
    final emailCtrl = TextEditingController(text: email);
    final scoreCtrl = TextEditingController(text: score);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('แก้ไขข้อมูลนักเรียน'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: fnameCtrl, decoration: const InputDecoration(labelText: 'ชื่อ')),
              TextField(controller: lnameCtrl, decoration: const InputDecoration(labelText: 'นามสกุล')),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'อีเมล')),
              TextField(controller: scoreCtrl, decoration: const InputDecoration(labelText: 'คะแนน')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ยกเลิก')),
          TextButton(
            onPressed: () async {
              await _firestore.collection('student').doc(documentId).update({
                'fname': fnameCtrl.text,
                'lname': lnameCtrl.text,
                'email': emailCtrl.text,
                'score': scoreCtrl.text,
              });
              Navigator.pop(context);
            },
            child: const Text('บันทึก'),
          ),
        ],
      ),
    );
  }

  Future<void> showDeleteConfirmation(String documentId) async {
    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('ยืนยันการลบข้อมูล'),
        content: const Text('คุณต้องการลบข้อมูลจริงๆ ใช่ไหมครับ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('ยกเลิก')),
          TextButton(
            onPressed: () async {
              await deleteStudent(documentId);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('ลบ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('รายงานคะแนนสอบ'),
        backgroundColor: const Color.fromARGB(255, 49, 224, 157),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('student')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('เกิดข้อผิดพลาดในการเชื่อมต่อฐานข้อมูล'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('ยังไม่มีข้อมูลนักเรียน'));
          }

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: snapshot.data!.docs.map((document) {
              final data = document.data() as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundColor: const Color.fromARGB(255, 49, 224, 157),
                    child: FittedBox(
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Text(
                          (data['score'] ?? '').toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    '${data['fname'] ?? ''} ${data['lname'] ?? ''}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  subtitle: Text('อีเมล: ${data['email'] ?? ''}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => editStudent(
                          document.id,
                          (data['fname'] ?? '').toString(),
                          (data['lname'] ?? '').toString(),
                          (data['email'] ?? '').toString(),
                          (data['score'] ?? '').toString(),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => showDeleteConfirmation(document.id),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
