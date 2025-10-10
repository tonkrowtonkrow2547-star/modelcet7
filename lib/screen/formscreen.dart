import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/student.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key, required this.onAddStudent});
  final ValueChanged<Student> onAddStudent;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fnameCtrl = TextEditingController();
  final _lnameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _scoreCtrl = TextEditingController();

  late Future<FirebaseApp> firebase;

  // 🔧 ใช้เป็น getter เพื่อไม่ให้เรียก Firestore ก่อน initialize เสร็จ
  CollectionReference<Map<String, dynamic>> get _studentCollection =>
      FirebaseFirestore.instance.collection('student');

  @override
  void initState() {
    super.initState();
    firebase = Firebase.initializeApp();
  }

  @override
  void dispose() {
    _fnameCtrl.dispose();
    _lnameCtrl.dispose();
    _emailCtrl.dispose();
    _scoreCtrl.dispose();
    super.dispose();
  }

  InputDecoration _underlineDec(String hint) => InputDecoration(
        hintText: hint,
        isDense: true,
        border: const UnderlineInputBorder(),
        focusedBorder:
            const UnderlineInputBorder(borderSide: BorderSide(width: 2)),
      );

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final s = Student(
      fname: _fnameCtrl.text.trim(),
      lname: _lnameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      score: _scoreCtrl.text.trim(),
    );

    try {
      await _studentCollection.add({
        'fname': s.fname,
        'lname': s.lname,
        'email': s.email,
        'score': s.score,
        'createdAt': FieldValue.serverTimestamp(),
      });

      widget.onAddStudent(s);

      _fnameCtrl.clear();
      _lnameCtrl.clear();
      _emailCtrl.clear();
      _scoreCtrl.clear();
      FocusScope.of(context).unfocus();
      DefaultTabController.of(context)?.animateTo(1);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('บันทึกข้อมูลเรียบร้อยแล้ว!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('บันทึกล้มเหลว: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: firebase,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(child: Text('${snapshot.error}')),
          );
        }

        if (snapshot.connectionState == ConnectionState.done) {
          return Scaffold(
            backgroundColor: const Color(0xFFFDFBFF),
            appBar: AppBar(
              backgroundColor: const Color.fromARGB(255, 49, 224, 157),
              title: const Text(
                'แบบฟอร์มบันทึกคะแนนสอบ',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              centerTitle: true,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('ชื่อ', style: TextStyle(fontSize: 18)),
                      TextFormField(
                        controller: _fnameCtrl,
                        decoration: _underlineDec('กรอกชื่อ'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'กรุณาป้อนชื่อด้วยครับ' : null,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 18),

                      const Text('นามสกุล', style: TextStyle(fontSize: 18)),
                      TextFormField(
                        controller: _lnameCtrl,
                        decoration: _underlineDec('กรอกนามสกุล'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'กรุณาป้อนนามสกุลด้วยครับ' : null,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 18),

                      const Text('อีเมล', style: TextStyle(fontSize: 18)),
                      TextFormField(
                        controller: _emailCtrl,
                        decoration: _underlineDec('name@example.com'),
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'กรุณาป้อนอีเมล';
                          final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(v.trim());
                          return ok ? null : 'รูปแบบอีเมลไม่ถูกต้อง';
                        },
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 18),

                      const Text('คะแนน', style: TextStyle(fontSize: 18)),
                      TextFormField(
                        controller: _scoreCtrl,
                        decoration: _underlineDec('กรอกคะแนน 0–100'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'กรุณาป้อนคะแนน';
                          final x = double.tryParse(v);
                          if (x == null) return 'รูปแบบคะแนนไม่ถูกต้อง';
                          if (x < 0 || x > 100) return 'กรอก 0–100';
                          return null;
                        },
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 49, 224, 157),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 4,
                          ),
                          child: const Text(
                            'บันทึก',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
