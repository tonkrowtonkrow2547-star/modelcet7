import 'package:flutter/material.dart';
import '../model/student.dart';

class StudentsListScreen extends StatelessWidget {
  const StudentsListScreen({super.key, required this.students});
  final List<Student> students;

  @override
  Widget build(BuildContext context) {
    if (students.isEmpty) {
      return const Center(child: Text('ยังไม่มีรายชื่อนักเรียน'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: students.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final s = students[i];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            title: Text('${s.fname} ${s.lname}'),
            subtitle: Text('${s.email}   คะแนน: ${s.score}'),
            leading: CircleAvatar(child: Text(s.fname.isNotEmpty ? s.fname[0] : '?')),
          ),
        );
      },
    );
  }
}
