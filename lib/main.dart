import 'package:flutter/material.dart';
import 'package:workshop7_145/screen/display.dart' hide DisplayScreen;
import 'model/student.dart';
import 'screen/formscreen.dart';
// ignore: unused_import
import 'screen/display.dart'; // ✅ import DisplayScreen

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MyHomePage(title: 'CET 3352-65'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // เก็บข้อมูลนักเรียนไว้ที่หน้าแม่ (ถ้าจะใช้แสดงในแท็บ 2)
  final List<Student> _students = [];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 49, 224, 157),
        body: TabBarView(
          children: [
            // ✅ แท็บ 1: ฟอร์มบันทึก
            FormScreen(
              onAddStudent: (s) {
                setState(() => _students.add(s));
                DefaultTabController.of(context).animateTo(1); // สลับไปแท็บ 2 หลังบันทึก
              },
            ),

            // ✅ แท็บ 2: DisplayScreen (ตามโจทย์)
            const DisplayScreen(),
          ],
        ),
        bottomNavigationBar: const TabBar(
          tabs: [
            Tab(text: 'บันทึกคะแนน'),
            Tab(text: 'รายชื่อนักเรียน'),
          ],
          labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
        ),
      ),
    );
  }
}
