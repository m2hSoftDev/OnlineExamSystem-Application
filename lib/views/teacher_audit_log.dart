import 'package:flutter/material.dart';

class TeacherAuditLogScreen extends StatelessWidget {
  final Map<String, dynamic> resultData;

  const TeacherAuditLogScreen({super.key, required this.resultData});

  @override
  Widget build(BuildContext context) {
    List logs = resultData['cheatLog'] ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text("Student Audit Log")),
      body: Column(
        children: [
          _buildSummaryHeader(),
          const Divider(),
          Expanded(
            child: logs.isEmpty 
              ? const Center(child: Text("No cheating incidents recorded."))
              : ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    var log = logs[index];
                    return ListTile(
                      leading: CircleAvatar(child: Text("${index + 1}")),
                      title: Text("Left app for ${log['secondsAway']} seconds"),
                      subtitle: Text("Occurred at: ${log['at'].toString().substring(11, 19)}"),
                      trailing: Text("-${(log['penaltyApplied'] * 100).toInt()}%", 
                        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem("Total Score", "${resultData['score']}"),
          _statItem("Strikes", "${resultData['cheats']}"),
          _statItem("Status", resultData['disqualified'] ? "DISQUALIFIED" : "CLEAN", color: resultData['disqualified'] ? Colors.red : Colors.green),
        ],
      ),
    );
  }

  Widget _statItem(String label, String val, {Color color = Colors.black}) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        Text(val, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}