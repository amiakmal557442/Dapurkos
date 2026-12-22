import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitFormPage extends StatefulWidget {
  const HabitFormPage({
    super.key,
    this.existingHabit,
    this.template,
  });

  final Habit? existingHabit;
  final HabitTemplate? template;

  @override
  State<HabitFormPage> createState() => _HabitFormPageState();
}

class _HabitFormPageState extends State<HabitFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _targetCountController;
  late final TextEditingController _unitController;

  late HabitCategory _category;
  late int _targetPerWeek;
  late String _reminderTime;
  late String _iconKey;
  late int _colorValue;

  bool get _isEditing => widget.existingHabit != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingHabit;
    final tpl = widget.template;

    _titleController = TextEditingController(
      text: existing?.title ?? tpl?.title ?? '',
    );
    _descriptionController = TextEditingController(
      text: existing?.description ?? tpl?.description ?? '',
    );
    _targetCountController = TextEditingController(
      text: '${existing?.targetCount ?? tpl?.targetCount ?? 30}',
    );
    _unitController = TextEditingController(
      text: existing?.unit ?? tpl?.unit ?? 'menit',
    );
    _category = existing?.category ?? tpl?.category ?? HabitCategory.study;
    _targetPerWeek = existing?.targetPerWeek ?? tpl?.targetPerWeek ?? 5;
    _reminderTime = existing?.reminderTime ?? tpl?.reminderTime ?? '07:00';
    _iconKey = existing?.iconKey ?? tpl?.iconKey ?? 'book';
    _colorValue = existing?.colorValue ?? tpl?.colorValue ?? habitColorOptions.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _targetCountController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  Future<void> _pickReminderTime() async {
    final parts = _reminderTime.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 7,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked == null) return;
    setState(() {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      _reminderTime = '$hh:$mm';
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final habit = Habit(
      id: widget.existingHabit?.id ??
          'h_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _category,
      targetCount: int.parse(_targetCountController.text.trim()),
      unit: _unitController.text.trim(),
      targetPerWeek: _targetPerWeek,
      reminderTime: _reminderTime,
      iconKey: _iconKey,
      colorValue: _colorValue,
    );

    Navigator.pop(context, habit);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Kebiasaan' : 'Kebiasaan Baru'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              // Live preview card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Color(_colorValue).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Color(_colorValue).withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Color(_colorValue),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        habitIconFromKey(_iconKey),
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _titleController.text.trim().isEmpty
                                ? 'Pratinjau Kebiasaan'
                                : _titleController.text.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '${_targetPerWeek}x/minggu • Pengingat $_reminderTime',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              TextFormField(
                controller: _titleController,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Nama Kebiasaan',
                  hintText: 'Contoh: Olahraga Pagi',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Nama kebiasaan wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (opsional)',
                  hintText: 'Catatan singkat atau motivasi kebiasaan ini',
                ),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _targetCountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Target Harian',
                      ),
                      validator: (v) {
                        final num = int.tryParse(v?.trim() ?? '');
                        if (num == null || num <= 0) {
                          return 'Harus > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _unitController,
                      decoration: const InputDecoration(
                        labelText: 'Satuan',
                        hintText: 'menit / ml / kali',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Wajib diisi';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Text(
                'Kategori',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: HabitCategory.values.map((cat) {
                  final selected = cat == _category;
                  return ChoiceChip(
                    label: Text(cat.label),
                    selected: selected,
                    onSelected: (_) => setState(() => _category = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  Text(
                    'Target per Minggu',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$_targetPerWeek hari / minggu',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                min: 1,
                max: 7,
                divisions: 6,
                value: _targetPerWeek.toDouble(),
                onChanged: (v) => setState(() => _targetPerWeek = v.round()),
              ),
              const SizedBox(height: 8),

              // Reminder Time Picker
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    'Jam Pengingat',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: Text(
                    _reminderTime,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppColors.primary,
                    ),
                  ),
                  onTap: _pickReminderTime,
                ),
              ),
              const SizedBox(height: 18),

              Text(
                'Pilih Ikon',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: habitIconOptions.entries.map((entry) {
                  final selected = entry.key == _iconKey;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _iconKey = entry.key),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: selected
                            ? Color(_colorValue)
                            : (isDark
                                ? AppColors.surfaceDark
                                : Colors.white),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? Color(_colorValue)
                              : (isDark
                                  ? AppColors.borderDark
                                  : AppColors.borderLight),
                        ),
                      ),
                      child: Icon(
                        entry.value,
                        size: 20,
                        color: selected ? Colors.white : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              Text(
                'Pilih Warna',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                children: habitColorOptions.map((c) {
                  final selected = c == _colorValue;
                  return GestureDetector(
                    onTap: () => setState(() => _colorValue = c),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(
                                color: isDark ? Colors.white : Colors.black87,
                                width: 3,
                              )
                            : null,
                      ),
                      child: selected
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 26),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(
                    _isEditing ? 'Simpan Perubahan' : 'Tambahkan Kebiasaan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
