import 'package:material_ui/material_ui.dart';

import '../services/customer_service.dart';

class OrderTrackingPage extends StatefulWidget {
  final int orderId;

  const OrderTrackingPage({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderTrackingPage> createState() =>
      _OrderTrackingPageState();
}

class _OrderTrackingPageState
    extends State<OrderTrackingPage> {
  late Future<Map<String, dynamic>> trackingFuture;

  final List<String> trackingStages = [
    'Pending',
    'Processing',
    'Shipped',
    'Out for Delivery',
    'Delivered',
  ];

  @override
  void initState() {
    super.initState();
    loadTracking();
  }

  void loadTracking() {
    trackingFuture = CustomerService().trackOrder(
      widget.orderId,
    );
  }

  Future<void> refreshTracking() async {
    setState(loadTracking);
    await trackingFuture;
  }

  int getStageIndex(String status) {
    final index = trackingStages.indexWhere(
      (stage) => stage.toLowerCase() == status.toLowerCase(),
    );

    return index;
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Not available';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return 'Not available';

    final localDate = date.toLocal();

    return '${localDate.day.toString().padLeft(2, '0')}/'
        '${localDate.month.toString().padLeft(2, '0')}/'
        '${localDate.year}';
  }

  Widget trackingStep({
    required String title,
    required int index,
    required int currentIndex,
    required bool isLast,
  }) {
    final completed = currentIndex >= index;
    final color = completed ? Colors.green : Colors.grey;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              completed
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: color,
              size: 25,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 42,
                color: completed
                    ? Colors.green
                    : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 13),
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight:
                  completed ? FontWeight.bold : FontWeight.normal,
              color: completed ? Colors.black : Colors.grey,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Track Order #${widget.orderId}',
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: trackingFuture,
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
                  const Text('Could not load tracking details.'),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      setState(loadTracking);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final order = snapshot.data ?? {};

          final status =
              order['status']?.toString() ?? 'Pending';

          final trackingNumber =
              order['tracking_number']?.toString() ?? '';

          final estimatedDelivery =
              formatDate(order['estimated_delivery']);

          final cancelled =
              status.toLowerCase() == 'cancelled';

          final currentIndex = getStageIndex(status);

          final address = order['delivery_address'];

          String addressText = 'Address not available';

          if (address is Map) {
            final line1 =
                address['address_line1']?.toString() ?? '';

            final city = address['city']?.toString() ?? '';
            final state = address['state']?.toString() ?? '';
            final postal =
                address['postal_code']?.toString() ?? '';

            addressText = [
              line1,
              city,
              state,
              postal,
            ].where((part) => part.isNotEmpty).join(', ');
          }

          return RefreshIndicator(
            color: Colors.black,
            onRefresh: refreshTracking,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Icon(
                  Icons.local_shipping_outlined,
                  size: 65,
                  color: Colors.black,
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text(
                    'Order Tracking',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Current Status: $status',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: cancelled ? Colors.red : Colors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F7F7),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Delivery Information',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Tracking Number',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        trackingNumber.isEmpty
                            ? 'Not assigned yet'
                            : trackingNumber,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Estimated Delivery',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        estimatedDelivery,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Delivery Address',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(addressText),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Order Status',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                if (cancelled)
                  const Text(
                    'This order has been cancelled.',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  ...List.generate(
                    trackingStages.length,
                    (index) => trackingStep(
                      title: trackingStages[index],
                      index: index,
                      currentIndex: currentIndex,
                      isLast: index == trackingStages.length - 1,
                    ),
                  ),
                const SizedBox(height: 20),
                const Text(
                  'Pull down to refresh the latest tracking status.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}