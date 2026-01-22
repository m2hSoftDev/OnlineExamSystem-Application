import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class QuestionManagerScreen extends StatelessWidget {
  final String examId;
  final String examTitle;

  const QuestionManagerScreen({
    super.key,
    required this.examId,
    required this.examTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: Text(examTitle),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_suggest_outlined),
            tooltip: "Exam Settings",
            onPressed: () => _showEditExamSettings(context),
          )
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('exams').doc(examId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: CircularProgressIndicator());
          }

          final examData = snapshot.data!.data() as Map<String, dynamic>;
          final List questions = examData['questions'] ?? [];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildExamHeader(examData),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Questions (${questions.length})", 
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
                  const Icon(Icons.list_alt, color: Colors.blueGrey),
                ],
              ),
              const Divider(),
              if (questions.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 50),
                    child: Text("No questions. Tap + to add one.", style: TextStyle(color: Colors.grey)),
                  ),
                ),
              ...questions.asMap().entries.map((entry) {
                int idx = entry.key;
                Map<String, dynamic> q = Map<String, dynamic>.from(entry.value);
                return _buildQuestionCard(context, q, idx, questions);
              }),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openQuestionDialog(context),
        label: const Text("ADD QUESTION", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }

  // --- 1. TOP HEADER INFO ---
  Widget _buildExamHeader(Map<String, dynamic> data) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15), 
        side: BorderSide(color: Colors.grey.shade200)
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("DESCRIPTION", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
            const SizedBox(height: 4),
            Text(data['description'] ?? "No description provided.", style: const TextStyle(fontSize: 14)),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _headerIconInfo(Icons.timer_outlined, "${data['durationMinutes']} Mins"),
                _headerIconInfo(Icons.calendar_today_outlined, _formatDateTime(data['startDate'])),
                _headerIconInfo(Icons.event_busy_outlined, _formatDateTime(data['expiryDate'])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerIconInfo(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.deepPurple),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }

  // --- 2. QUESTION ITEM CARD ---
  Widget _buildQuestionCard(BuildContext context, Map<String, dynamic> q, int index, List allQuestions) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade100)),
      child: ListTile(
        title: Text("Q${index + 1}: ${q['question']}", style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text("Answer: ${q['options'][q['answer']]}", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (val) {
            if (val == 'edit') _openQuestionDialog(context, index: index, currentQ: q, allQuestions: allQuestions);
            if (val == 'delete') _deleteQuestion(index, allQuestions);
          },
          itemBuilder: (c) => [
            const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text("Edit")])),
            const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text("Delete", style: TextStyle(color: Colors.red))])),
          ],
        ),
      ),
    );
  }

  // --- 3. EDIT SETTINGS (WITH START/END PICKERS) ---
  void _showEditExamSettings(BuildContext context) async {
    final doc = await FirebaseFirestore.instance.collection('exams').doc(examId).get();
    final data = doc.data() as Map<String, dynamic>;

    final titleCtrl = TextEditingController(text: data['title']);
    final descCtrl = TextEditingController(text: data['description']);
    final durCtrl = TextEditingController(text: data['durationMinutes'].toString());
    
    DateTime start = DateTime.tryParse(data['startDate'] ?? "") ?? DateTime.now();
    DateTime end = DateTime.tryParse(data['expiryDate'] ?? "") ?? DateTime.now().add(const Duration(hours: 2));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (c) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Edit Exam Settings", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Exam Title", border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: descCtrl, decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: durCtrl, decoration: const InputDecoration(labelText: "Duration (Mins)", border: OutlineInputBorder()), keyboardType: TextInputType.number),
                const Divider(height: 30),
                
                _buildDateTimePicker(
                  context, "Start Date & Time", start, Colors.green, 
                  (newDate) => setModalState(() => start = newDate)
                ),
                _buildDateTimePicker(
                  context, "End Date & Time", end, Colors.red, 
                  (newDate) => setModalState(() => end = newDate)
                ),

                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 55), 
                    backgroundColor: Colors.deepPurple, 
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                  ),
                  onPressed: () {
                    if (end.isBefore(start)) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error: End date is before Start date!")));
                      return;
                    }
                    FirebaseFirestore.instance.collection('exams').doc(examId).update({
                      'title': titleCtrl.text,
                      'description': descCtrl.text,
                      'durationMinutes': durCtrl.text,
                      'startDate': start.toIso8601String(),
                      'expiryDate': end.toIso8601String(),
                    });
                    Navigator.pop(c);
                  },
                  child: const Text("UPDATE SETTINGS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimePicker(BuildContext context, String title, DateTime value, Color color, Function(DateTime) onPicked) {
    return ListTile(
      leading: Icon(Icons.access_time_filled, color: color),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      subtitle: Text(DateFormat('dd MMM, hh:mm a').format(value)),
      onTap: () async {
        DateTime? d = await showDatePicker(context: context, initialDate: value, firstDate: DateTime(2025), lastDate: DateTime(2030));
        if (d != null) {
          TimeOfDay? t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(value));
          if (t != null) onPicked(DateTime(d.year, d.month, d.day, t.hour, t.minute));
        }
      },
    );
  }

  // --- 4. QUESTION DIALOG ---
  void _openQuestionDialog(BuildContext context, {int? index, Map? currentQ, List? allQuestions}) {
    final qCtrl = TextEditingController(text: currentQ?['question'] ?? "");
    List<TextEditingController> optCtrls = List.generate(4, (i) => 
      TextEditingController(text: currentQ != null ? currentQ['options'][i] : ""));
    int correctAns = currentQ?['answer'] ?? 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (c) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(index == null ? "Add New Question" : "Edit Question", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(controller: qCtrl, maxLines: 2, decoration: const InputDecoration(labelText: "Question text", border: OutlineInputBorder())),
                const SizedBox(height: 15),
                const Align(alignment: Alignment.centerLeft, child: Text("Correct Answer Index:", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
                ...List.generate(4, (i) => Row(
                  children: [
                    Radio<int>(value: i, groupValue: correctAns, activeColor: Colors.deepPurple, onChanged: (v) => setModalState(() => correctAns = v!)),
                    Expanded(child: TextField(controller: optCtrls[i], decoration: InputDecoration(hintText: "Option ${i + 1}"))),
                  ],
                )),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 55), backgroundColor: Colors.deepPurple),
                  onPressed: () async {
                    final qData = {
                      'question': qCtrl.text,
                      'options': optCtrls.map((e) => e.text).toList(),
                      'answer': correctAns,
                    };
                    List updatedList = List.from(allQuestions ?? []);
                    if (index == null) updatedList.add(qData); else updatedList[index] = qData;
                    await FirebaseFirestore.instance.collection('exams').doc(examId).update({'questions': updatedList});
                    Navigator.pop(c);
                  },
                  child: Text(index == null ? "SAVE" : "UPDATE", style: const TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _deleteQuestion(int index, List allQuestions) async {
    List updatedList = List.from(allQuestions);
    updatedList.removeAt(index);
    await FirebaseFirestore.instance.collection('exams').doc(examId).update({'questions': updatedList});
  }

  String _formatDateTime(dynamic raw) {
    if (raw == null) return "Not set";
    try {
      return DateFormat('dd MMM, hh:mm a').format(DateTime.parse(raw.toString()));
    } catch (e) { return "Invalid Date"; }
  }
}