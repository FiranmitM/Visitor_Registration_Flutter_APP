import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../services/app_state.dart';
import '../widgets/widgets.dart';

class RegisterCustomerScreen extends StatefulWidget {
  const RegisterCustomerScreen({super.key});

  @override
  State<RegisterCustomerScreen> createState() => _RegisterCustomerScreenState();
}

class _RegisterCustomerScreenState extends State<RegisterCustomerScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _birthPlaceCtrl = TextEditingController();
  final _idNumberCtrl = TextEditingController();
  String _idType = 'Kebele ID';
  String _orgType = 'Hotel';
  String _stayDuration = 'Daily';
  String _governmentRegion = 'Addis Ababa';
  final _originCountryCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _birthPlaceCtrl.dispose();
    _idNumberCtrl.dispose();
    _originCountryCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_nameCtrl.text.trim().isEmpty || _idNumberCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill required fields'), backgroundColor: Colors.red));
      return;
    }
    setState(() => _loading = true);
    try {
      final state = Provider.of<AppState>(context, listen: false);
      await state.api.registerCustomer({
        'fullName': _nameCtrl.text.trim(),
        'phoneNumber': _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        'birthPlace': _birthPlaceCtrl.text.trim(),
        'idType': _idType,
        'idNumber': _idNumberCtrl.text.trim(),
        'orgType': _orgType,
        if (_orgType == 'Hotel') ...{
          'stayDuration': _stayDuration,
        },
        if (_orgType == 'Governmental') ...{
          'governmentRegion': _governmentRegion,
        },
        if (_orgType == 'External Country') ...{
          'originCountry': _originCountryCtrl.text.trim(),
        },
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Customer registered successfully!'), backgroundColor: Colors.green));
        state.refresh();
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF07131D), AppColors.deepNavy],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back, color: Colors.white70),
                    ),
                    const SizedBox(width: 12),
                    const Text('Register Customer', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 24),
                InputField(label: 'Full Name *', controller: _nameCtrl),
                const SizedBox(height: 16),
                InputField(label: 'Phone Number', controller: _phoneCtrl, keyboardType: TextInputType.phone),
                const SizedBox(height: 16),
                InputField(label: 'Birth Place', controller: _birthPlaceCtrl),
                const SizedBox(height: 16),
                SelectField(
                  label: 'ID Type',
                  value: _idType,
                  options: IDTypes.options,
                  onChanged: (v) => setState(() => _idType = v),
                ),
                const SizedBox(height: 16),
                InputField(label: 'ID Number *', controller: _idNumberCtrl),
                const SizedBox(height: 16),
                SelectField(
                  label: 'Customer Type',
                  value: _orgType,
                  options: CustomerTypes.options,
                  onChanged: (v) => setState(() => _orgType = v),
                ),
                if (_orgType == 'Hotel') ...[
                  const SizedBox(height: 16),
                  SelectField(
                    label: 'Stay Duration',
                    value: _stayDuration,
                    options: HotelDurations.options,
                    onChanged: (v) => setState(() => _stayDuration = v),
                  ),
                ],
                if (_orgType == 'Governmental') ...[
                  const SizedBox(height: 16),
                  SelectField(
                    label: 'Region',
                    value: _governmentRegion,
                    options: GovernmentRegions.options,
                    onChanged: (v) => setState(() => _governmentRegion = v),
                  ),
                ],
                if (_orgType == 'External Country') ...[
                  const SizedBox(height: 16),
                  InputField(label: 'Origin Country', controller: _originCountryCtrl),
                ],
                const SizedBox(height: 32),
                GradientButton(
                  label: _loading ? 'Registering...' : 'Register Customer',
                  icon: Icons.person_add,
                  onPressed: _loading ? null : _register,
                  disabled: _loading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
