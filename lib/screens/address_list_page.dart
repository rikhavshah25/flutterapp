import 'package:material_ui/material_ui.dart';

import '../services/customer_service.dart';
import 'add_edit_address_page.dart';

class AddressListPage extends StatefulWidget {
  final bool selectMode;

  const AddressListPage({
    super.key,
    this.selectMode = false,
  });

  @override
  State<AddressListPage> createState() =>
      _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  late Future<List<dynamic>> addressesFuture;

  @override
  void initState() {
    super.initState();
    loadAddresses();
  }

  void loadAddresses() {
    addressesFuture = CustomerService().getAddresses();
  }

  Future<void> refreshAddresses() async {
    setState(() {
      loadAddresses();
    });

    await addressesFuture;
  }

  Future<void> addAddress() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddEditAddressPage(),
      ),
    );

    if (result == true && mounted) {
      setState(loadAddresses);
    }
  }

  Future<void> editAddress(
    Map<String, dynamic> address,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditAddressPage(
          address: address,
        ),
      ),
    );

    if (result == true && mounted) {
      setState(loadAddresses);
    }
  }

  Future<void> deleteAddress(int addressId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Address'),
        content: const Text(
          'Are you sure you want to delete this address?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await CustomerService().deleteAddress(addressId);

      if (!mounted) return;

      setState(loadAddresses);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Address deleted successfully'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete address: $error'),
        ),
      );
    }
  }

  Future<void> makeDefault(int addressId) async {
    try {
      await CustomerService().setDefaultAddress(addressId);

      if (!mounted) return;

      setState(loadAddresses);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update address: $error'),
        ),
      );
    }
  }

  void selectAddress(Map<String, dynamic> address) {
    Navigator.pop(context, address);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.selectMode ? 'Select Address' : 'My Addresses',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addAddress,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Address'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: addressesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.black,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load addresses.'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(loadAddresses);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final addresses = snapshot.data ?? [];

          if (addresses.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 65,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No saved addresses',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text('Add an address to continue.'),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: Colors.black,
            onRefresh: refreshAddresses,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: addresses.length,
              itemBuilder: (context, index) {
                final address = Map<String, dynamic>.from(
                  addresses[index],
                );

                final id = int.tryParse(
                  address['id'].toString(),
                );

                final isDefault =
                    address['is_default'] == true;

                final name =
                    address['full_name']?.toString() ?? '';

                final phone =
                    address['phone']?.toString() ?? '';

                final line1 =
                    address['address_line1']?.toString() ?? '';

                final line2 =
                    address['address_line2']?.toString() ?? '';

                final city =
                    address['city']?.toString() ?? '';

                final state =
                    address['state']?.toString() ?? '';

                final postal =
                    address['postal_code']?.toString() ?? '';

                final landmark =
                    address['landmark']?.toString() ?? '';

                return Card(
                  color: const Color(0xFFF8F8F8),
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: widget.selectMode
                        ? () => selectAddress(address)
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                color: Colors.black,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              if (isDefault)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'DEFAULT',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(phone),
                          const SizedBox(height: 6),
                          Text(line1),
                          if (line2.isNotEmpty) Text(line2),
                          Text('$city, $state - $postal'),
                          if (landmark.isNotEmpty)
                            Text('Landmark: $landmark'),
                          const SizedBox(height: 10),
                          if (widget.selectMode)
                            const Row(
                              children: [
                                Icon(
                                  Icons.touch_app_outlined,
                                  size: 17,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'Tap to select this address',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ],
                            )
                          else
                            Wrap(
                              spacing: 8,
                              children: [
                                TextButton.icon(
                                  onPressed: () =>
                                      editAddress(address),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 17,
                                  ),
                                  label: const Text('Edit'),
                                ),
                                TextButton.icon(
                                  onPressed: id == null
                                      ? null
                                      : () => deleteAddress(id),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 17,
                                  ),
                                  label: const Text('Delete'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red,
                                  ),
                                ),
                                if (!isDefault)
                                  TextButton(
                                    onPressed: id == null
                                        ? null
                                        : () => makeDefault(id),
                                    child: const Text('Set Default'),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}