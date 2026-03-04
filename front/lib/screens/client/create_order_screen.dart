import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/service_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/service_model.dart';
import '../../config/app_localizations.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  _CreateOrderScreenState createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _globalFormKey = GlobalKey<FormState>(); 
  final _locationController = TextEditingController();
  final _commentController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  Service? _selectedService;

  Future<void> _createOrder() async {
    if (!_globalFormKey.currentState!.validate()) return;
    if (_selectedService == null) return;

    setState(() => _isLoading = true);

    try {
      await context.read<OrderProvider>().createOrder({
        'serviceId': _selectedService!.id,
        'service': _selectedService!.name,
        'location': _locationController.text,
        'price': _selectedService!.price,
        'date': _selectedDate.toIso8601String(),
        'comment': _commentController.text,
      });

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: const Color(0xFF1C1917)),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF1C1917),
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: Color(0xFF1C1917),
          ),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      if (time != null) {
        setState(() {
          _selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadServices());
  }

  Future<void> _loadServices() async {
    final authProvider = context.read<AuthProvider>();
    final serviceProvider = context.read<ServiceProvider>();
    try {
      await serviceProvider.fetchServices(authProvider.token!);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading services: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Color(0xFF1C1917)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.translate('new_session'),
          style: theme.textTheme.titleSmall?.copyWith(letterSpacing: 2, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _globalFormKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.translate('choose_service').toUpperCase(),
                style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Consumer<ServiceProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) return const LinearProgressIndicator();
                  return DropdownButtonFormField<Service>(
                    value: _selectedService,
                    decoration: const InputDecoration(hintText: 'Select...'),
                    items: provider.services.map((s) => DropdownMenuItem(
                      value: s,
                      child: Text('${s.name} (${s.price.toStringAsFixed(0)} ₸)'),
                    )).toList(),
                    onChanged: (v) => setState(() => _selectedService = v),
                    validator: (v) => v == null ? 'Selection required' : null,
                  );
                },
              ),
              const SizedBox(height: 32),
              
              Text(
                l10n.translate('location'),
                style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(hintText: 'e.g. Central Park'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 32),

              Text(
                l10n.translate('date_time'),
                style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(suffixIcon: Icon(Icons.calendar_today_outlined, size: 18)),
                  child: Text(DateFormat('dd MMMM y, HH:mm').format(_selectedDate)),
                ),
              ),
              const SizedBox(height: 32),

              Text(
                l10n.translate('comment'),
                style: const TextStyle(fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _commentController,
                decoration: const InputDecoration(hintText: 'Any special requests...'),
                maxLines: 4,
              ),
              const SizedBox(height: 64),

              _isLoading
                ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _createOrder,
                      child: Text(l10n.translate('create')),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
