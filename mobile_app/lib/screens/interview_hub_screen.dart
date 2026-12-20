import 'package:flutter/material.dart';
import 'interview_content_screen.dart';
import 'interview_setup_screen.dart';

class InterviewHubScreen extends StatelessWidget {
  const InterviewHubScreen({super.key});

  void open(BuildContext context, String title) {
    if (title == 'AI Interview Questions') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const InterviewSetupScreen()));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => InterviewContentScreen(title: title)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final modules = [
      ('AI Interview Questions', 'Generate role and experience-based questions with AI.', Icons.auto_awesome_rounded, const Color(0xFFE8F1FF)),
      ('Technical Preparation', 'Revise DSA, OOPs, DBMS, OS, CN, SQL and projects.', Icons.computer_rounded, const Color(0xFFF0E9FF)),
      ('HR Preparation', 'Prepare common HR and behavioural questions using STAR.', Icons.people_alt_rounded, const Color(0xFFFFEEE4)),
      ('Aptitude Practice', 'Practise quantitative, logical and verbal aptitude.', Icons.calculate_rounded, const Color(0xFFE5F7ED)),
      ('Coding Practice', 'Work through coding patterns from easy to medium.', Icons.code_rounded, const Color(0xFFE8F1FF)),
      ('Quick Revision Notes', 'Use concise notes and last-minute cheat sheets.', Icons.menu_book_rounded, const Color(0xFFF0E9FF)),
    ];
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9FE),
      appBar: AppBar(title: const Text('Interview Preparation'), backgroundColor: const Color(0xFFF2EEFA), foregroundColor: const Color(0xFF49316F)),
      body: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: ListView(padding: const EdgeInsets.all(18), children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF8060C5), Color(0xFFB29AE9)]), borderRadius: BorderRadius.circular(22)),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('YOUR PREPARATION WORKSPACE', style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              Text('Prepare with a clear plan ✨', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
              SizedBox(height: 7),
              Text('Learn concepts, practise questions and track topics as you complete them.', style: TextStyle(color: Colors.white, height: 1.4, fontSize: 13)),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('Choose a preparation module', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF302447))),
          const SizedBox(height: 12),
          ...modules.map((m) => Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: const BorderSide(color: Color(0xFFECE6F5))),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
              leading: Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: m.$4, borderRadius: BorderRadius.circular(12)), child: Icon(m.$3, color: const Color(0xFF7651B5))),
              title: Text(m.$1, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF302447), fontSize: 14)),
              subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text(m.$2, style: const TextStyle(fontSize: 11, height: 1.35, color: Color(0xFF665D73)))),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 15, color: Color(0xFF8060C5)),
              onTap: () => open(context, m.$1),
            ),
          )),
          const SizedBox(height: 8),
          const Text('Progress checklists are available inside each topic module. Progress is currently kept for the open session.', style: TextStyle(fontSize: 11, color: Color(0xFF766D80), height: 1.4)),
        ]),
      )),
    );
  }
}
