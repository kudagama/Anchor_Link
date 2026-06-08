import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CaptainDashboard extends StatefulWidget {
  const CaptainDashboard({super.key});

  @override
  State<CaptainDashboard> createState() => _CaptainDashboardState();
}

class _CaptainDashboardState extends State<CaptainDashboard> {
  bool _isLoading = false;
  List<dynamic> _recentRequests = [];
  String _vesselName = "MV Ocean Pioneer";
  String _imoNumber = "IMO 9876543";

  // Mock list of suppliers for the demonstration form
  final List<Map<String, dynamic>> _mockSuppliers = [
    {'id': 1, 'company_name': 'Global Bunker Fuels Ltd', 'service_type': 'BUNKERING'},
    {'id': 2, 'company_name': 'Singapore Provisions Co.', 'service_type': 'PROVISIONS'},
    {'id': 3, 'company_name': 'Anchor Crewing & Husbandry', 'service_type': 'CREW CHANGE'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    setState(() => _isLoading = true);
    final response = await ApiService.getServiceRequests();
    if (response['success'] == true) {
      setState(() {
        _recentRequests = response['data'] ?? [];
      });
    }
    setState(() => _isLoading = false);
  }

  void _showNewRequestDialog(String serviceType) {
    final TextEditingController itemNameController = TextEditingController(
      text: serviceType == 'BUNKERING'
          ? 'Low Sulfur Fuel Oil (LSFO)'
          : serviceType == 'PROVISIONS'
              ? 'Fresh Provisions Box'
              : 'Crew Swap Service (Sign-on/off)',
    );
    final TextEditingController quantityController = TextEditingController(text: '10');
    final TextEditingController costController = TextEditingController(text: '120.00');
    
    // Auto-select supplier matching the service type
    final matchedSupplier = _mockSuppliers.firstWhere(
      (s) => s['service_type'] == serviceType,
      orElse: () => _mockSuppliers.first,
    );
    int selectedSupplierId = matchedSupplier['id'];
    String unit = serviceType == 'BUNKERING'
        ? 'MT'
        : serviceType == 'PROVISIONS'
            ? 'Box'
            : 'Persons';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'New $serviceType Request',
            style: const TextStyle(
              color: Color(0xFF0F2C59),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Item Name', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                TextField(
                  controller: itemNameController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'e.g. LSFO 380 cSt',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Quantity', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          TextField(
                            controller: quantityController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(border: OutlineInputBorder()),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Unit', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: unit,
                                items: ['MT', 'Box', 'Persons', 'Liters']
                                    .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => unit = val);
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Estimated Unit Cost (USD)', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                TextField(
                  controller: costController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    prefixText: '\$ ',
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Assigned Supplier', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                DropdownButtonFormField<int>(
                  value: selectedSupplierId,
                  decoration: const InputDecoration(border: OutlineInputBorder()),
                  items: _mockSuppliers
                      .map((s) => DropdownMenuItem(
                            value: s['id'] as int,
                            child: Text(s['company_name']),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      selectedSupplierId = val;
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F2C59),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                Navigator.pop(context);
                setState(() => _isLoading = true);

                final int quantity = int.tryParse(quantityController.text) ?? 1;
                final double cost = double.tryParse(costController.text) ?? 0.0;

                final requestPayload = {
                  'items': [
                    {
                      'item_name': itemNameController.text,
                      'quantity': quantity,
                      'unit': unit,
                      'supplier_id': selectedSupplierId,
                      'estimated_cost': cost,
                    }
                  ]
                };

                final result = await ApiService.createServiceRequest(items: requestPayload['items'] as List<Map<String, dynamic>>);
                
                setState(() => _isLoading = false);

                if (result['success'] == true) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Service request submitted successfully!')),
                  );
                  _fetchRequests();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${result['message'] ?? 'Failed to submit request'}')),
                  );
                }
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F2C59),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('H-Ship Dashboard', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            Text('$_vesselName • $_imoNumber', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchRequests,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF0F2C59)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Maritime Services Title
                  const Text(
                    'Request Smart Port Services',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F2C59),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2. Service Quick Actions Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    children: [
                      _buildServiceCard('BUNKERING', Icons.local_gas_station, Colors.orange),
                      _buildServiceCard('PROVISIONS', Icons.restaurant, Colors.green),
                      _buildServiceCard('CREW CHANGE', Icons.people, Colors.blue),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 3. Turnaround Status Section
                  _buildTurnaroundStatusCard(),
                  const SizedBox(height: 24),

                  // 4. Recent Requests Title
                  const Text(
                    'Recent Service Logs',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F2C59),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 5. Service Requests List
                  _recentRequests.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _recentRequests.length,
                          itemBuilder: (context, index) {
                            final req = _recentRequests[index];
                            return _buildRequestListTile(req);
                          },
                        ),
                ],
              ),
            ),
    );
  }

  Widget _buildServiceCard(String serviceName, IconData icon, Color color) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: Colors.white,
      child: InkWell(
        onTap: () => _showNewRequestDialog(serviceName),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 10),
              Text(
                serviceName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F2C59),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTurnaroundStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F2C59), Color(0xFF3085C3)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Port Turnaround Target',
                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
              ),
              Icon(Icons.directions_boat_filled, color: Colors.white, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Target Duration: 24h 00m',
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: 0.65,
            backgroundColor: Colors.white.withOpacity(0.2),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Services Completed: 2/3', style: TextStyle(color: Colors.white70, fontSize: 11)),
              Text('Time Remaining: 8h 24m', style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRequestListTile(Map<String, dynamic> req) {
    final status = req['status'] ?? 'pending';
    final total = req['total_disbursement'] ?? '0.00';
    final date = req['created_at'] != null ? req['created_at'].toString().split('T')[0] : '';
    
    Color statusColor = Colors.orange;
    if (status == 'completed') statusColor = Colors.green;
    if (status == 'cancelled') statusColor = Colors.red;

    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          'Request #${req['id']} - $date',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F2C59)),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text('Total Disbursement: \$ $total'),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: statusColor.withOpacity(0.3)),
          ),
          child: Text(
            status.toString().toUpperCase(),
            style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.feed_outlined, size: 48, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 12),
          const Text('No recent port service logs', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 4),
          const Text('Tap options above to submit a request.', style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}
