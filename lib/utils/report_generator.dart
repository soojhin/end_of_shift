class ReportData {
  final String patientName;
  final String roomNumber;
  final String date;
  final String shift;
  final String bp;
  final String cr;
  final String rr;
  final String temp;
  final String o2Sat;
  final String o2Status;
  final String intake;
  final String output;
  final String bm;
  final String remarks;
  final String nod;

  ReportData({
    required this.patientName,
    required this.roomNumber,
    required this.date,
    required this.shift,
    required this.bp,
    required this.cr,
    required this.rr,
    required this.temp,
    required this.o2Sat,
    required this.o2Status,
    required this.intake,
    required this.output,
    required this.bm,
    required this.remarks,
    required this.nod,
  });
}

class ReportGenerator {
  static String generate(ReportData data) {
    return '''
Good day Doctors! Here's the end of shift report for:

Patient: ${data.patientName}
Rm: ${data.roomNumber}
Date: ${data.date}
Shift: ${data.shift}

Latest VS as follows:
BP: ${data.bp}
CR: ${data.cr}
RR: ${data.rr}
Temp: ${data.temp}
O2sat: ${data.o2Sat}% @${data.o2Status}

8hrs I&O
Total Intake: ${data.intake}ml
Output: ${data.output}ml
BM: ${data.bm}x

*Remarks
${data.remarks}

Thank you for entrusting your patient to 8th floor, God Bless po!

ACEMCP

NOD ${data.nod}
''';
  }
}

