import 'package:flutter/material.dart';

class InterviewContentScreen extends StatefulWidget {
  final String title;
  const InterviewContentScreen({super.key, required this.title});

  @override
  State<InterviewContentScreen> createState() => _InterviewContentScreenState();
}

class _InterviewContentScreenState extends State<InterviewContentScreen> {
  final Set<String> completed = {};

  static const Map<String, List<Map<String, String>>> content = {
    'Technical Preparation': [
      {'title':'OOPs','detail':'Four pillars: Encapsulation (bind data and methods), Abstraction (hide implementation), Inheritance (reuse parent features), Polymorphism (one interface, many forms).','priority':'High'},
      {'title':'DBMS and SQL','detail':'Prepare keys, normalization, ACID properties, joins, GROUP BY, subqueries, indexes and transactions. Practise writing queries, not only definitions.','priority':'High'},
      {'title':'Operating Systems','detail':'Revise process vs thread, CPU scheduling, deadlocks, memory management, paging, virtual memory and synchronization.','priority':'High'},
      {'title':'Computer Networks','detail':'Study OSI and TCP/IP models, TCP vs UDP, HTTP/HTTPS, DNS, IP addressing and the TCP handshake.','priority':'Medium'},
      {'title':'Data Structures','detail':'Arrays, strings, linked lists, stacks, queues, hash maps, trees, searching, sorting and Big-O complexity.','priority':'High'},
      {'title':'Project Discussion','detail':'Explain the problem, your role, architecture, tech stack, key challenges, decisions, testing and what you would improve. Prepare a clear PrepMate AI walkthrough.','priority':'High'},
    ],
    'HR Preparation': [
      {'title':'Tell me about yourself','detail':'Use: present education and skills → relevant project/experience → strengths → role you are targeting. Keep it natural and around 60–90 seconds.','priority':'High'},
      {'title':'Why should we hire you?','detail':'Connect 2–3 strengths to the role and support them with evidence from coursework or projects. Avoid generic claims.','priority':'High'},
      {'title':'Strengths and weakness','detail':'Choose a genuine strength with an example. For a weakness, explain the practical steps you are taking to improve it.','priority':'Medium'},
      {'title':'Describe a challenge','detail':'Use STAR: Situation, Task, Action and Result. Focus most of the answer on your own actions and learning.','priority':'High'},
      {'title':'Why this company and role?','detail':'Research the product, team and role. Explain what interests you and how your skills align with the work.','priority':'Medium'},
    ],
    'Aptitude Practice': [
      {'title':'Percentage','detail':'Q: A value increases from 80 to 100. Find the percentage increase. Answer: (20/80) × 100 = 25%.','priority':'High'},
      {'title':'Time and Work','detail':'Q: A finishes a task in 10 days and B in 15 days. Together: 1/10 + 1/15 = 1/6, so 6 days.','priority':'High'},
      {'title':'Ratio','detail':'Q: Divide ಿಟ್ಟ 600 in ratio 2:3. Total parts = 5; shares = 240 and 360.','priority':'Medium'},
      {'title':'Number series','detail':'Q: 2, 6, 12, 20, 30, ? Differences are 4, 6, 8, 10; next difference 12. Answer: 42.','priority':'High'},
      {'title':'Probability','detail':'Q: Probability of getting an even number on a fair die = 3/6 = 1/2.','priority':'Medium'},
      {'title':'Verbal ability','detail':'Practise reading comprehension, sentence correction, vocabulary, para jumbles and basic grammar daily.','priority':'Medium'},
    ],
    'Coding Practice': [
      {'title':'Two Sum · Easy','detail':'Given an array and target, return indices of two values whose sum equals target. Hint: store seen values in a hash map. Expected time: O(n).','priority':'High'},
      {'title':'Valid Parentheses · Easy','detail':'Check whether brackets are balanced. Hint: use a stack; push opening brackets and match each closing bracket.','priority':'High'},
      {'title':'Binary Search · Easy','detail':'Find a target in a sorted array. Compare with the middle element and discard half each iteration. Time: O(log n).','priority':'High'},
      {'title':'Maximum Subarray · Medium','detail':'Find the contiguous subarray with maximum sum. Hint: Kadane’s algorithm; track current sum and best sum.','priority':'Medium'},
      {'title':'Reverse a Linked List · Medium','detail':'Reverse links iteratively using previous, current and next pointers. Time: O(n), extra space O(1).','priority':'Medium'},
    ],
    'Quick Revision Notes': [
      {'title':'Big-O Cheat Sheet','detail':'Array access O(1); linear search O(n); binary search O(log n); hash lookup average O(1); merge sort O(n log n); nested loops often O(n²).','priority':'High'},
      {'title':'SQL Quick Notes','detail':'WHERE filters rows before grouping; HAVING filters groups; INNER JOIN returns matches; LEFT JOIN keeps all left rows; COUNT(*) counts rows.','priority':'High'},
      {'title':'DBMS Quick Notes','detail':'Primary key uniquely identifies a row; foreign key references another table; normalization reduces redundancy; ACID = Atomicity, Consistency, Isolation, Durability.','priority':'High'},
      {'title':'OS Quick Notes','detail':'A process has its own address space; threads share process resources. Deadlock requires mutual exclusion, hold and wait, no preemption and circular wait.','priority':'Medium'},
      {'title':'CN Quick Notes','detail':'TCP is connection-oriented and reliable; UDP is connectionless with lower overhead. DNS maps domain names to IP addresses. HTTPS secures HTTP using TLS.','priority':'Medium'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    final items = content[widget.title] ?? [];
    final done = items.where((e) => completed.contains(e['title'])).length;
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9FE),
      appBar: AppBar(title: Text(widget.title), backgroundColor: const Color(0xFFF2EEFA), foregroundColor: const Color(0xFF49316F)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: const Color(0xFFEDE6FA), borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$done of ${items.length} completed', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF49316F))),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: items.isEmpty ? 0 : done / items.length, color: const Color(0xFF8060C5), backgroundColor: Colors.white),
              const SizedBox(height: 7),
              const Text('Tick a topic after you have revised or practised it.', style: TextStyle(fontSize: 12, color: Color(0xFF65577B))),
            ]),
          ),
          const SizedBox(height: 14),
          ...items.map((item) => Card(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Color(0xFFECE6F5))),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(item['title']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF302447)))),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: item['priority'] == 'High' ? const Color(0xFFFFEEE4) : const Color(0xFFE8F1FF), borderRadius: BorderRadius.circular(20)), child: Text(item['priority']!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold))),
                ]),
                const SizedBox(height: 9),
                Text(item['detail']!, style: const TextStyle(height: 1.45, color: Color(0xFF62596E), fontSize: 13)),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: const Color(0xFF8060C5),
                  title: const Text('Mark as completed', style: TextStyle(fontSize: 12)),
                  value: completed.contains(item['title']),
                  onChanged: (v) => setState(() { if (v == true) { completed.add(item['title']!); } else { completed.remove(item['title']); } }),
                ),
              ]),
            ),
          )),
          const SizedBox(height: 12),
          const Text('Tip: explain each concept aloud and solve at least one related problem before marking it complete.', style: TextStyle(color: Color(0xFF7651B5), fontSize: 12, height: 1.4)),
        ],
      ),
    );
  }
}
