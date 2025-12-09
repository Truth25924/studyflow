import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../models/schedule.dart';

class EditScheduleScreen extends StatefulWidget {
  final Schedule schedule;
  const EditScheduleScreen({required this.schedule, super.key});

  @override
  State<EditScheduleScreen> createState() => _EditScheduleScreenState();
}

class _EditScheduleScreenState extends State<EditScheduleScreen> {
  late TextEditingController _titleCtrl;
  late TextEditingController _subjectCtrl;
  DateTime? _pickedTime;
  late Priority _selectedPriority;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.schedule.title);
    _subjectCtrl = TextEditingController(text: widget.schedule.subject);
    _pickedTime = widget.schedule.scheduledAt;
    _selectedPriority = widget.schedule.priority;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subjectCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _pickedTime!.hour, minute: _pickedTime!.minute),
    );

    if (time != null) {
      setState(() {
        _pickedTime = DateTime(
          now.year,
          now.month,
          now.day,
          time.hour,
          time.minute,
        );
        if (_pickedTime!.isBefore(now)) {
          _pickedTime = _pickedTime!.add(const Duration(days: 1));
        }
      });
    }
  }

  void _updateSchedule() {
    if (_titleCtrl.text.isEmpty ||
        _subjectCtrl.text.isEmpty ||
        _pickedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields and pick a time')),
      );
      return;
    }

    final updatedSchedule = Schedule(
      id: widget.schedule.id,
      title: _titleCtrl.text.trim(),
      subject: _subjectCtrl.text.trim(),
      scheduledAt: _pickedTime!,
      priority: _selectedPriority,
    );

    context.read<ScheduleProvider>().updateSchedule(updatedSchedule);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Schedule'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.title),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _subjectCtrl,
              decoration: InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.book),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Priority>(
              initialValue: _selectedPriority,
              decoration: InputDecoration(
                labelText: 'Priority',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: Priority.values.map((p) {
                Color textColor;
                switch (p) {
                  case Priority.low:
                    textColor = Colors.green;
                    break;
                  case Priority.medium:
                    textColor = Colors.orange;
                    break;
                  case Priority.high:
                    textColor = Colors.red;
                    break;
                }
                return DropdownMenuItem(
                  value: p,
                  child: Text(p.name.toUpperCase(), style: TextStyle(color: textColor)),
                );
              }).toList(),
              onChanged: (p) => setState(() => _selectedPriority = p!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _pickedTime == null
                        ? 'No time selected'
                        : 'At ${_pickedTime!.hour.toString().padLeft(2, '0')}:${_pickedTime!.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
                FilledButton(
                  onPressed: _pickTime,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text('Pick Time'),
                ),
              ],
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _updateSchedule,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Update Schedule', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}