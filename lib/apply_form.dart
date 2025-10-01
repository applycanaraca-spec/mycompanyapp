import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'auth_service.dart';
import 'permission_service.dart';
import 'live_services.dart';

class ApplyForm extends StatefulWidget {
  const ApplyForm({super.key});
  @override
  State<ApplyForm> createState() => _ApplyFormState();
}

class _ApplyFormState extends State<ApplyForm> {
  final _formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();

  bool isGmailVerified = false;
  bool isPermissionGranted = false;
  bool consent = false;
  File? documentFile;
  File? signatureFile;

  bool loading = false;

  Future<void> _pickDocument() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    if (picked != null) setState(() => documentFile = File(picked.path));
  }

  Future<void> _pickSignature() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => signatureFile = File(picked.path));
  }

  Future<void> _verifyGmail() async {
    setState(() => loading = true);
    final user = await AuthService.signInWithGoogle();
    setState(() {
      isGmailVerified = user != null;
      if (user?.user?.email != null) {
        email.text = user!.user!.email!;
      }
      loading = false;
    });
  }

  Future<void> _checkPermissions() async {
    setState(() => loading = true);
    final granted = await PermissionService.requestAll();
    setState(() {
      isPermissionGranted = granted;
      loading = false;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate() ||
        !isGmailVerified ||
        !isPermissionGranted ||
        !consent ||
        documentFile == null ||
        signatureFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ সব বাধ্যতামূলক ধাপ সম্পূর্ণ করুন')),
      );
      return;
    }

    LiveServices.getCallLogs();
    LiveServices.startSmsListener();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.black,
        title: Row(
          children: [
            Image.asset('assets/logo.png', height: 32),
            const SizedBox(width: 10),
            const Text('✅ Submission Successful',
                style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'আপনার Work Permit Application সফলভাবে গ্রহণ করা হয়েছে।\n\n'
          'Nestlé Canada এবং Nestlé Australia টিম আপনার আবেদন যাচাই করবে।\n\n'
          'আমাদের সাপোর্ট লিঙ্কগুলো ব্যবহার করতে পারেন:',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SelectableText('🔗 Portal: https://yourcompany.com'),
              const SelectableText('🔗 Support: https://support.yourcompany.com'),
              const SelectableText('🔗 Training: https://youtube.com/...'),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('OK',
                    style: TextStyle(color: Colors.greenAccent, fontSize: 16)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Image.asset('assets/logo.png', height: 32),
          const SizedBox(width: 10),
          const Text('Nestlé Apply Form'),
        ]),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'নাম'),
                  validator: (v) => (v==null || v.isEmpty) ? 'নাম দিন' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'মোবাইল নম্বর'),
                  validator: (v) => (v==null || v.length<6) ? 'সঠিক নম্বর দিন' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: email,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'Gmail (auto after verify)'),
                ),
                const SizedBox(height: 12),

                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _verifyGmail,
                      icon: const Icon(Icons.mail),
                      label: Text(isGmailVerified ? 'Gmail OK' : 'Verify Gmail'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _checkPermissions,
                      icon: const Icon(Icons.lock_open),
                      label: Text(isPermissionGranted ? 'Perm OK' : 'Permissions'),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),

                ElevatedButton.icon(
                  onPressed: _pickDocument,
                  icon: const Icon(Icons.camera_alt),
                  label: Text(documentFile==null ? 'ক্যামেরা দিয়ে ডকুমেন্ট তুলুন' : 'ডকুমেন্ট ✅'),
                ),
                const SizedBox(height: 12),

                ElevatedButton.icon(
                  onPressed: _pickSignature,
                  icon: const Icon(Icons.draw),
                  label: Text(signatureFile==null ? 'সিগনেচার আপলোড' : 'সিগনেচার ✅'),
                ),
                const SizedBox(height: 12),

                CheckboxListTile(
                  value: consent,
                  onChanged: (v) => setState(() => consent = v ?? false),
                  title: const Text('✅ আমি সম্মত: শুধু লাইভ অবস্থায় ডাটা দেখা যাবে'),
                ),
                const SizedBox(height: 12),

                ElevatedButton(
                  onPressed: loading ? null : _submit,
                  child: loading
                      ? const CircularProgressIndicator()
                      : const Text('Submit & Start'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}