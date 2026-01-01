import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Анкета',
      theme: ThemeData(useMaterial3: true),
      home: const QuestionnaireScreen(),
    );
  }
}

enum Gender { male, female }

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final _lastNameCtrl = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _middleNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  int _age = 18; // Slider + Stepper synced
  Gender _gender = Gender.male; // Radio (only one)
  bool _agree = false; // Switch

  @override
  void dispose() {
    _lastNameCtrl.dispose();
    _firstNameCtrl.dispose();
    _middleNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  bool get _isPhoneValid => _phoneCtrl.text.length == 11;

  void _submit() {
    final data = {
      "Фамилия": _lastNameCtrl.text,
      "Имя": _firstNameCtrl.text,
      "Отчество": _middleNameCtrl.text,
      "Возраст": _age,
      "Телефон": _phoneCtrl.text,
      "Пол": _gender == Gender.male ? "Мужской" : "Женский",
      "Согласие": _agree,
    };

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Отправлено"),
        content: Text(data.entries.map((e) => "${e.key}: ${e.value}").join("\n")),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  Widget _title(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          t,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final phoneColor = _isPhoneValid ? Colors.green : Colors.red;

    return Scaffold(
      appBar: AppBar(title: const Text("Анкета")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _title("Фамилия"),
              TextField(
                controller: _lastNameCtrl,
                decoration: const InputDecoration(
                  hintText: "Введите фамилию",
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),

              _title("Имя"),
              TextField(
                controller: _firstNameCtrl,
                decoration: const InputDecoration(
                  hintText: "Введите имя",
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),

              _title("Отчество"),
              TextField(
                controller: _middleNameCtrl,
                decoration: const InputDecoration(
                  hintText: "Введите отчество",
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 20),_title("Возраст (Slider + Stepper)"),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _age.toDouble(),
                      min: 1,
                      max: 100,
                      divisions: 99,
                      label: _age.toString(),
                      onChanged: (v) => setState(() => _age = v.round()),
                    ),
                  ),
                  SizedBox(
                    width: 70,
                    child: Text(
                      "$_age",
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Text("Stepper: "),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _age > 1 ? () => setState(() => _age--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text("$_age", style: const TextStyle(fontSize: 16)),
                  IconButton(
                    onPressed: _age < 100 ? () => setState(() => _age++) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _title("Номер телефона"),
              TextField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(11),
                ],
                style: TextStyle(color: phoneColor, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: "Введите номер (11 цифр)",
                  border: const OutlineInputBorder(),
                  helperText: "Длина: ${_phoneCtrl.text.length}/11",
                  helperStyle: const TextStyle(color: Colors.grey),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 20),

              _title("Пол"),
              RadioListTile<Gender>(
                title: const Text("Мужской"),
                value: Gender.male,
                groupValue: _gender,
                onChanged: (v) => setState(() => _gender = v!),
              ),
              RadioListTile<Gender>(
                title: const Text("Женский"),
                value: Gender.female,
                groupValue: _gender,
                onChanged: (v) => setState(() => _gender = v!),
              ),
              const SizedBox(height: 10),

              _title("Согласие с условиями"),
              SwitchListTile(
                title: const Text("Я согласен(на) с условиями"),
                value: _agree,
                onChanged: (v) => setState(() => _agree = v),
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _agree ? _submit : null, // active only when switch ON
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text("Отправить"),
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