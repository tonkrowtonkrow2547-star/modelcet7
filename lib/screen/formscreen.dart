import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';
import '../model/student.dart';

class Formscreen extends StatefulWidget {
  const Formscreen({super.key});

  @override
  State<Formscreen> createState() => _FormscreenState();
}

class _FormscreenState extends State<Formscreen> {
  final formKey = GlobalKey<FormState>();
  final Student myStudent = Student(fname: '', lname: '', email: '', score: '');

  final CollectionReference _studentCollection =
      FirebaseFirestore.instance.collection('student');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('แบบฟอร์มบันทึกคะแนนสอบ'),
        backgroundColor: const Color.fromARGB(255, 49, 224, 157),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ชื่อ', style: TextStyle(fontSize: 20)),
              TextFormField(
                validator: RequiredValidator(errorText: 'กรุณาป้อนชื่อด้วยค่ะ'),
                onSaved: (fname) => myStudent.fname = fname ?? '',
              ),
              const SizedBox(height: 15),

              const Text('นามสกุล', style: TextStyle(fontSize: 20)),
              TextFormField(
                validator: RequiredValidator(errorText: 'กรุณาป้อนนามสกุลด้วยค่ะ'),
                onSaved: (lname) => myStudent.lname = lname ?? '',
              ),
              const SizedBox(height: 15),

              const Text('อีเมล', style: TextStyle(fontSize: 20)),
              TextFormField(
                keyboardType: TextInputType.emailAddress,
                validator: MultiValidator([
                  EmailValidator(errorText: 'รูปแบบอีเมล์ไม่ถูกต้อง'),
                  RequiredValidator(errorText: 'กรุณาป้อนอีเมล์ด้วยค่ะ'),
                ]),
                onSaved: (email) => myStudent.email = email ?? '',
              ),
              const SizedBox(height: 15),

              const Text('คะแนน', style: TextStyle(fontSize: 20)),
              TextFormField(
                keyboardType: TextInputType.number,
                validator: RequiredValidator(errorText: 'กรุณาป้อนคะแนนด้วยค่ะ'),
                onSaved: (score) => myStudent.score = score ?? '',
              ),
              const SizedBox(height: 20),

              // ใช้ Builder เพื่อให้ได้ inner context ที่อยู่ใต้ DefaultTabController แน่นอน
              SizedBox(
                width: double.infinity,
                child: Builder(
                  builder: (innerCtx) => ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;

                      formKey.currentState!.save();

                      await _studentCollection.add({
                        'fname': myStudent.fname,
                        'lname': myStudent.lname,
                        'email': myStudent.email,
                        'score': myStudent.score,
                        'createdAt': FieldValue.serverTimestamp(),
                      });

                      formKey.currentState!.reset();

                      // สลับไปแท็บ "รายชื่อนักเรียน"
                      DefaultTabController.of(innerCtx)?.animateTo(1);

                      ScaffoldMessenger.of(innerCtx).showSnackBar(
                        const SnackBar(content: Text('บันทึกข้อมูลเรียบร้อยแล้ว!')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 49, 224, 157),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 3,
                    ),
                    child: const Text(
                      'บันทึก',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
