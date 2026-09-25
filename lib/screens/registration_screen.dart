import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_agri_app/utils/server_config_dialog.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../utils/custom_widgets.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  String _role = 'farmer';
  String _gender = 'male';
  String? _dob = '1995-01-01';

  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _altPhoneCtrl = TextEditingController();
  final _farmNameCtrl = TextEditingController();
  final _regNoCtrl = TextEditingController();
  final _dobCtrl = TextEditingController(text: '1995-01-01');

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _altPhoneCtrl.dispose();
    _farmNameCtrl.dispose();
    _regNoCtrl.dispose();
    _dobCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDOB() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1990),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dob = "${picked.year}-${picked.month}-${picked.day}";
        _dobCtrl.text = _dob!;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final genderOptions = ['male', 'female', 'other'];

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          final msg = (state.data is Map && state.data['message'] != null)
              ? state.data['message']
              : 'Registered successfully! Please login.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg.toString()),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, {
            'username': _usernameCtrl.text.trim(),
            'password': _passwordCtrl.text,
          });
        } else if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.error),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            /// Background image
            Image.asset(
              "assets/images/bg.jpg", // replace with your image path
              fit: BoxFit.cover,
            ),

            /// Shadow overlay
            Container(
              color: Colors.black.withValues(alpha: 0.4),
            ),

            /// Server settings button
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.settings_ethernet, color: Colors.white, size: 28),
                tooltip: 'Server Connection Settings',
                onPressed: () => ServerConfigDialog.show(context),
              ),
            ),

            /// Foreground content
            Center(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    GestureDetector(
                        onTap: (){
                          Navigator.pop(context);
                        },
                        child: Container(
                            padding: EdgeInsets.all(6),
                            margin: EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                                color: Colors.grey.shade600,
                                borderRadius: BorderRadius.circular(20)
                            ),
                            child: Icon(Icons.chevron_left, color: Colors.white,))
                    ),

                    Container(
                      margin: const EdgeInsets.all(20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          )
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            /// Role Dropdown
                            DropdownButtonFormField<String>(
                              initialValue: _role,
                              decoration: const InputDecoration(labelText: "Role"),
                              items: const [
                                DropdownMenuItem(value: "farmer", child: Text("Farmer")),
                                DropdownMenuItem(value: "customer", child: Text("Customer")),
                              ],
                              onChanged: (val) => setState(() => _role = val!),
                            ),
                            const SizedBox(height: 12),

                            /// Username & Password Row
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: _usernameCtrl,
                                    label: "Username",
                                    validator: (v) => v!.isEmpty ? "Required" : null,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: CustomTextField(
                                    controller: _passwordCtrl,
                                    label: "Password",
                                    obscureText: true,
                                    validator: (v) => v!.isEmpty ? "Required" : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            CustomTextField(
                              controller: _nameCtrl,
                              label: "Name",
                              validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                            ),
                            const SizedBox(height: 12),
                            CustomTextField(
                              controller: _addressCtrl,
                              label: "Address",
                              validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                            ),
                            const SizedBox(height: 12),

                            /// Phone & Alt Phone
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    controller: _phoneCtrl,
                                    label: "Phone No",
                                    validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: CustomTextField(
                                    controller: _altPhoneCtrl,
                                    label: "Alt Phone No",
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            /// DOB Picker
                            TextFormField(
                              controller: _dobCtrl,
                              readOnly: true,
                              onTap: _pickDOB,
                              validator: (v) => v!.isEmpty ? "DOB required" : null,
                              decoration: const InputDecoration(
                                labelText: "Date of Birth",
                                suffixIcon: Icon(Icons.calendar_today, color: Colors.green),
                              ),
                            ),
                            const SizedBox(height: 12),

                            /// Gender Chips
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Wrap(
                                spacing: 8,
                                children: genderOptions.map((g) {
                                  final selected = _gender == g;
                                  return ChoiceChip(
                                    label: Text(g),
                                    labelStyle: TextStyle(
                                      color: selected ? Colors.white : Colors.black54,
                                    ),
                                    selected: selected,
                                    selectedColor: Colors.green,
                                    onSelected: (_) {
                                      setState(() => _gender = g);
                                    },
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 12),

                            /// Farmer-specific fields
                            if (_role == "farmer") ...[
                              CustomTextField(
                                controller: _farmNameCtrl,
                                label: "Farm Name",
                                validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                              ),
                              const SizedBox(height: 12),
                              CustomTextField(
                                controller: _regNoCtrl,
                                label: "Farmer Registration No",
                                validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                              ),
                              const SizedBox(height: 12),
                            ],

                            /// Register Button
                            BlocBuilder<AuthBloc, AuthState>(
                              builder: (context, state) {
                                return CustomButton(
                                  text: "Register",
                                  isLoading: state is AuthLoading,
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      final uname = _usernameCtrl.text.trim();
                                      final rawName = _nameCtrl.text.trim();
                                      final rawAddress = _addressCtrl.text.trim();
                                      final rawPhone = _phoneCtrl.text.trim();
                                      final rawFarm = _farmNameCtrl.text.trim();
                                      final rawReg = _regNoCtrl.text.trim();

                                      final userData = {
                                        "username": uname,
                                        "password": _passwordCtrl.text.trim(),
                                        "role": _role,
                                        "name": rawName.isNotEmpty ? rawName : uname,
                                        "address": rawAddress.isNotEmpty ? rawAddress : "Farm Road",
                                        "phone_no": rawPhone.isNotEmpty ? rawPhone : "9876543210",
                                        "alt_contact_no": _altPhoneCtrl.text.trim().isNotEmpty ? _altPhoneCtrl.text.trim() : null,
                                        "gender": _gender,
                                        "dob": _dob ?? '1995-01-01',
                                        if (_role == "farmer") ...{
                                          "farm_name": rawFarm.isNotEmpty ? rawFarm : "$uname Farm",
                                          "farmer_registration_no": rawReg.isNotEmpty ? rawReg : "REG-${DateTime.now().millisecondsSinceEpoch % 100000}",
                                        }
                                      };

                                      context.read<AuthBloc>().add(RegisterEvent(userDate: userData));
                                    }
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
