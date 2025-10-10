import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screen/formscreen.dart';
import 'screen/display.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // init Firebase ที่เดียวพอ
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Flutter demo Home page'),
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
  @override
  Widget build(BuildContext context) {
    // ⛔ อย่าใส่ const ครอบ DefaultTabController/Scaffold (กัน context ตายตัวเกินไป)
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 49, 224, 157),
        body: const TabBarView(
          children: [
            Formscreen(),
            DisplayScreen(),
          ],
        ),
        bottomNavigationBar: const TabBar(
          tabs: [
            Tab(text: 'บันทึกคะแนน'),
            Tab(text: 'รายชื่อนักเรียน'),
          ],
          labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          labelColor: Color.fromARGB(255, 255, 255, 255),
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
        ),
      ),
    );
  }
}
