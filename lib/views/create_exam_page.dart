// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';

// class CreateExamPage extends StatefulWidget {
//   const CreateExamPage({super.key});

//   @override
//   State<CreateExamPage> createState() => _CreateExamPageState();
// }

// class _CreateExamPageState extends State<CreateExamPage> {
//   final _titleController = TextEditingController();
//   final _descController = TextEditingController();
//   final _durationController = TextEditingController();
  
//   DateTime? _selectedStartDate; // When the countdown ends and "START" appears
//   DateTime? _selectedDeadline;  // When the exam becomes "EXPIRED"

//   // Initial question structure
//   List<Map<String, dynamic>> questions = [
//     {'question': '', 'options': ['', '', '', ''], 'answer': 0}
//   ];

//   /// Handles the saving of the exam to Firestore
//   Future<void> _saveExam() async {
//     // 1. Validation
//     if (_titleController.text.isEmpty ||
//         _selectedStartDate == null ||
//         _selectedDeadline == null ||
//         _durationController.text.isEmpty) {
//       _showSnackBar("Please fill all fields and set both dates", Colors.orange);
//       return;
//     }

//     if (_selectedStartDate!.isAfter(_selectedDeadline!)) {
//       _showSnackBar("Start date must be before the deadline!", Colors.red);
//       return;
//     }

//     // 2. Show Progress Loader
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => const Center(child: CircularProgressIndicator()),
//     );

//     try {
//       // 3. Save to Firestore
//       // Using .toIso8601String() ensures your Java backend SimpleDateFormat parses it correctly
//       await FirebaseFirestore.instance.collection('exams').add({
//         'title': _titleController.text.trim(),
//         'description': _descController.text.trim(),
//         'durationMinutes': _durationController.text.trim(),
//         'startDate': _selectedStartDate!.toIso8601String(), 
//         'expiryDate': _selectedDeadline!.toIso8601String(), 
//         'createdAt': FieldValue.serverTimestamp(),
//         'questions': questions, 
//       });

//       if (mounted) {
//         Navigator.pop(context); // Close loader
//         _showSnackBar("Exam Scheduled Successfully!", Colors.green);
//         Navigator.pop(context); // Go back to previous screen
//       }
//     } catch (e) {
//       if (mounted) Navigator.pop(context);
//       _showSnackBar("Error: $e", Colors.red);
//     }
//   }

//   void _showSnackBar(String message, Color color) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text(message), backgroundColor: color),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FD),
//       appBar: AppBar(
//         title: const Text("Schedule New Exam", style: TextStyle(fontWeight: FontWeight.bold)),
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildSectionTitle("Basic Information"),
//             _buildTextField(_titleController, "Exam Title", Icons.title),
//             _buildTextField(_descController, "Description", Icons.description),
//             _buildTextField(_durationController, "Duration (Minutes)", Icons.timer, isNumber: true),
            
//             const SizedBox(height: 20),
//             _buildSectionTitle("Scheduling"),
            
//             // Start Date Picker
//             _buildDateTile(
//               label: "Start Time",
//               dateTime: _selectedStartDate,
//               icon: Icons.play_circle_fill,
//               color: Colors.green,
//               onTap: () => _pickDateTime(isStart: true),
//             ),
//             const SizedBox(height: 10),
            
//             // Deadline Picker
//             _buildDateTile(
//               label: "Deadline",
//               dateTime: _selectedDeadline,
//               icon: Icons.event_busy,
//               color: Colors.redAccent,
//               onTap: () => _pickDateTime(isStart: false),
//             ),

//             const Divider(height: 40, thickness: 1),
//             _buildSectionTitle("Questions"),

//             // Dynamic Questions List
//             ListView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: questions.length,
//               itemBuilder: (context, qIndex) => _buildQuestionCard(qIndex),
//             ),

//             const SizedBox(height: 10),
//             Center(
//               child: TextButton.icon(
//                 onPressed: () => setState(() => questions.add({'question': '', 'options': ['', '', '', ''], 'answer': 0})),
//                 icon: const Icon(Icons.add_circle_outline),
//                 label: const Text("Add Question"),
//               ),
//             ),

//             const SizedBox(height: 30),
//             SizedBox(
//               width: double.infinity,
//               height: 55,
//               child: ElevatedButton(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF8A6ABF),
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                 ),
//                 onPressed: _saveExam,
//                 child: const Text("SAVE & PUBLISH EXAM", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//               ),
//             ),
//             const SizedBox(height: 50),
//           ],
//         ),
//       ),
//     );
//   }

//   // --- UI HELPER COMPONENTS ---

//   Widget _buildSectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
//     );
//   }

//   Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12.0),
//       child: TextField(
//         controller: controller,
//         keyboardType: isNumber ? TextInputType.number : TextInputType.text,
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: Icon(icon, size: 20),
//           filled: true,
//           fillColor: Colors.white,
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
//         ),
//       ),
//     );
//   }

//   Widget _buildDateTile({required String label, DateTime? dateTime, required IconData icon, required Color color, required VoidCallback onTap}) {
//     return ListTile(
//       onTap: onTap,
//       tileColor: color.withOpacity(0.05),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(10),
//         side: BorderSide(color: color.withOpacity(0.2)),
//       ),
//       leading: Icon(icon, color: color),
//       title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
//       subtitle: Text(
//         dateTime == null ? "Not Set" : DateFormat('dd MMM yyyy, HH:mm').format(dateTime),
//         style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 15),
//       ),
//       trailing: const Icon(Icons.arrow_drop_down),
//     );
//   }

//   Widget _buildQuestionCard(int qIndex) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 CircleAvatar(radius: 12, backgroundColor: Colors.blueGrey, child: Text("${qIndex+1}", style: const TextStyle(color: Colors.white, fontSize: 12))),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: TextField(
//                     onChanged: (val) => questions[qIndex]['question'] = val,
//                     decoration: const InputDecoration(hintText: "Enter Question Text", border: InputBorder.none),
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
//                   onPressed: () => setState(() => questions.removeAt(qIndex)),
//                 )
//               ],
//             ),
//             const Divider(),
//             ...List.generate(4, (oIndex) => TextField(
//               onChanged: (val) => questions[qIndex]['options'][oIndex] = val,
//               decoration: InputDecoration(
//                 prefixText: "${oIndex + 1}. ",
//                 hintText: "Option ${oIndex + 1}",
//                 isDense: true,
//               ),
//             )),
//             const SizedBox(height: 15),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text("Correct Index:"),
//                 DropdownButton<int>(
//                   value: questions[qIndex]['answer'],
//                   items: List.generate(4, (i) => DropdownMenuItem(value: i, child: Text("Option ${i + 1}"))),
//                   onChanged: (val) => setState(() => questions[qIndex]['answer'] = val),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _pickDateTime({required bool isStart}) async {
//     DateTime? d = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime.now(),
//       lastDate: DateTime(2030),
//     );
//     if (d != null) {
//       TimeOfDay? t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
//       if (t != null) {
//         setState(() {
//           final selected = DateTime(d.year, d.month, d.day, t.hour, t.minute);
//           if (isStart) {
//             _selectedStartDate = selected;
//           } else {
//             _selectedDeadline = selected;
//           }
//         });
//       }
//     }
//   }
// }
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CreateExamPage extends StatefulWidget {
  const CreateExamPage({super.key});

  @override
  State<CreateExamPage> createState() => _CreateExamPageState();
}

class _CreateExamPageState extends State<CreateExamPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _durationController = TextEditingController();
  
  DateTime? _selectedStartDate; 
  DateTime? _selectedDeadline;  

  List<Map<String, dynamic>> questions = [
    {'question': '', 'options': ['', '', '', ''], 'answer': 0}
  ];

  Future<void> _saveExam() async {
    final user = FirebaseAuth.instance.currentUser;

    if (_titleController.text.isEmpty ||
        _selectedStartDate == null ||
        _selectedDeadline == null ||
        _durationController.text.isEmpty) {
      _showSnackBar("Please fill all fields", Colors.orange.shade800);
      return;
    }

    if (_selectedDeadline!.isBefore(_selectedStartDate!)) {
      _showSnackBar("Deadline cannot be before Start Time", Colors.red);
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.indigo)),
    );

    try {
      await FirebaseFirestore.instance.collection('exams').add({
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'durationMinutes': int.parse(_durationController.text.trim()),
        'startDate': _selectedStartDate!.toIso8601String(), 
        'expiryDate': _selectedDeadline!.toIso8601String(), 
        'createdAt': FieldValue.serverTimestamp(),
        'creatorEmail': user?.email,
        'status': 'active', // Default status
        'questions': questions, 
      });

      if (mounted) {
        Navigator.pop(context); // Close loading
        _showSnackBar("Exam Published Successfully!", Colors.green.shade700);
        Navigator.pop(context); // Go back to Dashboard
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showSnackBar("Error: $e", Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color, behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      appBar: AppBar(
        title: const Text("Create New Exam", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("BASIC INFORMATION", Icons.info_outline_rounded),
            _buildTextField(_titleController, "Exam Title (e.g., Midterm 2024)", Icons.title_rounded),
            _buildTextField(_descController, "Description", Icons.description_outlined),
            _buildTextField(_durationController, "Duration (Minutes)", Icons.timer_outlined, isNumber: true),
            
            const SizedBox(height: 30),
            _buildSectionHeader("AVAILABILITY WINDOW", Icons.calendar_today_rounded),
            Row(
              children: [
                Expanded(
                  child: _buildDateTile(
                    label: "START TIME",
                    dateTime: _selectedStartDate,
                    icon: Icons.play_circle_outline_rounded,
                    color: Colors.indigo.shade600,
                    onTap: () => _pickDateTime(isStart: true),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildDateTile(
                    label: "DEADLINE",
                    dateTime: _selectedDeadline,
                    icon: Icons.highlight_off_rounded,
                    color: Colors.red.shade400,
                    onTap: () => _pickDateTime(isStart: false),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 35),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionHeader("QUESTIONNAIRE", Icons.quiz_outlined),
                Chip(
                  label: Text("${questions.length} Qs", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  backgroundColor: Colors.indigo.shade800,
                ),
              ],
            ),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: questions.length,
              itemBuilder: (context, qIndex) => _buildQuestionCard(qIndex),
            ),

            const SizedBox(height: 15),
            Center(
              child: TextButton.icon(
                onPressed: () => setState(() => questions.add({'question': '', 'options': ['', '', '', ''], 'answer': 0})),
                icon: const Icon(Icons.add_circle_outline),
                label: const Text("ADD NEW QUESTION", style: TextStyle(fontWeight: FontWeight.bold)),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.indigo.shade800,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                ),
              ),
            ),

            const SizedBox(height: 40),
            _buildPublishButton(),
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15, left: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.amber.shade700),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.indigo.shade900, letterSpacing: 1.5)),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          prefixIcon: Icon(icon, color: Colors.indigo.shade300, size: 22),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
    );
  }

  Widget _buildDateTile({required String label, DateTime? dateTime, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: dateTime == null ? Colors.transparent : color.withOpacity(0.2)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    dateTime == null ? "Select Date" : DateFormat('dd MMM, HH:mm').format(dateTime),
                    style: TextStyle(fontWeight: FontWeight.bold, color: dateTime == null ? Colors.grey.shade400 : Colors.indigo.shade900, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(int qIndex) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.indigo.shade800, 
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24))
            ),
            child: Row(
              children: [
                Text("QUESTION ${qIndex + 1}", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
                const Spacer(),
                if (questions.length > 1)
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.white70, size: 20), 
                    onPressed: () => setState(() => questions.removeAt(qIndex))
                  )
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => questions[qIndex]['question'] = val,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    hintText: "What is the capital of...", 
                    hintStyle: TextStyle(color: Colors.grey.shade300), 
                    border: InputBorder.none
                  ),
                  maxLines: 2,
                ),
                const Divider(height: 30),
                ...List.generate(4, (oIndex) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: const Color(0xFFF8F9FD), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.indigo.withOpacity(0.05))),
                  child: TextField(
                    onChanged: (val) => questions[qIndex]['options'][oIndex] = val,
                    decoration: InputDecoration(
                      prefixText: "${String.fromCharCode(65 + oIndex)}.  ",
                      prefixStyle: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo.shade800),
                      hintText: "Option ${oIndex + 1}",
                      hintStyle: const TextStyle(fontSize: 14),
                      border: InputBorder.none,
                    ),
                  ),
                )),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50, 
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.green.shade100)
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, color: Colors.green, size: 18),
                      const SizedBox(width: 10),
                      const Text("Correct Answer", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13)),
                      const Spacer(),
                      DropdownButton<int>(
                        value: questions[qIndex]['answer'],
                        underline: const SizedBox(),
                        icon: const Icon(Icons.arrow_drop_down_circle_outlined, color: Colors.green),
                        items: List.generate(4, (i) => DropdownMenuItem(value: i, child: Text("Option ${String.fromCharCode(65 + i)}", style: const TextStyle(fontWeight: FontWeight.bold)))),
                        onChanged: (val) => setState(() => questions[qIndex]['answer'] = val),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPublishButton() {
    return Container(
      width: double.infinity,
      height: 65,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.indigo.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.indigo.shade800,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: _saveExam,
        child: const Text("PUBLISH TO PORTAL", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
      ),
    );
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    DateTime? d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: ColorScheme.light(primary: Colors.indigo.shade800, onPrimary: Colors.white, surface: Colors.white, onSurface: Colors.indigo.shade900),
          dialogBackgroundColor: Colors.white,
        ), 
        child: child!
      ),
    );
    if (d != null) {
      TimeOfDay? t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
      if (t != null) {
        setState(() {
          final selected = DateTime(d.year, d.month, d.day, t.hour, t.minute);
          if (isStart) {
            _selectedStartDate = selected;
          } else {
            _selectedDeadline = selected;
          }
        });
      }
    }
  }
}