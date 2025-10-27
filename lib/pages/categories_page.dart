import 'package:flutter/material.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> categories = [
    "GROCERY",
    "FOOD DELIVERY",
    "HOTEL BOOKING",
    "PHARMACY",
    "ELECTRONICS",
    "FASHION",
    "BAKERY",
  ];

  String searchQuery = '';

  final List<Map<String, dynamic>> vendors = [
    {
      "vendor": "Fresh Mart",
      "phone": "9000000001",
      "address": "Noida",
      "status": "APPROVED",
      "products": 6,
    },
    {
      "vendor": "Quick Grocery",
      "phone": "9876543210",
      "address": "Delhi",
      "status": "DISABLED",
      "products": 3,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildVendorTable() {
    final filteredVendors = vendors
        .where(
          (v) => v['vendor'].toString().toLowerCase().contains(
                searchQuery.toLowerCase(),
              ),
        )
        .toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        border: TableBorder.all(color: Colors.grey.shade300),
        headingRowColor: WidgetStateProperty.all(
          Colors.deepPurple.withOpacity(0.1),
        ),
        columns: const [
          DataColumn(label: Text("Vendor")),
          DataColumn(label: Text("Phone")),
          DataColumn(label: Text("Address")),
          DataColumn(label: Text("Status")),
          DataColumn(label: Text("Products in Category")),
          DataColumn(label: Text("Actions")),
        ],
        rows: filteredVendors.map((vendor) {
          return DataRow(
            cells: [
              DataCell(Text(vendor["vendor"])),
              DataCell(Text(vendor["phone"])),
              DataCell(Text(vendor["address"])),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: vendor["status"] == "APPROVED"
                        ? Colors.green.shade100
                        : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    vendor["status"],
                    style: TextStyle(
                      color: vendor["status"] == "APPROVED"
                          ? Colors.green
                          : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              DataCell(Text(vendor["products"].toString())),
              DataCell(
                Row(
                  children: [
                    TextButton(onPressed: () {}, child: const Text("APPROVE")),
                    TextButton(onPressed: () {}, child: const Text("DISABLE")),
                    TextButton(onPressed: () {}, child: const Text("UNLINK")),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  // Dialog to Add Vendor
  void _showAddVendorDialog() {
    String vendorName = "";
    String vendorPhone = "";
    String vendorAddress = "";

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Add Vendor"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: "Vendor Name",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => vendorName = value,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: "Phone Number",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => vendorPhone = value,
                ),
                const SizedBox(height: 12),
                TextField(
                  decoration: const InputDecoration(
                    labelText: "Address",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => vendorAddress = value,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      vendors.add({
                        "vendor": vendorName,
                        "phone": vendorPhone,
                        "address": vendorAddress,
                        "status": "PENDING",
                        "products": 0,
                      });
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Vendor '$vendorName' added and linked successfully!",
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  icon: const Icon(Icons.link, color: Colors.white),
                  label: const Text(
                    "Link Vendor",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
          ],
        );
      },
    );
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("Admin - Categories"),
        backgroundColor: Colors.deepPurple,
        elevation: 1,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: categories.map((c) => Tab(text: c)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: categories.map((category) {
          return LayoutBuilder(
            builder: (context, constraints) {
              bool isSmallScreen = constraints.maxWidth < 600;

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Vendors in $category",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Search Bar + Add Vendor button (responsive)
                        if (isSmallScreen)
                          Column(
                            children: [
                              TextField(
                                decoration: const InputDecoration(
                                  hintText: "Search vendors",
                                  prefixIcon: Icon(Icons.search),
                                  border: OutlineInputBorder(),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    searchQuery = value;
                                  });
                                },
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: _showAddVendorDialog,
                                icon: const Icon(Icons.add_business,
                                    color: Colors.white),
                                label: const Text(
                                  "Add Vendor",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepPurple,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  decoration: const InputDecoration(
                                    hintText: "Search vendors",
                                    prefixIcon: Icon(Icons.search),
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (value) {
                                    setState(() {
                                      searchQuery = value;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              ElevatedButton.icon(
                                onPressed: _showAddVendorDialog,
                                icon: const Icon(Icons.add_business,
                                    color: Colors.white),
                                label: const Text(
                                  "Add Vendor",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepPurple,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ],
                          ),

                        const SizedBox(height: 30),

                        // Vendor Data Table
                        Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: _buildVendorTable(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}
