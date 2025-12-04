import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/report_generator.dart';

class ReportFormScreen extends StatefulWidget {
  const ReportFormScreen({super.key});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  // Text Controllers
  final _patientNameController = TextEditingController();
  final _roomNumberController = TextEditingController();
  final _dateController = TextEditingController();
  // Removed _shiftController

  // Shift Options
  String _selectedShift = '6AM to 2PM';
  final List<String> _shiftOptions = ['6AM to 2PM', '2PM to 10PM', '10PM to 6AM'];

  // Vitals Controllers
  final _bpController = TextEditingController();
  final _crController = TextEditingController();
  final _rrController = TextEditingController();
  final _tempController = TextEditingController();
  final _o2SatController = TextEditingController();

  // I&O Controllers
  final _intakeController = TextEditingController();
  final _outputController = TextEditingController();
  final _bmController = TextEditingController();

  // Other Controllers
  final _remarksController = TextEditingController();
  final _nodController = TextEditingController();

  // State variables
  String _o2Status = 'Room Air';
  final List<String> _o2Options = ['Room Air', 'O2 Support'];

  // Symptom Toggles
  bool _isVomiting = false;
  bool _isDOB = false;
  bool _isDistress = false;

  // Standard Remarks
  final List<String> _standardRemarksOptions = [
    'Encouraged to verbalize health concerns and needs',
    'Ensured patients comfort and safety',
    'Encouraged patient to call for health needs',
    'All due meds given',
    'All health needs attended',
  ];
  final Set<String> _selectedStandardRemarks = {};

  @override
  void initState() {
    super.initState();
    _initializeDefaults();
  }

  void _initializeDefaults() {
    final now = DateTime.now();
    _dateController.text = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    _remarksController.text = "Afebrile";
    setState(() {
      _isVomiting = false;
      _isDOB = false;
      _isDistress = false;
      _selectedStandardRemarks.clear();
    });
  }

  @override
  void dispose() {
    _patientNameController.dispose();
    _roomNumberController.dispose();
    _dateController.dispose();
    _bpController.dispose();
    _crController.dispose();
    _rrController.dispose();
    _tempController.dispose();
    _o2SatController.dispose();
    _intakeController.dispose();
    _outputController.dispose();
    _bmController.dispose();
    _remarksController.dispose();
    _nodController.dispose();
    super.dispose();
  }

  void _showPreview() {
    final symptoms = [
      _isVomiting ? "(+) vomiting" : "(-) vomiting",
      _isDOB ? "(+) DOB" : "(-) DOB",
      _isDistress ? "(+) Distress" : "(-) Distress",
    ].join("\n");

    List<String> remarksParts = [];
    if (_remarksController.text.isNotEmpty) {
      remarksParts.add(_remarksController.text);
    }
    remarksParts.add(symptoms);
    if (_selectedStandardRemarks.isNotEmpty) {
      remarksParts.add(_selectedStandardRemarks.map((r) => ">$r").join('\n'));
    }

    final fullRemarks = remarksParts.join('\n');

    final data = ReportData(
      patientName: _patientNameController.text,
      roomNumber: _roomNumberController.text,
      date: _dateController.text,
      shift: _selectedShift,
      bp: _bpController.text,
      cr: _crController.text,
      rr: _rrController.text,
      temp: _tempController.text,
      o2Sat: _o2SatController.text,
      o2Status: _o2Status,
      intake: _intakeController.text,
      output: _outputController.text,
      bm: _bmController.text,
      remarks: fullRemarks,
      nod: _nodController.text,
    );

    final report = ReportGenerator.generate(data);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        insetPadding: const EdgeInsets.all(16.0),
        title: const Text('Report Preview'),
        content: SingleChildScrollView(
          child: SelectableText(report),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Edit'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: report));
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Report copied to clipboard!')),
                );
              }
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        centerTitle: true,
        scrolledUnderElevation: 0,
        title: const Text('End of Shift Report'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPatientInfoSection(),
            const SizedBox(height: 24),
            _buildVitalsSection(),
            const SizedBox(height: 24),
            _buildIOSection(),
            const SizedBox(height: 24),
            _buildRemarksSection(),
            const SizedBox(height: 32),
            _buildActionButtons(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Patient Info'),
        const SizedBox(height: 8),
        TextField(
          controller: _patientNameController,
          decoration: const InputDecoration(
            labelText: 'Patient Name',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.text,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _roomNumberController,
                decoration: const InputDecoration(
                  labelText: 'Room Number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _selectedShift,
                decoration: const InputDecoration(
                  labelText: 'Shift',
                  border: OutlineInputBorder(),
                ),
                items: _shiftOptions.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedShift = newValue;
                    });
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _dateController,
          decoration: const InputDecoration(
            labelText: 'Date',
            border: OutlineInputBorder(),
            suffixIcon: Icon(Icons.calendar_today),
          ),
          keyboardType: TextInputType.datetime,
        ),
      ],
    );
  }

  Widget _buildVitalsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Vitals'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _bpController,
                decoration: const InputDecoration(
                  labelText: 'BP',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _crController,
                decoration: const InputDecoration(
                  labelText: 'CR',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _rrController,
                decoration: const InputDecoration(
                  labelText: 'RR',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _tempController,
                decoration: const InputDecoration(
                  labelText: 'Temp',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _o2SatController,
                decoration: const InputDecoration(
                  labelText: 'O2 Sat (%)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: DropdownButtonFormField<String>(
                value: _o2Status,
                decoration: const InputDecoration(
                  labelText: 'O2 Status',
                  border: OutlineInputBorder(),
                ),
                items: _o2Options.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    setState(() {
                      _o2Status = newValue;
                    });
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIOSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'I&O (8hrs)'),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _intakeController,
                decoration: const InputDecoration(
                  labelText: 'Total Intake',
                  border: OutlineInputBorder(),
                  suffixText: 'ml',
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _outputController,
                decoration: const InputDecoration(
                  labelText: 'Output',
                  border: OutlineInputBorder(),
                  suffixText: 'ml',
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _bmController,
          decoration: const InputDecoration(
            labelText: 'Bowel Movement (BM)',
            border: OutlineInputBorder(),
            suffixText: 'x',
          ),
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildRemarksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: 'Remarks & Staff'),
        const SizedBox(height: 8),
        _buildSymptomToggle("Vomiting", _isVomiting, (val) => setState(() => _isVomiting = val)),
        const SizedBox(height: 8),
        _buildSymptomToggle("DOB", _isDOB, (val) => setState(() => _isDOB = val)),
        const SizedBox(height: 8),
        _buildSymptomToggle("Distress", _isDistress, (val) => setState(() => _isDistress = val)),
        const SizedBox(height: 12),
        TextField(
          controller: _remarksController,
          decoration: const InputDecoration(
            labelText: 'Other Remarks',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        const Text(
          'Standard Interventions:',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: _standardRemarksOptions.map((remark) {
            final isSelected = _selectedStandardRemarks.contains(remark);
            return FilterChip(
              label: Text(remark),
              selected: isSelected,
              onSelected: (bool selected) {
                setState(() {
                  if (selected) {
                    _selectedStandardRemarks.add(remark);
                  } else {
                    _selectedStandardRemarks.remove(remark);
                  }
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _nodController,
          decoration: const InputDecoration(
            labelText: 'Nurse on Duty (NOD)',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildSymptomToggle(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
        ToggleButtons(
          isSelected: [!value, value],
          onPressed: (index) {
            if (index == 0) onChanged(false);
            if (index == 1) onChanged(true);
          },
          borderRadius: BorderRadius.circular(8),
          constraints: const BoxConstraints(minHeight: 36, minWidth: 60),
          children: const [
            Text('(-)'),
            Text('(+)'),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _showPreview,
        icon: const Icon(Icons.visibility),
        label: const Text(
          'Preview Report',
          style: TextStyle(fontSize: 18),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

