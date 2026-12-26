import 'package:material_ui/material_ui.dart';

import '../services/customer_service.dart';

class AddEditAddressPage extends StatefulWidget {
  final Map<String, dynamic>? address;

  const AddEditAddressPage({
    super.key,
    this.address,
  });

  @override
  State<AddEditAddressPage> createState() =>
      _AddEditAddressPageState();
}

class _AddEditAddressPageState
    extends State<AddEditAddressPage> {
  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController address1Controller;
  late final TextEditingController address2Controller;
  late final TextEditingController cityController;
  late final TextEditingController stateController;
  late final TextEditingController postalController;
  late final TextEditingController landmarkController;

  bool isDefault = false;
  bool isSaving = false;

  bool get isEditing => widget.address != null;

  @override
  void initState() {
    super.initState();

    final address = widget.address ?? {};

    nameController = TextEditingController(
      text: address['full_name']?.toString() ?? '',
    );
    phoneController = TextEditingController(
      text: address['phone']?.toString() ?? '',
    );
    address1Controller = TextEditingController(
      text: address['address_line1']?.toString() ?? '',
    );
    address2Controller = TextEditingController(
      text: address['address_line2']?.toString() ?? '',
    );
    cityController = TextEditingController(
      text: address['city']?.toString() ?? '',
    );
    stateController = TextEditingController(
      text: address['state']?.toString() ?? '',
    );
    postalController = TextEditingController(
      text: address['postal_code']?.toString() ?? '',
    );
    landmarkController = TextEditingController(
      text: address['landmark']?.toString() ?? '',
    );

    isDefault = address['is_default'] == true;
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    address1Controller.dispose();
    address2Controller.dispose();
    cityController.dispose();
    stateController.dispose();
    postalController.dispose();
    landmarkController.dispose();
    super.dispose();
  }

  String? requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  Future<void> saveAddress() async {
    if (!formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    final addressData = <String, dynamic>{
      'full_name': nameController.text.trim(),
      'phone': phoneController.text.trim(),
      'address_line1': address1Controller.text.trim(),
      'address_line2': address2Controller.text.trim(),
      'city': cityController.text.trim(),
      'state': stateController.text.trim(),
      'postal_code': postalController.text.trim(),
      'landmark': landmarkController.text.trim(),
      'is_default': isDefault,
    };

    try {
      if (isEditing) {
        final addressId =
            int.tryParse(widget.address!['id'].toString());

        if (addressId == null) {
          throw Exception('Invalid address.');
        }

        await CustomerService().updateAddress(
          addressId,
          addressData,
        );
      } else {
        await CustomerService().addAddress(addressData);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Address updated successfully'
                : 'Address saved successfully',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save address: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget buildField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator ?? requiredField,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Address' : 'Add New Address',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            buildField(
              label: 'Full Name',
              controller: nameController,
            ),
            buildField(
              label: 'Phone Number',
              controller: phoneController,
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null ||
                    !RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
                  return 'Enter a valid 10-digit phone number';
                }
                return null;
              },
            ),
            buildField(
              label: 'Address Line 1',
              controller: address1Controller,
            ),
            buildField(
              label: 'Address Line 2 (Optional)',
              controller: address2Controller,
              validator: (_) => null,
            ),
            buildField(
              label: 'City',
              controller: cityController,
            ),
            buildField(
              label: 'State',
              controller: stateController,
            ),
            buildField(
              label: 'Postal Code',
              controller: postalController,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null ||
                    !RegExp(r'^[0-9]{6}$').hasMatch(value.trim())) {
                  return 'Enter a valid 6-digit postal code';
                }
                return null;
              },
            ),
            buildField(
              label: 'Landmark (Optional)',
              controller: landmarkController,
              validator: (_) => null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Set as default address'),
              value: isDefault,
              activeColor: Colors.black,
              onChanged: (value) {
                setState(() {
                  isDefault = value;
                });
              },
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveAddress,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                ),
                child: isSaving
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : Text(
                        isEditing ? 'UPDATE ADDRESS' : 'SAVE ADDRESS',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}