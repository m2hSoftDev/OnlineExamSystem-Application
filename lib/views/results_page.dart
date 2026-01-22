import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key});

  // PDF Generation Function
  Future<void> _generatePdf(List<QueryDocumentSnapshot> docs) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(level: 0, text: 'Exam Results Report'),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: ['Student Email', 'Exam Title', 'Score', 'Date'],
                data: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return [
                    (data['studentEmail'] ?? 'N/A').toString(),
                    (data['examTitle'] ?? 'N/A').toString(),
                    '${data['score'] ?? 0} / ${data['totalQuestions'] ?? 0}',
                    data['timestamp'] != null
                        ? (data['timestamp'] as Timestamp).toDate().toString().split(' ')[0]
                        : 'N/A',
                  ];
                }).toList(),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Scores"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('results')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No results found."));
          }

          final results = snapshot.data!.docs;

          return Column(
            children: [
              // PDF Action Bar
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.deepPurple.withOpacity(0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${results.length} Attempts Found", 
                         style: const TextStyle(fontWeight: FontWeight.bold)),
                    ElevatedButton.icon(
                      onPressed: () => _generatePdf(results),
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text("Download PDF"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    var data = results[index].data() as Map<String, dynamic>;
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: const Icon(Icons.person, color: Colors.deepPurple),
                        title: Text(data['studentEmail'] ?? 'Unknown Student'),
                        subtitle: Text("Exam: ${data['examTitle']}"),
                        trailing: Text(
                          "${data['score'] ?? 0} / ${data['totalQuestions'] ?? 0}",
                          style: const TextStyle(
                            fontSize: 18, 
                            fontWeight: FontWeight.bold, 
                            color: Colors.green
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}