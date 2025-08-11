// import 'package:flutter/material.dart';
// import 'database_service.dart';
// import 'filter_component.dart';

// // Custom Theme Data (matching reference)
// class AppTheme {
//   static const Color sage = Color(0xFF606C38); // Primary green
//   static const Color darkGreen = Color(0xFF283618); // Dark accent
//   static const Color cream = Color(0xFFFEFAE0); // Light background
//   static const Color golden = Color(0xFFDDA15E); // Secondary accent
//   static const Color bronze = Color(0xFFBC6C25); // Primary action
//   static const Color accent = Color(0xFFDDA15E); // Accent color

//   static ThemeData get theme => ThemeData(
//         useMaterial3: true,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: sage,
//           brightness: Brightness.light,
//           background: cream,
//           surface: Colors.white,
//           primary: sage,
//           secondary: golden,
//         ),
//         scaffoldBackgroundColor: cream,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           foregroundColor: darkGreen,
//           titleTextStyle: TextStyle(
//             color: darkGreen,
//             fontSize: 20,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         cardTheme: CardThemeData(
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           color: Colors.white,
//           shadowColor: darkGreen.withOpacity(0.1),
//         ),
//         elevatedButtonTheme: ElevatedButtonThemeData(
//           style: ElevatedButton.styleFrom(
//             elevation: 0,
//             backgroundColor: bronze,
//             foregroundColor: Colors.white,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           ),
//         ),
//         outlinedButtonTheme: OutlinedButtonThemeData(
//           style: OutlinedButton.styleFrom(
//             foregroundColor: sage,
//             side: const BorderSide(color: golden),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           ),
//         ),
//         textButtonTheme: TextButtonThemeData(
//           style: TextButton.styleFrom(
//             foregroundColor: sage,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//         ),
//       );
// }

// class DataScreen extends StatefulWidget {
//   const DataScreen({super.key});

//   @override
//   State<DataScreen> createState() => _DataScreenState();
// }

// class _DataScreenState extends State<DataScreen> with TickerProviderStateMixin {
//   bool _isLoading = false;
//   List<dynamic> _reconData = [];
//   List<dynamic> _filteredData = [];
//   String _statusMessage = '';
//   String _searchQuery = '';
//   String _selectedFilter = 'All';
//   int _currentPage = 0;
//   final int _rowsPerPage = 100;

//   // Animation controllers
//   late AnimationController _fadeController;
//   late AnimationController _slideController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//   FilterResults? _currentFilterResults;
//   bool _isFilterInitialized = false;

//   // Filter options
//   final List<String> _filterOptions = [
//     'All',
//     'Payment Only',
//     'Refund Only',
//     'Mismatched',
//     'Perfect Match'
//   ];

//   // Statistics
//   Map<String, dynamic> _statistics = {};

//   @override
//   void initState() {
//     super.initState();
//     _loadReconData();

//     // Initialize animations
//     _fadeController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _slideController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _fadeController,
//       curve: Curves.easeInOut,
//     ));

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _slideController,
//       curve: Curves.easeOutCubic,
//     ));

//     // Start animations
//     _fadeController.forward();
//     _slideController.forward();
//   }

//   @override
//   void dispose() {
//     _fadeController.dispose();
//     _slideController.dispose();
//     super.dispose();
//   }

//   void _handleFilterChanged(FilterResults results) {
//     if (mounted) {
//       setState(() {
//         _filteredData = results.filteredData;
//         _currentFilterResults = results;
//         _currentPage = 0; // Reset pagination
//         _isFilterInitialized = true;
//       });
//     }
//   }

//   // Load reconciliation data from database
//   Future<void> _loadReconData() async {
//     setState(() {
//       _isLoading = true;
//       _statusMessage = 'Loading reconciliation data...';
//     });

//     try {
//       final response = await DatabaseService.getReconSummary();
//       if (response['status'] == 'success') {
//         setState(() {
//           _reconData = response['data'] ?? [];
//           _filteredData = List.from(_reconData);
//           _statusMessage =
//               'Data loaded successfully (${_reconData.length} records)';
//         });
//         _calculateStatistics();
//         _applyFilters();
//       } else {
//         setState(() {
//           _statusMessage = 'Failed to load data: ${response['error']}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _statusMessage = 'Error loading data: $e';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   // Calculate statistics from the data
//   void _calculateStatistics() {
//     if (_reconData.isEmpty) return;

//     int totalTransactions = _reconData.length;
//     double totalCloudAmount = 0;
//     double totalGatewayAmount = 0;
//     int perfectMatches = 0;
//     int mismatches = 0;

//     for (var record in _reconData) {
//       // Calculate cloud total (including MRefund)
//       double cloudPayment = _parseDouble(record['Cloud_Payment']);
//       double cloudRefund = _parseDouble(record['Cloud_Refund']);
//       double cloudMRefund = _parseDouble(record['Cloud_MRefund']);
//       double cloudTotal = cloudPayment + cloudRefund + cloudMRefund;
//       totalCloudAmount += cloudTotal;

//       // Calculate gateway total
//       double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//           _parseDouble(record['Phonepe_Payment']) +
//           _parseDouble(record['VMSMoney_Payment']) +
//           _parseDouble(record['Card_Payment']) +
//           _parseDouble(record['Sodexo_Payment']) +
//           _parseDouble(record['HDFC_Payment']) +
//           _parseDouble(record['CASH_Payment']) -
//           _parseDouble(record['Paytm_Refund']) -
//           _parseDouble(record['Phonepe_Refund']) -
//           _parseDouble(record['VMSMoney_Refund']) -
//           _parseDouble(record['Card_Refund']) -
//           _parseDouble(record['Sodexo_Refund']) -
//           _parseDouble(record['HDFC_Refund']);

//       totalGatewayAmount += gatewayTotal;

//       // Check for perfect match
//       if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//         perfectMatches++;
//       } else {
//         mismatches++;
//       }
//     }

//     setState(() {
//       _statistics = {
//         'totalTransactions': totalTransactions,
//         'totalCloudAmount': totalCloudAmount,
//         'totalGatewayAmount': totalGatewayAmount,
//         'perfectMatches': perfectMatches,
//         'mismatches': mismatches,
//         'matchPercentage': totalTransactions > 0
//             ? (perfectMatches / totalTransactions * 100)
//             : 0,
//         'amountDifference': totalCloudAmount - totalGatewayAmount,
//       };
//     });
//   }

//   // Parse double values safely
//   double _parseDouble(dynamic value) {
//     if (value == null) return 0.0;
//     if (value is double) return value;
//     if (value is int) return value.toDouble();
//     if (value is String) {
//       return double.tryParse(value) ?? 0.0;
//     }
//     return 0.0;
//   }

//   // Apply search and filter
//   void _applyFilters() {
//     List<dynamic> filtered = List.from(_reconData);

//     // Apply search filter
//     if (_searchQuery.isNotEmpty) {
//       filtered = filtered.where((record) {
//         return record['Txn_RefNo']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true ||
//             record['Txn_Machine']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true ||
//             record['Txn_MID']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true;
//       }).toList();
//     }

//     // Apply category filter
//     switch (_selectedFilter) {
//       case 'Payment Only':
//         filtered = filtered.where((record) {
//           double totalPayments = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']);
//           return totalPayments > 0;
//         }).toList();
//         break;
//       case 'Refund Only':
//         filtered = filtered.where((record) {
//           double totalRefunds = _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']) +
//               _parseDouble(record['Paytm_Refund']) +
//               _parseDouble(record['Phonepe_Refund']) +
//               _parseDouble(record['VMSMoney_Refund']) +
//               _parseDouble(record['Card_Refund']) +
//               _parseDouble(record['Sodexo_Refund']) +
//               _parseDouble(record['HDFC_Refund']);
//           return totalRefunds > 0;
//         }).toList();
//         break;
//       case 'Mismatched':
//         filtered = filtered.where((record) {
//           double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']);
//           double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']) -
//               _parseDouble(record['Paytm_Refund']) -
//               _parseDouble(record['Phonepe_Refund']) -
//               _parseDouble(record['VMSMoney_Refund']) -
//               _parseDouble(record['Card_Refund']) -
//               _parseDouble(record['Sodexo_Refund']) -
//               _parseDouble(record['HDFC_Refund']);
//           return (cloudTotal - gatewayTotal).abs() >= 0.01;
//         }).toList();
//         break;
//       case 'Perfect Match':
//         filtered = filtered.where((record) {
//           double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']);
//           double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']) -
//               _parseDouble(record['Paytm_Refund']) -
//               _parseDouble(record['Phonepe_Refund']) -
//               _parseDouble(record['VMSMoney_Refund']) -
//               _parseDouble(record['Card_Refund']) -
//               _parseDouble(record['Sodexo_Refund']) -
//               _parseDouble(record['HDFC_Refund']);
//           return (cloudTotal - gatewayTotal).abs() < 0.01;
//         }).toList();
//         break;
//     }

//     setState(() {
//       _filteredData = filtered;
//       _currentPage = 0; // Reset to first page when filtering
//     });
//   }

//   // Get current page data
//   List<dynamic> _getCurrentPageData() {
//     int startIndex = _currentPage * _rowsPerPage;
//     int endIndex = (startIndex + _rowsPerPage).clamp(0, _filteredData.length);
//     return _filteredData.sublist(startIndex, endIndex);
//   }

//   // Get total pages
//   int _getTotalPages() {
//     return (_filteredData.length / _rowsPerPage).ceil();
//   }

//   // Format currency
//   String _formatCurrency(dynamic value) {
//     double amount = _parseDouble(value);
//     return '₹${amount.toStringAsFixed(2)}';
//   }

//   // Get row color based on match status
//   Color? _getRowColor(Map<String, dynamic> record) {
//     double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//         _parseDouble(record['Cloud_Refund']) +
//         _parseDouble(record['Cloud_MRefund']);
//     double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//         _parseDouble(record['Phonepe_Payment']) +
//         _parseDouble(record['VMSMoney_Payment']) +
//         _parseDouble(record['Card_Payment']) +
//         _parseDouble(record['Sodexo_Payment']) +
//         _parseDouble(record['HDFC_Payment']) +
//         _parseDouble(record['CASH_Payment']) -
//         _parseDouble(record['Paytm_Refund']) -
//         _parseDouble(record['Phonepe_Refund']) -
//         _parseDouble(record['VMSMoney_Refund']) -
//         _parseDouble(record['Card_Refund']) -
//         _parseDouble(record['Sodexo_Refund']) -
//         _parseDouble(record['HDFC_Refund']);

//     if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//       return AppTheme.sage.withOpacity(0.1); // Perfect match
//     } else if ((cloudTotal - gatewayTotal).abs() > 10) {
//       return Colors.red.withOpacity(0.1); // Major mismatch
//     } else {
//       return AppTheme.golden.withOpacity(0.1); // Minor mismatch
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Theme(
//       data: AppTheme.theme,
//       child: Scaffold(
//         backgroundColor: AppTheme.cream,
//         appBar: AppBar(
//           title: const Text('Reconciliation Data'),
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.refresh_rounded),
//               onPressed: _isLoading ? null : _loadReconData,
//               tooltip: 'Refresh Data',
//             ),
//           ],
//         ),
//         body: FadeTransition(
//           opacity: _fadeAnimation,
//           child: SlideTransition(
//             position: _slideAnimation,
//             // FIXED: Wrap the Column in SingleChildScrollView to handle vertical overflow
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   // Statistics Panel (existing)
//                   // if (_statistics.isNotEmpty) _buildStatisticsPanel(),

//                   // Advanced Filter Component (NEW)
//                   if (_reconData.isNotEmpty)
//                     FilterComponent(
//                       originalData: _reconData,
//                       onFilterChanged: _handleFilterChanged,
//                     ),

//                   // Filter Results Display (NEW)
//                   // if (_currentFilterResults != null && _isFilterInitialized)
//                   //   FilterResultsDisplay(results: _currentFilterResults!),

//                   // Data Table Section - FIXED: Use ConstrainedBox instead of Expanded
//                   _isLoading
//                       ? _buildLoadingState()
//                       : (_filteredData.isEmpty && _isFilterInitialized)
//                           ? _buildEmptyState()
//                           : _reconData.isNotEmpty && !_isFilterInitialized
//                               ? _buildInitializingState()
//                               : _buildDataTableSection(),

//                   // Status bar (existing)
//                   _buildStatusBar(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

// // NEW: Separate method for loading state
//   Widget _buildLoadingState() {
//     return Container(
//       height: 300, // Fixed height instead of using Expanded
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: AppTheme.sage.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: const CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//               ),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Loading reconciliation data...',
//               style: TextStyle(
//                 color: AppTheme.sage,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

// // NEW: Separate method for initializing state
//   Widget _buildInitializingState() {
//     return Container(
//       height: 200, // Fixed height
//       child: Center(
//         child: Container(
//           padding: const EdgeInsets.all(20),
//           child: const Text(
//             'Initializing filters...',
//             style: TextStyle(
//               color: AppTheme.sage,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDataTableSection() {
//     return Container(
//       margin: const EdgeInsets.all(16),
//       // FIXED: Use ConstrainedBox with maxHeight to prevent overflow
//       constraints: BoxConstraints(
//         maxHeight: MediaQuery.of(context).size.height *
//             0.6, // Max 60% of screen height
//         minHeight: 400, // Minimum height for usability
//       ),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: AppTheme.darkGreen.withOpacity(0.1),
//             blurRadius: 20,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // Table header with record count and pagination
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   AppTheme.sage.withOpacity(0.1),
//                   AppTheme.sage.withOpacity(0.05),
//                 ],
//               ),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(20),
//                 topRight: Radius.circular(20),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Showing ${_getCurrentPageData().length} of ${_filteredData.length} records',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: AppTheme.darkGreen,
//                     fontSize: 16,
//                   ),
//                 ),
//                 if (_getTotalPages() > 1)
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         IconButton(
//                           onPressed: _currentPage > 0
//                               ? () => setState(() => _currentPage--)
//                               : null,
//                           icon: const Icon(Icons.chevron_left_rounded),
//                           color: AppTheme.sage,
//                         ),
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 12),
//                           child: Text(
//                             '${_currentPage + 1} / ${_getTotalPages()}',
//                             style: const TextStyle(
//                               fontWeight: FontWeight.w500,
//                               color: AppTheme.darkGreen,
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           onPressed: _currentPage < _getTotalPages() - 1
//                               ? () => setState(() => _currentPage++)
//                               : null,
//                           icon: const Icon(Icons.chevron_right_rounded),
//                           color: AppTheme.sage,
//                         ),
//                       ],
//                     ),
//                   ),
//               ],
//             ),
//           ),

//           // Data table - FIXED: Use Expanded within the constrained container
//           Expanded(
//             child: SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: SingleChildScrollView(
//                 child: Theme(
//                   data: Theme.of(context).copyWith(
//                     dataTableTheme: DataTableThemeData(
//                       headingRowColor: MaterialStateProperty.all(
//                         AppTheme.sage.withOpacity(0.1),
//                       ),
//                       headingTextStyle: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: AppTheme.darkGreen,
//                         fontSize: 14,
//                       ),
//                       dataTextStyle: const TextStyle(
//                         color: AppTheme.darkGreen,
//                         fontSize: 13,
//                       ),
//                     ),
//                   ),
//                   child: DataTable(
//                     columnSpacing: 24,
//                     horizontalMargin: 20,
//                     columns: const [
//                       DataColumn(label: Text('Txn Source')),
//                       DataColumn(label: Text('Txn Type')),
//                       DataColumn(label: Text('Txn RefNo')),
//                       DataColumn(label: Text('Machine')),
//                       DataColumn(label: Text('MID')),
//                       DataColumn(label: Text('Date')),
//                       DataColumn(label: Text('Cloud Payment')),
//                       DataColumn(label: Text('Cloud Refund')),
//                       DataColumn(label: Text('Cloud MRefund')),
//                       DataColumn(label: Text('Paytm Payment')),
//                       DataColumn(label: Text('Paytm Refund')),
//                       DataColumn(label: Text('PhonePe Payment')),
//                       DataColumn(label: Text('PhonePe Refund')),
//                       DataColumn(label: Text('VMSMoney Payment')),
//                       DataColumn(label: Text('VMSMoney Refund')),
//                       DataColumn(label: Text('Card Payment')),
//                       DataColumn(label: Text('Card Refund')),
//                       DataColumn(label: Text('Sodexo Payment')),
//                       DataColumn(label: Text('Sodexo Refund')),
//                       DataColumn(label: Text('HDFC Payment')),
//                       DataColumn(label: Text('HDFC Refund')),
//                       DataColumn(label: Text('Cash Payment')),
//                       DataColumn(label: Text('Status')),
//                     ],
//                     rows: _getCurrentPageData().map<DataRow>((item) {
//                       // Calculate match status
//                       double cloudTotal = _parseDouble(item['Cloud_Payment']) +
//                           _parseDouble(item['Cloud_Refund']) +
//                           _parseDouble(item['Cloud_MRefund']);
//                       double gatewayTotal =
//                           _parseDouble(item['Paytm_Payment']) +
//                               _parseDouble(item['Phonepe_Payment']) +
//                               _parseDouble(item['VMSMoney_Payment']) +
//                               _parseDouble(item['Card_Payment']) +
//                               _parseDouble(item['Sodexo_Payment']) +
//                               _parseDouble(item['HDFC_Payment']) +
//                               _parseDouble(item['CASH_Payment']) -
//                               _parseDouble(item['Paytm_Refund']) -
//                               _parseDouble(item['Phonepe_Refund']) -
//                               _parseDouble(item['VMSMoney_Refund']) -
//                               _parseDouble(item['Card_Refund']) -
//                               _parseDouble(item['Sodexo_Refund']) -
//                               _parseDouble(item['HDFC_Refund']);

//                       String status;
//                       Color statusColor;
//                       if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//                         status = 'Match';
//                         statusColor = AppTheme.sage;
//                       } else {
//                         status = 'Mismatch';
//                         statusColor = Colors.red;
//                       }

//                       return DataRow(
//                         color: MaterialStateProperty.all(_getRowColor(item)),
//                         cells: [
//                           DataCell(Text(item['Txn_Source']?.toString() ?? '')),
//                           DataCell(Text(item['Txn_Type']?.toString() ?? '')),
//                           DataCell(Text(item['Txn_RefNo']?.toString() ?? '')),
//                           DataCell(Text(item['Txn_Machine']?.toString() ?? '')),
//                           DataCell(Text(item['Txn_MID']?.toString() ?? '')),
//                           DataCell(Text(
//                               item['Txn_Date']?.toString().split('T')[0] ??
//                                   '')),
//                           DataCell(
//                               Text(_formatCurrency(item['Cloud_Payment']))),
//                           DataCell(Text(_formatCurrency(item['Cloud_Refund']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Cloud_MRefund']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Paytm_Payment']))),
//                           DataCell(Text(_formatCurrency(item['Paytm_Refund']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Phonepe_Payment']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Phonepe_Refund']))),
//                           DataCell(
//                               Text(_formatCurrency(item['VMSMoney_Payment']))),
//                           DataCell(
//                               Text(_formatCurrency(item['VMSMoney_Refund']))),
//                           DataCell(Text(_formatCurrency(item['Card_Payment']))),
//                           DataCell(Text(_formatCurrency(item['Card_Refund']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Sodexo_Payment']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Sodexo_Refund']))),
//                           DataCell(Text(_formatCurrency(item['HDFC_Payment']))),
//                           DataCell(Text(_formatCurrency(item['HDFC_Refund']))),
//                           DataCell(Text(_formatCurrency(item['CASH_Payment']))),
//                           DataCell(
//                             Container(
//                               padding: const EdgeInsets.symmetric(
//                                   horizontal: 12, vertical: 6),
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     statusColor.withOpacity(0.2),
//                                     statusColor.withOpacity(0.1),
//                                   ],
//                                 ),
//                                 borderRadius: BorderRadius.circular(16),
//                                 border: Border.all(
//                                   color: statusColor.withOpacity(0.3),
//                                 ),
//                               ),
//                               child: Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Icon(
//                                     status == 'Match'
//                                         ? Icons.check_circle_rounded
//                                         : Icons.error_rounded,
//                                     color: statusColor,
//                                     size: 14,
//                                   ),
//                                   const SizedBox(width: 4),
//                                   Text(
//                                     status,
//                                     style: TextStyle(
//                                       color: statusColor,
//                                       fontWeight: FontWeight.bold,
//                                       fontSize: 12,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     }).toList(),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Widget _buildStatisticsPanel() {
//   //   return Container(
//   //     margin: const EdgeInsets.all(8), // REDUCED: from 16 to 8
//   //     decoration: BoxDecoration(
//   //       gradient: LinearGradient(
//   //         begin: Alignment.topLeft,
//   //         end: Alignment.bottomRight,
//   //         colors: [
//   //           Colors.white,
//   //           AppTheme.cream.withOpacity(0.8),
//   //         ],
//   //       ),
//   //       borderRadius: BorderRadius.circular(12), // REDUCED: from 20 to 12
//   //       boxShadow: [
//   //         BoxShadow(
//   //           color: AppTheme.darkGreen.withOpacity(0.1),
//   //           blurRadius: 10, // REDUCED: from 20 to 10
//   //           offset: const Offset(0, 3), // REDUCED: from 6 to 3
//   //         ),
//   //       ],
//   //     ),
//   //     child: Padding(
//   //       padding: const EdgeInsets.all(16), // REDUCED: from 24 to 16
//   //       child: Column(
//   //         crossAxisAlignment: CrossAxisAlignment.start,
//   //         children: [
//   //           Row(
//   //             children: [
//   //               Container(
//   //                 padding: const EdgeInsets.all(8), // REDUCED: from 12 to 8
//   //                 decoration: BoxDecoration(
//   //                   gradient: const LinearGradient(
//   //                     colors: [AppTheme.sage, AppTheme.darkGreen],
//   //                   ),
//   //                   borderRadius:
//   //                       BorderRadius.circular(8), // REDUCED: from 12 to 8
//   //                 ),
//   //                 child: const Icon(
//   //                   Icons.analytics_rounded,
//   //                   color: Colors.white,
//   //                   size: 20, // REDUCED: from 24 to 20
//   //                 ),
//   //               ),
//   //               const SizedBox(width: 12), // REDUCED: from 16 to 12
//   //               const Text(
//   //                 'Statistics Overview',
//   //                 style: TextStyle(
//   //                   fontSize: 16, // REDUCED: from 20 to 16
//   //                   fontWeight: FontWeight.w700,
//   //                   color: AppTheme.darkGreen,
//   //                   letterSpacing: -0.5,
//   //                 ),
//   //               ),
//   //             ],
//   //           ),
//   //           const SizedBox(height: 16), // REDUCED: from 24 to 16
//   //           Wrap(
//   //             spacing: 12, // REDUCED: from 16 to 12
//   //             runSpacing: 12, // REDUCED: from 16 to 12
//   //             children: [
//   //               _buildStatCard(
//   //                 'Total Transactions',
//   //                 _statistics['totalTransactions'].toString(),
//   //                 Icons.receipt_long_rounded,
//   //                 AppTheme.sage,
//   //               ),
//   //               _buildStatCard(
//   //                 'Cloud Amount',
//   //                 _formatCurrency(_statistics['totalCloudAmount']),
//   //                 Icons.cloud_rounded,
//   //                 AppTheme.golden,
//   //               ),
//   //               _buildStatCard(
//   //                 'Gateway Amount',
//   //                 _formatCurrency(_statistics['totalGatewayAmount']),
//   //                 Icons.payment_rounded,
//   //                 AppTheme.bronze,
//   //               ),
//   //               _buildStatCard(
//   //                 'Perfect Matches',
//   //                 '${_statistics['perfectMatches']}',
//   //                 Icons.check_circle_rounded,
//   //                 Colors.green,
//   //               ),
//   //               _buildStatCard(
//   //                 'Mismatches',
//   //                 '${_statistics['mismatches']}',
//   //                 Icons.error_rounded,
//   //                 Colors.red,
//   //               ),
//   //               _buildStatCard(
//   //                 'Match Rate',
//   //                 '${_statistics['matchPercentage'].toStringAsFixed(1)}%',
//   //                 Icons.trending_up_rounded,
//   //                 AppTheme.darkGreen,
//   //               ),
//   //             ],
//   //           ),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }

//   Widget _buildStatCard(
//       String title, String value, IconData icon, Color color) {
//     return Container(
//       padding: const EdgeInsets.all(12), // REDUCED: from 16 to 12
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             color.withOpacity(0.1),
//             color.withOpacity(0.05),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(8), // REDUCED: from 12 to 8
//         border: Border.all(color: color.withOpacity(0.2)),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(6), // REDUCED: from 8 to 6
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(6), // REDUCED: from 8 to 6
//             ),
//             child: Icon(icon, color: color, size: 16), // REDUCED: from 20 to 16
//           ),
//           const SizedBox(height: 6), // REDUCED: from 8 to 6
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 14, // REDUCED: from 18 to 14
//               fontWeight: FontWeight.bold,
//               color: color,
//             ),
//           ),
//           const SizedBox(height: 2), // REDUCED: from 4 to 2
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 10, // REDUCED: from 12 to 10
//               color: AppTheme.sage,
//               fontWeight: FontWeight.w500,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSearchFilterPanel() {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             Colors.white,
//             AppTheme.sage.withOpacity(0.05),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
//         boxShadow: [
//           BoxShadow(
//             color: AppTheme.sage.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           // Search field
//           Expanded(
//             flex: 2,
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//               ),
//               child: TextField(
//                 decoration: const InputDecoration(
//                   hintText: 'Search by Txn RefNo, Machine, or MID...',
//                   hintStyle: TextStyle(color: AppTheme.sage),
//                   prefixIcon: Icon(Icons.search_rounded, color: AppTheme.sage),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.all(16),
//                 ),
//                 onChanged: (value) {
//                   setState(() {
//                     _searchQuery = value;
//                   });
//                   _applyFilters();
//                 },
//               ),
//             ),
//           ),
//           const SizedBox(width: 16),

//           // Filter dropdown
//           Expanded(
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//               ),
//               child: DropdownButtonFormField<String>(
//                 value: _selectedFilter,
//                 decoration: const InputDecoration(
//                   labelText: 'Filter',
//                   labelStyle: TextStyle(color: AppTheme.sage),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.all(16),
//                 ),
//                 dropdownColor: Colors.white,
//                 items: _filterOptions.map((filter) {
//                   return DropdownMenuItem(
//                     value: filter,
//                     child: Text(
//                       filter,
//                       style: const TextStyle(color: AppTheme.darkGreen),
//                     ),
//                   );
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedFilter = value!;
//                   });
//                   _applyFilters();
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Container(
//         margin: const EdgeInsets.all(32),
//         padding: const EdgeInsets.all(32),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Colors.white,
//               AppTheme.cream.withOpacity(0.5),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: AppTheme.sage.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Icon(
//                 Icons.search_off_rounded,
//                 size: 64,
//                 color: AppTheme.sage,
//               ),
//             ),
//             const SizedBox(height: 24),
//             const Text(
//               'No data matches your criteria',
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: AppTheme.darkGreen,
//               ),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'Try adjusting your search or filter settings',
//               style: TextStyle(
//                 fontSize: 14,
//                 color: AppTheme.sage,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDataTable() {
//     return Container(
//       margin: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: AppTheme.darkGreen.withOpacity(0.1),
//             blurRadius: 20,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // Table header with record count and pagination
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   AppTheme.sage.withOpacity(0.1),
//                   AppTheme.sage.withOpacity(0.05),
//                 ],
//               ),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(20),
//                 topRight: Radius.circular(20),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Showing ${_getCurrentPageData().length} of ${_filteredData.length} records',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: AppTheme.darkGreen,
//                     fontSize: 16,
//                   ),
//                 ),
//                 if (_getTotalPages() > 1)
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         IconButton(
//                           onPressed: _currentPage > 0
//                               ? () => setState(() => _currentPage--)
//                               : null,
//                           icon: const Icon(Icons.chevron_left_rounded),
//                           color: AppTheme.sage,
//                         ),
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 12),
//                           child: Text(
//                             '${_currentPage + 1} / ${_getTotalPages()}',
//                             style: const TextStyle(
//                               fontWeight: FontWeight.w500,
//                               color: AppTheme.darkGreen,
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           onPressed: _currentPage < _getTotalPages() - 1
//                               ? () => setState(() => _currentPage++)
//                               : null,
//                           icon: const Icon(Icons.chevron_right_rounded),
//                           color: AppTheme.sage,
//                         ),
//                       ],
//                     ),
//                   ),
//               ],
//             ),
//           ),

//           // Data table
//           Expanded(
//             child: SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: SingleChildScrollView(
//                 child: Theme(
//                   data: Theme.of(context).copyWith(
//                     dataTableTheme: DataTableThemeData(
//                       headingRowColor: MaterialStateProperty.all(
//                         AppTheme.sage.withOpacity(0.1),
//                       ),
//                       headingTextStyle: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: AppTheme.darkGreen,
//                         fontSize: 14,
//                       ),
//                       dataTextStyle: const TextStyle(
//                         color: AppTheme.darkGreen,
//                         fontSize: 13,
//                       ),
//                     ),
//                   ),
//                   child: DataTable(
//                     columnSpacing: 24,
//                     horizontalMargin: 20,
//                     columns: const [
//                       DataColumn(label: Text('Txn Source')),
//                       DataColumn(label: Text('Txn Type')),
//                       DataColumn(label: Text('Txn RefNo')),
//                       DataColumn(label: Text('Machine')),
//                       DataColumn(label: Text('MID')),
//                       DataColumn(label: Text('Date')),
//                       DataColumn(label: Text('Cloud Payment')),
//                       DataColumn(label: Text('Cloud Refund')),
//                       DataColumn(label: Text('Cloud MRefund')),
//                       DataColumn(label: Text('Paytm Payment')),
//                       DataColumn(label: Text('Paytm Refund')),
//                       DataColumn(label: Text('PhonePe Payment')),
//                       DataColumn(label: Text('PhonePe Refund')),
//                       DataColumn(label: Text('VMSMoney Payment')),
//                       DataColumn(label: Text('VMSMoney Refund')),
//                       DataColumn(label: Text('Card Payment')),
//                       DataColumn(label: Text('Card Refund')),
//                       DataColumn(label: Text('Sodexo Payment')),
//                       DataColumn(label: Text('Sodexo Refund')),
//                       DataColumn(label: Text('HDFC Payment')),
//                       DataColumn(label: Text('HDFC Refund')),
//                       DataColumn(label: Text('Cash Payment')),
//                       DataColumn(label: Text('Status')),
//                     ],
//                     rows: _getCurrentPageData().map<DataRow>((item) {
//                       // Calculate match status
//                       double cloudTotal = _parseDouble(item['Cloud_Payment']) +
//                           _parseDouble(item['Cloud_Refund']) +
//                           _parseDouble(item['Cloud_MRefund']);
//                       double gatewayTotal =
//                           _parseDouble(item['Paytm_Payment']) +
//                               _parseDouble(item['Phonepe_Payment']) +
//                               _parseDouble(item['VMSMoney_Payment']) +
//                               _parseDouble(item['Card_Payment']) +
//                               _parseDouble(item['Sodexo_Payment']) +
//                               _parseDouble(item['HDFC_Payment']) +
//                               _parseDouble(item['CASH_Payment']) -
//                               _parseDouble(item['Paytm_Refund']) -
//                               _parseDouble(item['Phonepe_Refund']) -
//                               _parseDouble(item['VMSMoney_Refund']) -
//                               _parseDouble(item['Card_Refund']) -
//                               _parseDouble(item['Sodexo_Refund']) -
//                               _parseDouble(item['HDFC_Refund']);

//                       String status;
//                       Color statusColor;
//                       if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//                         status = 'Match';
//                         statusColor = AppTheme.sage;
//                       } else {
//                         status = 'Mismatch';
//                         statusColor = Colors.red;
//                       }

//                       return DataRow(
//                         color: MaterialStateProperty.all(_getRowColor(item)),
//                         cells: [
//                           DataCell(Text(item['Txn_Source']?.toString() ?? '')),
//                           DataCell(Text(item['Txn_Type']?.toString() ?? '')),
//                           DataCell(Text(item['Txn_RefNo']?.toString() ?? '')),
//                           DataCell(Text(item['Txn_Machine']?.toString() ?? '')),
//                           DataCell(Text(item['Txn_MID']?.toString() ?? '')),
//                           DataCell(Text(
//                               item['Txn_Date']?.toString().split('T')[0] ??
//                                   '')),
//                           DataCell(
//                               Text(_formatCurrency(item['Cloud_Payment']))),
//                           DataCell(Text(_formatCurrency(item['Cloud_Refund']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Cloud_MRefund']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Paytm_Payment']))),
//                           DataCell(Text(_formatCurrency(item['Paytm_Refund']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Phonepe_Payment']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Phonepe_Refund']))),
//                           DataCell(
//                               Text(_formatCurrency(item['VMSMoney_Payment']))),
//                           DataCell(
//                               Text(_formatCurrency(item['VMSMoney_Refund']))),
//                           DataCell(Text(_formatCurrency(item['Card_Payment']))),
//                           DataCell(Text(_formatCurrency(item['Card_Refund']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Sodexo_Payment']))),
//                           DataCell(
//                               Text(_formatCurrency(item['Sodexo_Refund']))),
//                           DataCell(Text(_formatCurrency(item['HDFC_Payment']))),
//                           DataCell(Text(_formatCurrency(item['HDFC_Refund']))),
//                           DataCell(Text(_formatCurrency(item['CASH_Payment']))),
//                           DataCell(
//                             Container(
//                               padding: const EdgeInsets.symmetric(
//                                   horizontal: 12, vertical: 6),
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     statusColor.withOpacity(0.2),
//                                     statusColor.withOpacity(0.1),
//                                   ],
//                                 ),
//                                 borderRadius: BorderRadius.circular(16),
//                                 border: Border.all(
//                                   color: statusColor.withOpacity(0.3),
//                                 ),
//                               ),
//                               child: Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Icon(
//                                     status == 'Match'
//                                         ? Icons.check_circle_rounded
//                                         : Icons.error_rounded,
//                                     color: statusColor,
//                                     size: 14,
//                                   ),
//                                   const SizedBox(width: 4),
//                                   Text(
//                                     status,
//                                     style: TextStyle(
//                                       color: statusColor,
//                                       fontWeight: FontWeight.bold,
//                                       fontSize: 12,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       );
//                     }).toList(),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatusBar() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             AppTheme.sage.withOpacity(0.1),
//             AppTheme.sage.withOpacity(0.05),
//           ],
//         ),
//         border: Border(
//           top: BorderSide(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: AppTheme.sage.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(
//               _isLoading ? Icons.sync_rounded : Icons.info_rounded,
//               color: AppTheme.sage,
//               size: 16,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               _statusMessage,
//               style: const TextStyle(
//                 fontSize: 14,
//                 color: AppTheme.darkGreen,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//           if (_isLoading)
//             const SizedBox(
//               width: 16,
//               height: 16,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

//2

// import 'package:flutter/material.dart';
// import 'database_service.dart';
// import 'filter_component.dart';

// // Custom Theme Data
// class AppTheme {
//   static const Color sage = Color(0xFF606C38);
//   static const Color darkGreen = Color(0xFF283618);
//   static const Color cream = Color(0xFFFEFAE0);
//   static const Color golden = Color(0xFFDDA15E);
//   static const Color bronze = Color(0xFFBC6C25);
//   static const Color accent = Color(0xFFDDA15E);

//   static ThemeData get theme => ThemeData(
//         useMaterial3: true,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: sage,
//           brightness: Brightness.light,
//           background: cream,
//           surface: Colors.white,
//           primary: sage,
//           secondary: golden,
//         ),
//         scaffoldBackgroundColor: cream,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           foregroundColor: darkGreen,
//           titleTextStyle: TextStyle(
//             color: darkGreen,
//             fontSize: 20,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         cardTheme: CardThemeData(
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           color: Colors.white,
//           shadowColor: darkGreen.withOpacity(0.1),
//         ),
//         elevatedButtonTheme: ElevatedButtonThemeData(
//           style: ElevatedButton.styleFrom(
//             elevation: 0,
//             backgroundColor: bronze,
//             foregroundColor: Colors.white,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           ),
//         ),
//       );
// }

// // Data Integrity Manager - Preserves Original Database Values
// class DataIntegrityManager {
//   static bool showRawData = true;
//   static bool allowOptionalFormatting = false;

//   // Get exact database value without any modification
//   static String getRawCellValue(Map<String, dynamic> record, String key) {
//     final value = record[key];

//     // Return exactly what's in the database
//     if (value == null) return ''; // Empty string, not 'N/A'
//     if (value is String) return value; // Exact string
//     if (value is num) return value.toString(); // Exact number representation
//     if (value is bool) return value.toString(); // true/false

//     // For any other type, return string representation
//     return value.toString();
//   }

//   // Check if field contains monetary amounts
//   static bool isAmountField(String key) {
//     return key.contains('Payment') ||
//         key.contains('Refund') ||
//         key.contains('Amount') ||
//         key.contains('Total');
//   }

//   // Check if field contains dates
//   static bool isDateField(String key) {
//     return key.contains('Date') || key.contains('Time');
//   }

//   // Optional formatting (only when user explicitly enables it)
//   static String getDisplayValue(
//     Map<String, dynamic> record,
//     String key, {
//     double availableWidth = double.infinity,
//   }) {
//     final rawValue = getRawCellValue(record, key);

//     // Always show raw data to preserve integrity
//     if (showRawData || !allowOptionalFormatting) {
//       return rawValue;
//     }

//     // Only add currency symbol if explicitly allowed and is amount field
//     if (allowOptionalFormatting && isAmountField(key) && rawValue.isNotEmpty) {
//       try {
//         // Just add currency symbol, preserve exact number
//         double.parse(rawValue); // Validate it's a number
//         return '₹$rawValue'; // Use original string to preserve precision
//       } catch (e) {
//         return rawValue; // Return original if not a valid number
//       }
//     }

//     return rawValue;
//   }
// }

// // Smart Column Configuration - DATABASE FIELDS ONLY
// class SmartColumn {
//   final String key;
//   final String displayName;
//   final String shortName;
//   final double minWidth;
//   final double idealWidth;
//   final ColumnGroup group;
//   final bool isCore;
//   final TextAlign alignment;
//   final bool isAmount;
//   final Color? groupColor;

//   const SmartColumn({
//     required this.key,
//     required this.displayName,
//     required this.shortName,
//     required this.minWidth,
//     required this.idealWidth,
//     required this.group,
//     this.isCore = false,
//     this.alignment = TextAlign.left,
//     this.isAmount = false,
//     this.groupColor,
//   });
// }

// enum ColumnGroup { core, cloud, paytm, phonepe, vms, card, sodexo, hdfc, cash }

// class DataScreen extends StatefulWidget {
//   const DataScreen({super.key});

//   @override
//   State<DataScreen> createState() => _DataScreenState();
// }

// class _DataScreenState extends State<DataScreen> with TickerProviderStateMixin {
//   bool _isLoading = false;
//   List<dynamic> _reconData = [];
//   List<dynamic> _filteredData = [];
//   String _statusMessage = '';
//   String _searchQuery = '';
//   String _selectedFilter = 'All';
//   int _currentPage = 0;
//   final int _rowsPerPage = 20;

//   // Layout options
//   bool _useCompactMode = false; // Default to standard for better readability
//   bool _useGroupedLayout = true;
//   double _fontScale = 1.0; // Default to normal font size
//   Map<String, bool> _columnVisibility = {};

//   // DATABASE FIELDS ONLY - No synthetic or calculated columns
//   static const List<SmartColumn> _databaseColumns = [
//     // Core Information (actual database fields only)
//     SmartColumn(
//         key: 'Txn_Source',
//         displayName: 'Transaction Source',
//         shortName: 'Source',
//         minWidth: 80,
//         idealWidth: 120,
//         group: ColumnGroup.core,
//         isCore: true),
//     SmartColumn(
//         key: 'Txn_Type',
//         displayName: 'Transaction Type',
//         shortName: 'Type',
//         minWidth: 70,
//         idealWidth: 100,
//         group: ColumnGroup.core,
//         isCore: true),
//     SmartColumn(
//         key: 'Txn_RefNo',
//         displayName: 'Reference Number',
//         shortName: 'RefNo',
//         minWidth: 100,
//         idealWidth: 140,
//         group: ColumnGroup.core,
//         isCore: true),
//     SmartColumn(
//         key: 'Txn_Machine',
//         displayName: 'Machine ID',
//         shortName: 'Machine',
//         minWidth: 80,
//         idealWidth: 120,
//         group: ColumnGroup.core,
//         isCore: true),
//     SmartColumn(
//         key: 'Txn_MID',
//         displayName: 'Merchant ID',
//         shortName: 'MID',
//         minWidth: 70,
//         idealWidth: 100,
//         group: ColumnGroup.core,
//         isCore: true),
//     SmartColumn(
//         key: 'Txn_Date',
//         displayName: 'Transaction Date',
//         shortName: 'Date',
//         minWidth: 100,
//         idealWidth: 140,
//         group: ColumnGroup.core,
//         isCore: true),

//     // Cloud Payments (exact database fields)
//     SmartColumn(
//         key: 'Cloud_Payment',
//         displayName: 'Cloud Payment',
//         shortName: 'Cloud Pay',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.cloud,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF4CAF50)),
//     SmartColumn(
//         key: 'Cloud_Refund',
//         displayName: 'Cloud Refund',
//         shortName: 'Cloud Ref',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.cloud,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF4CAF50)),
//     SmartColumn(
//         key: 'Cloud_MRefund',
//         displayName: 'Cloud Manual Refund',
//         shortName: 'Cloud MRef',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.cloud,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF4CAF50)),

//     // Payment Gateway Fields (exact database fields)
//     SmartColumn(
//         key: 'Paytm_Payment',
//         displayName: 'Paytm Payment',
//         shortName: 'Paytm Pay',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.paytm,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF00BAF2)),
//     SmartColumn(
//         key: 'Paytm_Refund',
//         displayName: 'Paytm Refund',
//         shortName: 'Paytm Ref',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.paytm,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF00BAF2)),
//     SmartColumn(
//         key: 'Phonepe_Payment',
//         displayName: 'PhonePe Payment',
//         shortName: 'PhonePe Pay',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.phonepe,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF6739B7)),
//     SmartColumn(
//         key: 'Phonepe_Refund',
//         displayName: 'PhonePe Refund',
//         shortName: 'PhonePe Ref',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.phonepe,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF6739B7)),
//     SmartColumn(
//         key: 'VMSMoney_Payment',
//         displayName: 'VMS Money Payment',
//         shortName: 'VMS Pay',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.vms,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFFFF9800)),
//     SmartColumn(
//         key: 'VMSMoney_Refund',
//         displayName: 'VMS Money Refund',
//         shortName: 'VMS Ref',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.vms,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFFFF9800)),
//     SmartColumn(
//         key: 'Card_Payment',
//         displayName: 'Card Payment',
//         shortName: 'Card Pay',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.card,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF795548)),
//     SmartColumn(
//         key: 'Card_Refund',
//         displayName: 'Card Refund',
//         shortName: 'Card Ref',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.card,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF795548)),
//     SmartColumn(
//         key: 'Sodexo_Payment',
//         displayName: 'Sodexo Payment',
//         shortName: 'Sodexo Pay',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.sodexo,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFFE91E63)),
//     SmartColumn(
//         key: 'Sodexo_Refund',
//         displayName: 'Sodexo Refund',
//         shortName: 'Sodexo Ref',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.sodexo,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFFE91E63)),
//     SmartColumn(
//         key: 'HDFC_Payment',
//         displayName: 'HDFC Payment',
//         shortName: 'HDFC Pay',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.hdfc,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF1976D2)),
//     SmartColumn(
//         key: 'HDFC_Refund',
//         displayName: 'HDFC Refund',
//         shortName: 'HDFC Ref',
//         minWidth: 90,
//         idealWidth: 120,
//         group: ColumnGroup.hdfc,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF1976D2)),
//     SmartColumn(
//         key: 'CASH_Payment',
//         displayName: 'Cash Payment',
//         shortName: 'Cash',
//         minWidth: 80,
//         idealWidth: 110,
//         group: ColumnGroup.cash,
//         isAmount: true,
//         alignment: TextAlign.right,
//         groupColor: Color(0xFF388E3C)),

//     // REMOVED: Status column - not in database
//     // REMOVED: Any calculated totals - not in database
//   ];

//   // Animation controllers
//   late AnimationController _fadeController;
//   late AnimationController _slideController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//   FilterResults? _currentFilterResults;
//   bool _isFilterInitialized = false;

//   // Filter options
//   final List<String> _filterOptions = [
//     'All',
//     'Payment Only',
//     'Refund Only',
//     'Has Cloud Data',
//     'Has Gateway Data'
//   ];

//   // Statistics (calculated from raw data without modification)
//   Map<String, dynamic> _statistics = {};

//   @override
//   void initState() {
//     super.initState();
//     _initializeAllColumnsVisible();
//     _loadReconData();

//     // Initialize animations
//     _fadeController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _slideController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _fadeController,
//       curve: Curves.easeInOut,
//     ));

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _slideController,
//       curve: Curves.easeOutCubic,
//     ));

//     _fadeController.forward();
//     _slideController.forward();
//   }

//   @override
//   void dispose() {
//     _fadeController.dispose();
//     _slideController.dispose();
//     super.dispose();
//   }

//   // Initialize with ALL columns visible by default
//   void _initializeAllColumnsVisible() {
//     for (var column in _databaseColumns) {
//       _columnVisibility[column.key] = true;
//     }
//   }

//   // Get visible columns based on user selection
//   List<SmartColumn> get _visibleColumns {
//     return _databaseColumns
//         .where((col) => _columnVisibility[col.key] == true)
//         .toList();
//   }

//   // Calculate dynamic column widths based on screen size
//   List<double> _calculateColumnWidths(double screenWidth) {
//     final visibleCols = _visibleColumns;
//     final availableWidth = screenWidth - 40;

//     final totalMinWidth =
//         visibleCols.fold<double>(0, (sum, col) => sum + col.minWidth);

//     if (totalMinWidth <= availableWidth) {
//       final totalIdealWidth =
//           visibleCols.fold<double>(0, (sum, col) => sum + col.idealWidth);

//       if (totalIdealWidth <= availableWidth) {
//         return visibleCols.map((col) => col.idealWidth).toList();
//       } else {
//         final scaleFactor = (availableWidth - totalMinWidth) /
//             (totalIdealWidth - totalMinWidth);
//         return visibleCols
//             .map((col) =>
//                 col.minWidth + (col.idealWidth - col.minWidth) * scaleFactor)
//             .toList();
//       }
//     } else {
//       // Reduce font scale only if absolutely necessary
//       setState(() {
//         _fontScale = (availableWidth / totalMinWidth * 0.9).clamp(0.7, 1.0);
//       });
//       return visibleCols.map((col) => col.minWidth).toList();
//     }
//   }

//   void _handleFilterChanged(FilterResults results) {
//     if (mounted) {
//       setState(() {
//         _filteredData = results.filteredData;
//         _currentFilterResults = results;
//         _currentPage = 0;
//         _isFilterInitialized = true;
//       });
//     }
//   }

//   // Load reconciliation data from database
//   Future<void> _loadReconData() async {
//     setState(() {
//       _isLoading = true;
//       _statusMessage = 'Loading reconciliation data...';
//     });

//     try {
//       final response = await DatabaseService.getReconSummary();
//       if (response['status'] == 'success') {
//         setState(() {
//           _reconData = response['data'] ?? [];
//           _filteredData = List.from(_reconData);
//           _statusMessage =
//               'Data loaded successfully (${_reconData.length} records)';
//         });
//         _calculateStatistics();
//         _applyFilters();
//       } else {
//         setState(() {
//           _statusMessage = 'Failed to load data: ${response['error']}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _statusMessage = 'Error loading data: $e';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   // Calculate statistics from raw data (no data modification)
//   void _calculateStatistics() {
//     if (_reconData.isEmpty) return;

//     int totalTransactions = _reconData.length;
//     int recordsWithCloudData = 0;
//     int recordsWithGatewayData = 0;
//     int recordsWithBothData = 0;

//     for (var record in _reconData) {
//       bool hasCloudData = _hasNonZeroValue(record['Cloud_Payment']) ||
//           _hasNonZeroValue(record['Cloud_Refund']) ||
//           _hasNonZeroValue(record['Cloud_MRefund']);

//       bool hasGatewayData = _hasNonZeroValue(record['Paytm_Payment']) ||
//           _hasNonZeroValue(record['Phonepe_Payment']) ||
//           _hasNonZeroValue(record['VMSMoney_Payment']) ||
//           _hasNonZeroValue(record['Card_Payment']) ||
//           _hasNonZeroValue(record['Sodexo_Payment']) ||
//           _hasNonZeroValue(record['HDFC_Payment']) ||
//           _hasNonZeroValue(record['CASH_Payment']) ||
//           _hasNonZeroValue(record['Paytm_Refund']) ||
//           _hasNonZeroValue(record['Phonepe_Refund']) ||
//           _hasNonZeroValue(record['VMSMoney_Refund']) ||
//           _hasNonZeroValue(record['Card_Refund']) ||
//           _hasNonZeroValue(record['Sodexo_Refund']) ||
//           _hasNonZeroValue(record['HDFC_Refund']);

//       if (hasCloudData) recordsWithCloudData++;
//       if (hasGatewayData) recordsWithGatewayData++;
//       if (hasCloudData && hasGatewayData) recordsWithBothData++;
//     }

//     setState(() {
//       _statistics = {
//         'totalTransactions': totalTransactions,
//         'recordsWithCloudData': recordsWithCloudData,
//         'recordsWithGatewayData': recordsWithGatewayData,
//         'recordsWithBothData': recordsWithBothData,
//         'cloudDataPercentage': totalTransactions > 0
//             ? (recordsWithCloudData / totalTransactions * 100)
//             : 0,
//         'gatewayDataPercentage': totalTransactions > 0
//             ? (recordsWithGatewayData / totalTransactions * 100)
//             : 0,
//       };
//     });
//   }

//   // Helper method to check if a value exists and is non-zero (without type conversion)
//   bool _hasNonZeroValue(dynamic value) {
//     if (value == null) return false;
//     if (value == '') return false;
//     if (value == '0') return false;
//     if (value == 0) return false;
//     if (value == 0.0) return false;
//     return true;
//   }

//   // Apply search and filter (without data modification)
//   void _applyFilters() {
//     List<dynamic> filtered = List.from(_reconData);

//     if (_searchQuery.isNotEmpty) {
//       filtered = filtered.where((record) {
//         // Search in exact database values
//         final refNo = DataIntegrityManager.getRawCellValue(record, 'Txn_RefNo');
//         final machine =
//             DataIntegrityManager.getRawCellValue(record, 'Txn_Machine');
//         final mid = DataIntegrityManager.getRawCellValue(record, 'Txn_MID');
//         final source =
//             DataIntegrityManager.getRawCellValue(record, 'Txn_Source');

//         return refNo.toLowerCase().contains(_searchQuery.toLowerCase()) ||
//             machine.toLowerCase().contains(_searchQuery.toLowerCase()) ||
//             mid.toLowerCase().contains(_searchQuery.toLowerCase()) ||
//             source.toLowerCase().contains(_searchQuery.toLowerCase());
//       }).toList();
//     }

//     switch (_selectedFilter) {
//       case 'Payment Only':
//         filtered = filtered.where((record) {
//           return _hasNonZeroValue(record['Cloud_Payment']) ||
//               _hasNonZeroValue(record['Paytm_Payment']) ||
//               _hasNonZeroValue(record['Phonepe_Payment']) ||
//               _hasNonZeroValue(record['VMSMoney_Payment']) ||
//               _hasNonZeroValue(record['Card_Payment']) ||
//               _hasNonZeroValue(record['Sodexo_Payment']) ||
//               _hasNonZeroValue(record['HDFC_Payment']) ||
//               _hasNonZeroValue(record['CASH_Payment']);
//         }).toList();
//         break;
//       case 'Refund Only':
//         filtered = filtered.where((record) {
//           return _hasNonZeroValue(record['Cloud_Refund']) ||
//               _hasNonZeroValue(record['Cloud_MRefund']) ||
//               _hasNonZeroValue(record['Paytm_Refund']) ||
//               _hasNonZeroValue(record['Phonepe_Refund']) ||
//               _hasNonZeroValue(record['VMSMoney_Refund']) ||
//               _hasNonZeroValue(record['Card_Refund']) ||
//               _hasNonZeroValue(record['Sodexo_Refund']) ||
//               _hasNonZeroValue(record['HDFC_Refund']);
//         }).toList();
//         break;
//       case 'Has Cloud Data':
//         filtered = filtered.where((record) {
//           return _hasNonZeroValue(record['Cloud_Payment']) ||
//               _hasNonZeroValue(record['Cloud_Refund']) ||
//               _hasNonZeroValue(record['Cloud_MRefund']);
//         }).toList();
//         break;
//       case 'Has Gateway Data':
//         filtered = filtered.where((record) {
//           return _hasNonZeroValue(record['Paytm_Payment']) ||
//               _hasNonZeroValue(record['Phonepe_Payment']) ||
//               _hasNonZeroValue(record['VMSMoney_Payment']) ||
//               _hasNonZeroValue(record['Card_Payment']) ||
//               _hasNonZeroValue(record['Sodexo_Payment']) ||
//               _hasNonZeroValue(record['HDFC_Payment']) ||
//               _hasNonZeroValue(record['CASH_Payment']) ||
//               _hasNonZeroValue(record['Paytm_Refund']) ||
//               _hasNonZeroValue(record['Phonepe_Refund']) ||
//               _hasNonZeroValue(record['VMSMoney_Refund']) ||
//               _hasNonZeroValue(record['Card_Refund']) ||
//               _hasNonZeroValue(record['Sodexo_Refund']) ||
//               _hasNonZeroValue(record['HDFC_Refund']);
//         }).toList();
//         break;
//     }

//     setState(() {
//       _filteredData = filtered;
//       _currentPage = 0;
//     });
//   }

//   List<dynamic> _getCurrentPageData() {
//     int startIndex = _currentPage * _rowsPerPage;
//     int endIndex = (startIndex + _rowsPerPage).clamp(0, _filteredData.length);
//     return _filteredData.sublist(startIndex, endIndex);
//   }

//   int _getTotalPages() {
//     return (_filteredData.length / _rowsPerPage).ceil();
//   }

//   // Get cell value with data integrity preserved
//   String _getCellValue(Map<String, dynamic> record, String key, double width) {
//     // Use DataIntegrityManager to preserve exact database values
//     return DataIntegrityManager.getDisplayValue(
//       record,
//       key,
//       availableWidth: width,
//     );
//   }

//   // Get text color (no status calculations)
//   Color _getTextColor(Map<String, dynamic> record, String key) {
//     return AppTheme.darkGreen; // Consistent color for all data
//   }

//   // Show advanced column customization
//   void _showAdvancedColumnCustomization() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             Map<ColumnGroup, List<SmartColumn>> groupedColumns = {};
//             for (var col in _databaseColumns) {
//               groupedColumns.putIfAbsent(col.group, () => []).add(col);
//             }

//             return AlertDialog(
//               backgroundColor: Colors.white,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16)),
//               title: Row(
//                 children: [
//                   Icon(Icons.tune_rounded, color: AppTheme.sage),
//                   const SizedBox(width: 12),
//                   const Text(
//                     'Column & Data Integrity Settings',
//                     style: TextStyle(
//                         color: AppTheme.darkGreen, fontWeight: FontWeight.bold),
//                   ),
//                 ],
//               ),
//               content: Container(
//                 width: double.maxFinite,
//                 constraints: const BoxConstraints(maxHeight: 600),
//                 child: Column(
//                   children: [
//                     // Data Integrity Settings
//                     Card(
//                       color: Colors.orange.withOpacity(0.1),
//                       child: Padding(
//                         padding: const EdgeInsets.all(12),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 Icon(Icons.security, color: Colors.orange),
//                                 const SizedBox(width: 8),
//                                 Text(
//                                   'Data Integrity Settings',
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.orange.shade700,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 8),
//                             SwitchListTile(
//                               title: Text('Show Raw Database Values',
//                                   style: TextStyle(fontSize: 14)),
//                               subtitle: Text(
//                                   'Display exact values from database without any formatting',
//                                   style: TextStyle(fontSize: 12)),
//                               value: DataIntegrityManager.showRawData,
//                               onChanged: (value) {
//                                 setDialogState(() {
//                                   DataIntegrityManager.showRawData = value;
//                                   DataIntegrityManager.allowOptionalFormatting =
//                                       !value;
//                                 });
//                               },
//                               activeColor: Colors.green,
//                               dense: true,
//                             ),
//                             if (!DataIntegrityManager.showRawData)
//                               SwitchListTile(
//                                 title: Text('Allow Currency Symbol',
//                                     style: TextStyle(fontSize: 14)),
//                                 subtitle: Text(
//                                     'Add ₹ symbol to amount fields (preserves exact values)',
//                                     style: TextStyle(fontSize: 12)),
//                                 value: DataIntegrityManager
//                                     .allowOptionalFormatting,
//                                 onChanged: (value) {
//                                   setDialogState(() {
//                                     DataIntegrityManager
//                                         .allowOptionalFormatting = value;
//                                   });
//                                 },
//                                 activeColor: Colors.blue,
//                                 dense: true,
//                               ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 8),

//                     // Display Settings
//                     Card(
//                       color: AppTheme.sage.withOpacity(0.1),
//                       child: Padding(
//                         padding: const EdgeInsets.all(12),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Display Settings',
//                               style: TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   color: AppTheme.darkGreen),
//                             ),
//                             SwitchListTile(
//                               title: Text('Compact Mode',
//                                   style: TextStyle(fontSize: 14)),
//                               subtitle: Text('Tighter spacing for more data',
//                                   style: TextStyle(fontSize: 12)),
//                               value: _useCompactMode,
//                               onChanged: (value) =>
//                                   setDialogState(() => _useCompactMode = value),
//                               activeColor: AppTheme.sage,
//                               dense: true,
//                             ),
//                             SwitchListTile(
//                               title: Text('Grouped Layout',
//                                   style: TextStyle(fontSize: 14)),
//                               subtitle: Text('Color-coded column groups',
//                                   style: TextStyle(fontSize: 12)),
//                               value: _useGroupedLayout,
//                               onChanged: (value) => setDialogState(
//                                   () => _useGroupedLayout = value),
//                               activeColor: AppTheme.sage,
//                               dense: true,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 8),

//                     // Quick actions
//                     Row(
//                       children: [
//                         Expanded(
//                           child: ElevatedButton.icon(
//                             onPressed: () {
//                               setDialogState(() {
//                                 for (var col in _databaseColumns) {
//                                   _columnVisibility[col.key] = true;
//                                 }
//                               });
//                             },
//                             icon: Icon(Icons.select_all, size: 16),
//                             label: Text('Show All',
//                                 style: TextStyle(fontSize: 12)),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: AppTheme.sage,
//                               foregroundColor: Colors.white,
//                               padding: EdgeInsets.symmetric(
//                                   horizontal: 8, vertical: 4),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: OutlinedButton.icon(
//                             onPressed: () {
//                               setDialogState(() {
//                                 for (var col in _databaseColumns) {
//                                   _columnVisibility[col.key] = col.isCore;
//                                 }
//                               });
//                             },
//                             icon: Icon(Icons.clear_all, size: 16),
//                             label: Text('Core Only',
//                                 style: TextStyle(fontSize: 12)),
//                             style: OutlinedButton.styleFrom(
//                               foregroundColor: AppTheme.sage,
//                               padding: EdgeInsets.symmetric(
//                                   horizontal: 8, vertical: 4),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),

//                     // Grouped column selection
//                     Expanded(
//                       child: ListView(
//                         children: groupedColumns.entries.map((entry) {
//                           final group = entry.key;
//                           final columns = entry.value;
//                           final groupName =
//                               group.toString().split('.').last.toUpperCase();
//                           final groupColor =
//                               columns.first.groupColor ?? AppTheme.sage;

//                           return Card(
//                             margin: const EdgeInsets.only(bottom: 8),
//                             elevation: 0,
//                             color: groupColor.withOpacity(0.1),
//                             child: ExpansionTile(
//                               title: Row(
//                                 children: [
//                                   Container(
//                                     width: 12,
//                                     height: 12,
//                                     decoration: BoxDecoration(
//                                       color: groupColor,
//                                       borderRadius: BorderRadius.circular(6),
//                                     ),
//                                   ),
//                                   const SizedBox(width: 8),
//                                   Text(
//                                     groupName,
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       fontSize: 14,
//                                       color: AppTheme.darkGreen,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               children: columns.map((column) {
//                                 final isVisible =
//                                     _columnVisibility[column.key] ?? true;
//                                 return CheckboxListTile(
//                                   title: Text(
//                                     column.displayName,
//                                     style: TextStyle(
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.w500,
//                                       color: column.isCore
//                                           ? AppTheme.darkGreen
//                                           : AppTheme.sage,
//                                     ),
//                                   ),
//                                   subtitle: Text(
//                                     'Database Field: ${column.key}',
//                                     style: TextStyle(
//                                         fontSize: 11,
//                                         color: groupColor.withOpacity(0.8)),
//                                   ),
//                                   value: isVisible,
//                                   onChanged: column.isCore
//                                       ? null
//                                       : (bool? value) {
//                                           setDialogState(() {
//                                             _columnVisibility[column.key] =
//                                                 value ?? false;
//                                           });
//                                         },
//                                   activeColor: groupColor,
//                                   checkColor: Colors.white,
//                                   dense: true,
//                                 );
//                               }).toList(),
//                             ),
//                           );
//                         }).toList(),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () {
//                     setDialogState(() {
//                       _initializeAllColumnsVisible();
//                       _useCompactMode = false;
//                       _useGroupedLayout = true;
//                       DataIntegrityManager.showRawData = true;
//                       DataIntegrityManager.allowOptionalFormatting = false;
//                     });
//                   },
//                   child: Text('Reset All',
//                       style: TextStyle(color: AppTheme.sage.withOpacity(0.7))),
//                 ),
//                 ElevatedButton(
//                   onPressed: () {
//                     setState(() {
//                       // Apply all changes and refresh display
//                     });
//                     Navigator.of(context).pop();
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.sage,
//                     foregroundColor: Colors.white,
//                   ),
//                   child: const Text('Apply Changes'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Theme(
//       data: AppTheme.theme,
//       child: Scaffold(
//         backgroundColor: AppTheme.cream,
//         appBar: AppBar(
//           title: const Text('Reconciliation Data'),
//           actions: [
//             // Data integrity indicator
//             Container(
//               margin: const EdgeInsets.only(right: 8),
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//               decoration: BoxDecoration(
//                 color: DataIntegrityManager.showRawData
//                     ? Colors.green.withOpacity(0.2)
//                     : Colors.orange.withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     DataIntegrityManager.showRawData
//                         ? Icons.security
//                         : Icons.format_paint,
//                     color: DataIntegrityManager.showRawData
//                         ? Colors.green
//                         : Colors.orange,
//                     size: 16,
//                   ),
//                   const SizedBox(width: 4),
//                   Text(
//                     DataIntegrityManager.showRawData ? 'RAW' : 'FORMATTED',
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.bold,
//                       color: DataIntegrityManager.showRawData
//                           ? Colors.green
//                           : Colors.orange,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             // Font size toggle
//             IconButton(
//               icon: Icon(_fontScale < 0.9 ? Icons.zoom_in : Icons.zoom_out),
//               onPressed: () {
//                 setState(() {
//                   _fontScale = _fontScale < 0.9 ? 1.0 : 0.8;
//                 });
//               },
//               tooltip: 'Toggle Font Size',
//             ),
//             // Layout mode toggle
//             IconButton(
//               icon: Icon(_useCompactMode
//                   ? Icons.view_comfortable
//                   : Icons.view_compact),
//               onPressed: () {
//                 setState(() {
//                   _useCompactMode = !_useCompactMode;
//                 });
//               },
//               tooltip: 'Toggle Layout Mode',
//             ),
//             // Column customization
//             IconButton(
//               icon: const Icon(Icons.tune_rounded),
//               onPressed: _showAdvancedColumnCustomization,
//               tooltip: 'Customize Columns & Data Display',
//             ),
//             IconButton(
//               icon: const Icon(Icons.refresh_rounded),
//               onPressed: _isLoading ? null : _loadReconData,
//               tooltip: 'Refresh Data',
//             ),
//           ],
//         ),
//         body: FadeTransition(
//           opacity: _fadeAnimation,
//           child: SlideTransition(
//             position: _slideAnimation,
//             child: Column(
//               children: [
//                 // Filter Component
//                 if (_reconData.isNotEmpty)
//                   FilterComponent(
//                     originalData: _reconData,
//                     onFilterChanged: _handleFilterChanged,
//                   ),

//                 // Smart Controls Bar
//                 if (_filteredData.isNotEmpty && _isFilterInitialized)
//                   _buildSmartControlsBar(),

//                 // Data Table
//                 Expanded(
//                   child: _isLoading
//                       ? _buildLoadingState()
//                       : (_filteredData.isEmpty && _isFilterInitialized)
//                           ? _buildEmptyState()
//                           : _reconData.isNotEmpty && !_isFilterInitialized
//                               ? _buildInitializingState()
//                               : _buildDataTable(),
//                 ),

//                 // Enhanced Status Bar
//                 _buildEnhancedStatusBar(),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSmartControlsBar() {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Colors.white, AppTheme.cream.withOpacity(0.3)],
//         ),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: AppTheme.sage.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.table_rows, color: AppTheme.sage, size: 14),
//                     const SizedBox(width: 6),
//                     Text(
//                       '${_getCurrentPageData().length}/${_filteredData.length}',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: AppTheme.darkGreen,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: AppTheme.golden.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.view_column, color: AppTheme.golden, size: 14),
//                     const SizedBox(width: 6),
//                     Text(
//                       '${_visibleColumns.length} cols',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w600,
//                         color: AppTheme.darkGreen,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const Spacer(),
//               if (_getTotalPages() > 1)
//                 Container(
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         AppTheme.sage.withOpacity(0.1),
//                         AppTheme.sage.withOpacity(0.05),
//                       ],
//                     ),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       IconButton(
//                         onPressed: _currentPage > 0
//                             ? () => setState(() => _currentPage--)
//                             : null,
//                         icon: const Icon(Icons.chevron_left, size: 18),
//                         color: AppTheme.sage,
//                         padding: const EdgeInsets.all(4),
//                         constraints:
//                             const BoxConstraints(minWidth: 32, minHeight: 32),
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 8),
//                         child: Text(
//                           '${_currentPage + 1}/${_getTotalPages()}',
//                           style: const TextStyle(
//                             fontWeight: FontWeight.w600,
//                             color: AppTheme.darkGreen,
//                             fontSize: 11,
//                           ),
//                         ),
//                       ),
//                       IconButton(
//                         onPressed: _currentPage < _getTotalPages() - 1
//                             ? () => setState(() => _currentPage++)
//                             : null,
//                         icon: const Icon(Icons.chevron_right, size: 18),
//                         color: AppTheme.sage,
//                         padding: const EdgeInsets.all(4),
//                         constraints:
//                             const BoxConstraints(minWidth: 32, minHeight: 32),
//                       ),
//                     ],
//                   ),
//                 ),
//             ],
//           ),

//           // Data integrity indicator
//           if (DataIntegrityManager.showRawData || _useCompactMode)
//             Container(
//               margin: const EdgeInsets.only(top: 8),
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//               decoration: BoxDecoration(
//                 color: DataIntegrityManager.showRawData
//                     ? Colors.green.withOpacity(0.1)
//                     : AppTheme.bronze.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(6),
//                 border: Border.all(
//                     color: DataIntegrityManager.showRawData
//                         ? Colors.green.withOpacity(0.3)
//                         : AppTheme.bronze.withOpacity(0.3)),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                       DataIntegrityManager.showRawData
//                           ? Icons.security
//                           : Icons.compress,
//                       color: DataIntegrityManager.showRawData
//                           ? Colors.green
//                           : AppTheme.bronze,
//                       size: 12),
//                   const SizedBox(width: 4),
//                   Text(
//                     DataIntegrityManager.showRawData
//                         ? 'Raw Database Values Displayed'
//                         : 'Compact Mode Active',
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.bold,
//                       color: DataIntegrityManager.showRawData
//                           ? Colors.green
//                           : AppTheme.bronze,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDataTable() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final columnWidths = _calculateColumnWidths(constraints.maxWidth);

//         return Container(
//           margin: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(
//                 color: AppTheme.darkGreen.withOpacity(0.1),
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Column(
//             children: [
//               // Header with data integrity info
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [
//                       AppTheme.sage.withOpacity(0.15),
//                       AppTheme.sage.withOpacity(0.05),
//                     ],
//                   ),
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(16),
//                     topRight: Radius.circular(16),
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         Icon(Icons.table_view_rounded,
//                             color: AppTheme.sage, size: 20),
//                         const SizedBox(width: 12),
//                         Text(
//                           'Database Transaction Records',
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 16,
//                             color: AppTheme.darkGreen,
//                           ),
//                         ),
//                         const Spacer(),
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 8, vertical: 4),
//                           decoration: BoxDecoration(
//                             color: DataIntegrityManager.showRawData
//                                 ? Colors.green.withOpacity(0.2)
//                                 : Colors.orange.withOpacity(0.2),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Icon(
//                                 DataIntegrityManager.showRawData
//                                     ? Icons.verified_user
//                                     : Icons.format_paint,
//                                 color: DataIntegrityManager.showRawData
//                                     ? Colors.green
//                                     : Colors.orange,
//                                 size: 14,
//                               ),
//                               const SizedBox(width: 4),
//                               Text(
//                                 DataIntegrityManager.showRawData
//                                     ? 'Data Integrity ON'
//                                     : 'Formatting ON',
//                                 style: TextStyle(
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.bold,
//                                   color: DataIntegrityManager.showRawData
//                                       ? Colors.green
//                                       : Colors.orange,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),

//                     // Group color legend
//                     if (_useGroupedLayout) ...[
//                       const SizedBox(height: 12),
//                       SingleChildScrollView(
//                         scrollDirection: Axis.horizontal,
//                         child: Row(
//                           children: ColumnGroup.values
//                               .where((group) => _visibleColumns
//                                   .any((col) => col.group == group))
//                               .map((group) {
//                             final groupCols = _visibleColumns
//                                 .where((col) => col.group == group)
//                                 .toList();
//                             if (groupCols.isEmpty)
//                               return const SizedBox.shrink();

//                             final groupColor =
//                                 groupCols.first.groupColor ?? AppTheme.sage;
//                             final groupName = group.toString().split('.').last;

//                             return Container(
//                               margin: const EdgeInsets.only(right: 8),
//                               padding: const EdgeInsets.symmetric(
//                                   horizontal: 6, vertical: 2),
//                               decoration: BoxDecoration(
//                                 color: groupColor.withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(6),
//                                 border: Border.all(
//                                     color: groupColor.withOpacity(0.3)),
//                               ),
//                               child: Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Container(
//                                     width: 8,
//                                     height: 8,
//                                     decoration: BoxDecoration(
//                                       color: groupColor,
//                                       borderRadius: BorderRadius.circular(4),
//                                     ),
//                                   ),
//                                   const SizedBox(width: 4),
//                                   Text(
//                                     groupName.toUpperCase(),
//                                     style: TextStyle(
//                                       fontSize: 9,
//                                       fontWeight: FontWeight.bold,
//                                       color: groupColor,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           }).toList(),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),

//               // Data table with preserved data integrity
//               Expanded(
//                 child: SingleChildScrollView(
//                   child: Theme(
//                     data: Theme.of(context).copyWith(
//                       dataTableTheme: DataTableThemeData(
//                         headingRowHeight: _useCompactMode ? 35 : 45,
//                         dataRowHeight: _useCompactMode ? 32 : 40,
//                         columnSpacing: _useCompactMode ? 6 : 10,
//                         horizontalMargin: _useCompactMode ? 10 : 16,
//                         headingTextStyle: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           color: AppTheme.darkGreen,
//                           fontSize: (12 * _fontScale).clamp(9, 16),
//                         ),
//                         dataTextStyle: TextStyle(
//                           color: AppTheme.darkGreen,
//                           fontSize: (11 * _fontScale).clamp(8, 14),
//                         ),
//                       ),
//                     ),
//                     child: DataTable(
//                       columnSpacing: _useCompactMode ? 6 : 10,
//                       horizontalMargin: _useCompactMode ? 10 : 16,
//                       headingRowHeight: _useCompactMode ? 35 : 45,
//                       dataRowHeight: _useCompactMode ? 32 : 40,
//                       columns: _visibleColumns.asMap().entries.map((entry) {
//                         final index = entry.key;
//                         final column = entry.value;
//                         final width = columnWidths[index];

//                         return DataColumn(
//                           label: Container(
//                             width: width,
//                             padding: const EdgeInsets.symmetric(vertical: 4),
//                             decoration: _useGroupedLayout &&
//                                     column.groupColor != null
//                                 ? BoxDecoration(
//                                     gradient: LinearGradient(
//                                       colors: [
//                                         column.groupColor!.withOpacity(0.1),
//                                         column.groupColor!.withOpacity(0.05),
//                                       ],
//                                     ),
//                                     borderRadius: BorderRadius.circular(4),
//                                     border: Border.all(
//                                       color:
//                                           column.groupColor!.withOpacity(0.2),
//                                     ),
//                                   )
//                                 : null,
//                             child: Text(
//                               width < column.idealWidth * 0.8
//                                   ? column.shortName
//                                   : column.displayName,
//                               style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: (12 * _fontScale).clamp(9, 16),
//                                 color: _useGroupedLayout &&
//                                         column.groupColor != null
//                                     ? column.groupColor
//                                     : AppTheme.darkGreen,
//                               ),
//                               textAlign: column.alignment,
//                               overflow: TextOverflow.visible,
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                       rows: _getCurrentPageData().map<DataRow>((record) {
//                         return DataRow(
//                           cells: _visibleColumns.asMap().entries.map((entry) {
//                             final index = entry.key;
//                             final column = entry.value;
//                             final width = columnWidths[index];
//                             final cellValue =
//                                 _getCellValue(record, column.key, width);
//                             final textColor = _getTextColor(record, column.key);

//                             return DataCell(
//                               Container(
//                                 width: width,
//                                 padding: EdgeInsets.symmetric(
//                                   vertical: _useCompactMode ? 4 : 6,
//                                   horizontal: 4,
//                                 ),
//                                 decoration: _useGroupedLayout &&
//                                         column.groupColor != null
//                                     ? BoxDecoration(
//                                         gradient: LinearGradient(
//                                           colors: [
//                                             column.groupColor!
//                                                 .withOpacity(0.02),
//                                             column.groupColor!
//                                                 .withOpacity(0.01),
//                                           ],
//                                         ),
//                                         borderRadius: BorderRadius.circular(3),
//                                       )
//                                     : null,
//                                 child: Text(
//                                   cellValue,
//                                   style: TextStyle(
//                                     color: textColor,
//                                     fontSize: (11 * _fontScale).clamp(8, 14),
//                                     fontWeight: column.isAmount
//                                         ? FontWeight.w600
//                                         : FontWeight.normal,
//                                     fontFamily:
//                                         'monospace', // For consistent number alignment
//                                   ),
//                                   textAlign: column.alignment,
//                                   overflow: TextOverflow.visible,
//                                 ),
//                               ),
//                             );
//                           }).toList(),
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

// // Enhanced Loading State
//   Widget _buildLoadingState() {
//     return Container(
//       height: 300,
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     AppTheme.sage.withOpacity(0.1),
//                     AppTheme.sage.withOpacity(0.05),
//                   ],
//                 ),
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
//               ),
//               child: Column(
//                 children: [
//                   SizedBox(
//                     width: 40,
//                     height: 40,
//                     child: CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//                       strokeWidth: 3,
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     'Loading Database Records...',
//                     style: const TextStyle(
//                       color: AppTheme.sage,
//                       fontWeight: FontWeight.w600,
//                       fontSize: 16,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 color: Colors.green.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.green.withOpacity(0.3)),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.security, color: Colors.green, size: 16),
//                   const SizedBox(width: 8),
//                   Text(
//                     'Data integrity preserved - No modifications applied',
//                     style: TextStyle(
//                       color: Colors.green.shade700,
//                       fontSize: 12,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Enhanced Initializing State
//   Widget _buildInitializingState() {
//     return Center(
//       child: Container(
//         margin: const EdgeInsets.all(32),
//         padding: const EdgeInsets.all(32),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Colors.white,
//               AppTheme.cream.withOpacity(0.5),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     AppTheme.sage.withOpacity(0.1),
//                     AppTheme.sage.withOpacity(0.05),
//                   ],
//                 ),
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Column(
//                 children: [
//                   SizedBox(
//                     width: 32,
//                     height: 32,
//                     child: CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//                       strokeWidth: 2,
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   Icon(Icons.filter_list, color: AppTheme.sage, size: 24),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),
//             Text(
//               'Initializing Data Filters...',
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: AppTheme.darkGreen,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Preparing ${_databaseColumns.length} database columns',
//               style: TextStyle(
//                 fontSize: 14,
//                 color: AppTheme.sage.withOpacity(0.8),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Enhanced Empty State
//   Widget _buildEmptyState() {
//     return Center(
//       child: Container(
//         margin: const EdgeInsets.all(32),
//         padding: const EdgeInsets.all(32),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Colors.white,
//               AppTheme.cream.withOpacity(0.5),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(24),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     AppTheme.sage.withOpacity(0.1),
//                     AppTheme.sage.withOpacity(0.05),
//                   ],
//                 ),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Icon(
//                 Icons.search_off_rounded,
//                 size: 64,
//                 color: AppTheme.sage,
//               ),
//             ),
//             const SizedBox(height: 24),
//             Text(
//               'No matching records found',
//               style: const TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: AppTheme.darkGreen,
//               ),
//             ),
//             const SizedBox(height: 12),
//             Text(
//               'Try adjusting your search criteria or filters\nAll ${_databaseColumns.length} database columns are available',
//               style: TextStyle(
//                 fontSize: 14,
//                 color: AppTheme.sage.withOpacity(0.8),
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 20),
//             Wrap(
//               spacing: 12,
//               children: [
//                 ElevatedButton.icon(
//                   onPressed: () {
//                     setState(() {
//                       _searchQuery = '';
//                       _selectedFilter = 'All';
//                     });
//                     _applyFilters();
//                   },
//                   icon: const Icon(Icons.clear_all_rounded, size: 18),
//                   label: const Text('Clear Filters'),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.sage,
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 20, vertical: 12),
//                   ),
//                 ),
//                 OutlinedButton.icon(
//                   onPressed: _showAdvancedColumnCustomization,
//                   icon: const Icon(Icons.tune_rounded, size: 18),
//                   label: const Text('Customize View'),
//                   style: OutlinedButton.styleFrom(
//                     foregroundColor: AppTheme.sage,
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 20, vertical: 12),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Enhanced Status Bar with Data Integrity Info
//   Widget _buildEnhancedStatusBar() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             AppTheme.sage.withOpacity(0.1),
//             AppTheme.sage.withOpacity(0.05),
//           ],
//         ),
//         border: Border(
//           top: BorderSide(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//       ),
//       child: Wrap(
//         alignment: WrapAlignment.spaceBetween,
//         crossAxisAlignment: WrapCrossAlignment.center,
//         spacing: 16,
//         runSpacing: 8,
//         children: [
//           // Status info
//           Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: AppTheme.sage.withOpacity(0.15),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Icon(
//                   _isLoading ? Icons.sync_rounded : Icons.table_view,
//                   color: AppTheme.sage,
//                   size: 16,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Flexible(
//                 child: Text(
//                   _statusMessage,
//                   style: const TextStyle(
//                     fontSize: 14,
//                     color: AppTheme.darkGreen,
//                     fontWeight: FontWeight.w500,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//             ],
//           ),

//           // Database Statistics and Data Integrity Indicators
//           if (_statistics.isNotEmpty && !_isLoading)
//             Wrap(
//               spacing: 12,
//               runSpacing: 8,
//               children: [
//                 // Data integrity status
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         (DataIntegrityManager.showRawData
//                                 ? Colors.green
//                                 : Colors.orange)
//                             .withOpacity(0.1),
//                         (DataIntegrityManager.showRawData
//                                 ? Colors.green
//                                 : Colors.orange)
//                             .withOpacity(0.05),
//                       ],
//                     ),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(
//                         color: (DataIntegrityManager.showRawData
//                                 ? Colors.green
//                                 : Colors.orange)
//                             .withOpacity(0.3)),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         DataIntegrityManager.showRawData
//                             ? Icons.verified_user
//                             : Icons.format_paint,
//                         color: DataIntegrityManager.showRawData
//                             ? Colors.green
//                             : Colors.orange,
//                         size: 14,
//                       ),
//                       const SizedBox(width: 6),
//                       Text(
//                         DataIntegrityManager.showRawData
//                             ? 'Raw Data'
//                             : 'Formatted',
//                         style: TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: DataIntegrityManager.showRawData
//                               ? Colors.green
//                               : Colors.orange,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 // Cloud data percentage
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         AppTheme.sage.withOpacity(0.1),
//                         AppTheme.sage.withOpacity(0.05),
//                       ],
//                     ),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.cloud_outlined,
//                           color: AppTheme.sage, size: 14),
//                       const SizedBox(width: 6),
//                       Text(
//                         'Cloud: ${_statistics['cloudDataPercentage']?.toStringAsFixed(1) ?? '0'}%',
//                         style: const TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: AppTheme.darkGreen,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 // Gateway data percentage
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         AppTheme.golden.withOpacity(0.1),
//                         AppTheme.golden.withOpacity(0.05),
//                       ],
//                     ),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: AppTheme.golden.withOpacity(0.3)),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.payment, color: AppTheme.golden, size: 14),
//                       const SizedBox(width: 6),
//                       Text(
//                         'Gateway: ${_statistics['gatewayDataPercentage']?.toStringAsFixed(1) ?? '0'}%',
//                         style: const TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: AppTheme.darkGreen,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 // Column info
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         AppTheme.bronze.withOpacity(0.1),
//                         AppTheme.bronze.withOpacity(0.05),
//                       ],
//                     ),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: AppTheme.bronze.withOpacity(0.3)),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.view_column, color: AppTheme.bronze, size: 14),
//                       const SizedBox(width: 6),
//                       Text(
//                         '${_visibleColumns.length}/${_databaseColumns.length}',
//                         style: const TextStyle(
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                           color: AppTheme.darkGreen,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 // Font scale indicator
//                 if (_fontScale != 1.0)
//                   Container(
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: Colors.purple.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: Colors.purple.withOpacity(0.3)),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(Icons.text_fields, color: Colors.purple, size: 12),
//                         const SizedBox(width: 4),
//                         Text(
//                           '${(_fontScale * 100).toInt()}%',
//                           style: const TextStyle(
//                             fontSize: 10,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.purple,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//               ],
//             ),

//           // Loading indicator
//           if (_isLoading)
//             SizedBox(
//               width: 16,
//               height: 16,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

//3

// import 'package:flutter/material.dart';
// import 'database_service.dart';
// import 'filter_component.dart';

// // Custom Theme Data (matching reference)
// class AppTheme {
//   static const Color sage = Color(0xFF606C38); // Primary green
//   static const Color darkGreen = Color(0xFF283618); // Dark accent
//   static const Color cream = Color(0xFFFEFAE0); // Light background
//   static const Color golden = Color(0xFFDDA15E); // Secondary accent
//   static const Color bronze = Color(0xFFBC6C25); // Primary action
//   static const Color accent = Color(0xFFDDA15E); // Accent color

//   static ThemeData get theme => ThemeData(
//         useMaterial3: true,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: sage,
//           brightness: Brightness.light,
//           background: cream,
//           surface: Colors.white,
//           primary: sage,
//           secondary: golden,
//         ),
//         scaffoldBackgroundColor: cream,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           foregroundColor: darkGreen,
//           titleTextStyle: TextStyle(
//             color: darkGreen,
//             fontSize: 20,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         cardTheme: CardThemeData(
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           color: Colors.white,
//           shadowColor: darkGreen.withOpacity(0.1),
//         ),
//         elevatedButtonTheme: ElevatedButtonThemeData(
//           style: ElevatedButton.styleFrom(
//             elevation: 0,
//             backgroundColor: bronze,
//             foregroundColor: Colors.white,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           ),
//         ),
//         outlinedButtonTheme: OutlinedButtonThemeData(
//           style: OutlinedButton.styleFrom(
//             foregroundColor: sage,
//             side: const BorderSide(color: golden),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           ),
//         ),
//         textButtonTheme: TextButtonThemeData(
//           style: TextButton.styleFrom(
//             foregroundColor: sage,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//         ),
//       );
// }

// // Column Configuration Model
// class ColumnConfig {
//   final String key;
//   final String label;
//   final bool isVisible;
//   final double width;
//   final bool isRequired; // Cannot be hidden

//   ColumnConfig({
//     required this.key,
//     required this.label,
//     this.isVisible = true,
//     this.width = 100,
//     this.isRequired = false,
//   });

//   ColumnConfig copyWith({
//     String? key,
//     String? label,
//     bool? isVisible,
//     double? width,
//     bool? isRequired,
//   }) {
//     return ColumnConfig(
//       key: key ?? this.key,
//       label: label ?? this.label,
//       isVisible: isVisible ?? this.isVisible,
//       width: width ?? this.width,
//       isRequired: isRequired ?? this.isRequired,
//     );
//   }
// }

// class DataScreen extends StatefulWidget {
//   const DataScreen({super.key});

//   @override
//   State<DataScreen> createState() => _DataScreenState();
// }

// class _DataScreenState extends State<DataScreen> with TickerProviderStateMixin {
//   bool _isLoading = false;
//   List<dynamic> _reconData = [];
//   List<dynamic> _filteredData = [];
//   String _statusMessage = '';
//   String _searchQuery = '';
//   String _selectedFilter = 'All';
//   int _currentPage = 0;
//   final int _rowsPerPage = 20;

//   // Animation controllers
//   late AnimationController _fadeController;
//   late AnimationController _slideController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//   FilterResults? _currentFilterResults;
//   bool _isFilterInitialized = false;

//   // Filter options
//   final List<String> _filterOptions = [
//     'All',
//     'Payment Only',
//     'Refund Only',
//     'Mismatched',
//     'Perfect Match'
//   ];

//   // Statistics
//   Map<String, dynamic> _statistics = {};

//   // Column Configuration
//   List<ColumnConfig> _columnConfigs = [
//     ColumnConfig(
//         key: 'Txn_RefNo',
//         label: 'Ref No',
//         isVisible: true,
//         width: 100,
//         isRequired: true),
//     ColumnConfig(
//         key: 'Txn_Machine', label: 'Machine', isVisible: true, width: 80),
//     ColumnConfig(key: 'Txn_Date', label: 'Date', isVisible: true, width: 90),
//     ColumnConfig(
//         key: 'Status',
//         label: 'Status',
//         isVisible: true,
//         width: 80,
//         isRequired: true),
//     ColumnConfig(
//         key: 'Cloud_Payment', label: 'Cloud Pay', isVisible: true, width: 85),
//     ColumnConfig(
//         key: 'Cloud_Refund', label: 'Cloud Ref', isVisible: true, width: 85),
//     ColumnConfig(
//         key: 'Cloud_MRefund', label: 'Cloud MRef', isVisible: false, width: 85),
//     ColumnConfig(
//         key: 'Paytm_Payment', label: 'Paytm Pay', isVisible: true, width: 85),
//     ColumnConfig(
//         key: 'Paytm_Refund', label: 'Paytm Ref', isVisible: false, width: 85),
//     ColumnConfig(
//         key: 'Phonepe_Payment',
//         label: 'PhonePe Pay',
//         isVisible: true,
//         width: 90),
//     ColumnConfig(
//         key: 'Phonepe_Refund',
//         label: 'PhonePe Ref',
//         isVisible: false,
//         width: 90),
//     ColumnConfig(
//         key: 'VMSMoney_Payment', label: 'VMS Pay', isVisible: false, width: 85),
//     ColumnConfig(
//         key: 'VMSMoney_Refund', label: 'VMS Ref', isVisible: false, width: 85),
//     ColumnConfig(
//         key: 'Card_Payment', label: 'Card Pay', isVisible: true, width: 85),
//     ColumnConfig(
//         key: 'Card_Refund', label: 'Card Ref', isVisible: false, width: 85),
//     ColumnConfig(
//         key: 'Sodexo_Payment',
//         label: 'Sodexo Pay',
//         isVisible: false,
//         width: 90),
//     ColumnConfig(
//         key: 'Sodexo_Refund', label: 'Sodexo Ref', isVisible: false, width: 90),
//     ColumnConfig(
//         key: 'HDFC_Payment', label: 'HDFC Pay', isVisible: false, width: 85),
//     ColumnConfig(
//         key: 'HDFC_Refund', label: 'HDFC Ref', isVisible: false, width: 85),
//     ColumnConfig(
//         key: 'CASH_Payment', label: 'Cash', isVisible: true, width: 70),
//     ColumnConfig(
//         key: 'Txn_Source', label: 'Source', isVisible: false, width: 80),
//     ColumnConfig(key: 'Txn_Type', label: 'Type', isVisible: false, width: 80),
//     ColumnConfig(key: 'Txn_MID', label: 'MID', isVisible: false, width: 80),
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _loadReconData();

//     // Initialize animations
//     _fadeController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _slideController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _fadeController,
//       curve: Curves.easeInOut,
//     ));

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _slideController,
//       curve: Curves.easeOutCubic,
//     ));

//     // Start animations
//     _fadeController.forward();
//     _slideController.forward();
//   }

//   @override
//   void dispose() {
//     _fadeController.dispose();
//     _slideController.dispose();
//     super.dispose();
//   }

//   void _handleFilterChanged(FilterResults results) {
//     if (mounted) {
//       setState(() {
//         _filteredData = results.filteredData;
//         _currentFilterResults = results;
//         _currentPage = 0; // Reset pagination
//         _isFilterInitialized = true;
//       });
//     }
//   }

//   // Load reconciliation data from database
//   Future<void> _loadReconData() async {
//     setState(() {
//       _isLoading = true;
//       _statusMessage = 'Loading reconciliation data...';
//     });

//     try {
//       final response = await DatabaseService.getReconSummary();
//       if (response['status'] == 'success') {
//         setState(() {
//           _reconData = response['data'] ?? [];
//           _filteredData = List.from(_reconData);
//           _statusMessage =
//               'Data loaded successfully (${_reconData.length} records)';
//         });
//         _calculateStatistics();
//         _applyFilters();
//       } else {
//         setState(() {
//           _statusMessage = 'Failed to load data: ${response['error']}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _statusMessage = 'Error loading data: $e';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   // Calculate statistics from the data
//   void _calculateStatistics() {
//     if (_reconData.isEmpty) return;

//     int totalTransactions = _reconData.length;
//     double totalCloudAmount = 0;
//     double totalGatewayAmount = 0;
//     int perfectMatches = 0;
//     int mismatches = 0;

//     for (var record in _reconData) {
//       // Calculate cloud total (including MRefund)
//       double cloudPayment = _parseDouble(record['Cloud_Payment']);
//       double cloudRefund = _parseDouble(record['Cloud_Refund']);
//       double cloudMRefund = _parseDouble(record['Cloud_MRefund']);
//       double cloudTotal = cloudPayment + cloudRefund + cloudMRefund;
//       totalCloudAmount += cloudTotal;

//       // Calculate gateway total
//       double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//           _parseDouble(record['Phonepe_Payment']) +
//           _parseDouble(record['VMSMoney_Payment']) +
//           _parseDouble(record['Card_Payment']) +
//           _parseDouble(record['Sodexo_Payment']) +
//           _parseDouble(record['HDFC_Payment']) +
//           _parseDouble(record['CASH_Payment']) -
//           _parseDouble(record['Paytm_Refund']) -
//           _parseDouble(record['Phonepe_Refund']) -
//           _parseDouble(record['VMSMoney_Refund']) -
//           _parseDouble(record['Card_Refund']) -
//           _parseDouble(record['Sodexo_Refund']) -
//           _parseDouble(record['HDFC_Refund']);

//       totalGatewayAmount += gatewayTotal;

//       // Check for perfect match
//       if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//         perfectMatches++;
//       } else {
//         mismatches++;
//       }
//     }

//     setState(() {
//       _statistics = {
//         'totalTransactions': totalTransactions,
//         'totalCloudAmount': totalCloudAmount,
//         'totalGatewayAmount': totalGatewayAmount,
//         'perfectMatches': perfectMatches,
//         'mismatches': mismatches,
//         'matchPercentage': totalTransactions > 0
//             ? (perfectMatches / totalTransactions * 100)
//             : 0,
//         'amountDifference': totalCloudAmount - totalGatewayAmount,
//       };
//     });
//   }

//   // Parse double values safely
//   double _parseDouble(dynamic value) {
//     if (value == null) return 0.0;
//     if (value is double) return value;
//     if (value is int) return value.toDouble();
//     if (value is String) {
//       return double.tryParse(value) ?? 0.0;
//     }
//     return 0.0;
//   }

// // Apply search and filter
//   void _applyFilters() {
//     List<dynamic> filtered = List.from(_reconData);

//     // Apply search filter
//     if (_searchQuery.isNotEmpty) {
//       filtered = filtered.where((record) {
//         return record['Txn_RefNo']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true ||
//             record['Txn_Machine']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true ||
//             record['Txn_MID']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true;
//       }).toList();
//     }

//     // Apply category filter
//     switch (_selectedFilter) {
//       case 'Payment Only':
//         filtered = filtered.where((record) {
//           double totalPayments = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']);
//           return totalPayments > 0;
//         }).toList();
//         break;
//       case 'Refund Only':
//         filtered = filtered.where((record) {
//           double totalRefunds = _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']) +
//               _parseDouble(record['Paytm_Refund']) +
//               _parseDouble(record['Phonepe_Refund']) +
//               _parseDouble(record['VMSMoney_Refund']) +
//               _parseDouble(record['Card_Refund']) +
//               _parseDouble(record['Sodexo_Refund']) +
//               _parseDouble(record['HDFC_Refund']);
//           return totalRefunds > 0;
//         }).toList();
//         break;
//       case 'Mismatched':
//         filtered = filtered.where((record) {
//           double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']);
//           double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']) -
//               _parseDouble(record['Paytm_Refund']) -
//               _parseDouble(record['Phonepe_Refund']) -
//               _parseDouble(record['VMSMoney_Refund']) -
//               _parseDouble(record['Card_Refund']) -
//               _parseDouble(record['Sodexo_Refund']) -
//               _parseDouble(record['HDFC_Refund']);
//           return (cloudTotal - gatewayTotal).abs() >= 0.01;
//         }).toList();
//         break;
//       case 'Perfect Match':
//         filtered = filtered.where((record) {
//           double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']);
//           double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']) -
//               _parseDouble(record['Paytm_Refund']) -
//               _parseDouble(record['Phonepe_Refund']) -
//               _parseDouble(record['VMSMoney_Refund']) -
//               _parseDouble(record['Card_Refund']) -
//               _parseDouble(record['Sodexo_Refund']) -
//               _parseDouble(record['HDFC_Refund']);
//           return (cloudTotal - gatewayTotal).abs() < 0.01;
//         }).toList();
//         break;
//     }

//     setState(() {
//       _filteredData = filtered;
//       _currentPage = 0; // Reset to first page when filtering
//     });
//   }

//   // Get current page data
//   List<dynamic> _getCurrentPageData() {
//     int startIndex = _currentPage * _rowsPerPage;
//     int endIndex = (startIndex + _rowsPerPage).clamp(0, _filteredData.length);
//     return _filteredData.sublist(startIndex, endIndex);
//   }

//   // Get total pages
//   int _getTotalPages() {
//     return (_filteredData.length / _rowsPerPage).ceil();
//   }

//   // Format currency
//   String _formatCurrency(dynamic value) {
//     double amount = _parseDouble(value);
//     if (amount == 0) return '-';
//     return amount >= 1000
//         ? '₹${(amount / 1000).toStringAsFixed(1)}k'
//         : '₹${amount.toStringAsFixed(0)}';
//   }

//   // Format date
//   String _formatDate(dynamic date) {
//     if (date == null) return '-';
//     String dateStr = date.toString();
//     if (dateStr.contains('T')) {
//       return dateStr.split('T')[0].substring(5); // Get MM-DD format
//     }
//     return dateStr;
//   }

//   // Truncate text with tooltip
//   Widget _buildTruncatedText(String text, {int maxLength = 10}) {
//     if (text.length <= maxLength) {
//       return Text(
//         text,
//         style: const TextStyle(fontSize: 11, color: AppTheme.darkGreen),
//       );
//     }

//     return Tooltip(
//       message: text,
//       child: Text(
//         '${text.substring(0, maxLength)}...',
//         style: const TextStyle(fontSize: 11, color: AppTheme.darkGreen),
//       ),
//     );
//   }

//   // Get row color based on match status
//   Color? _getRowColor(Map<String, dynamic> record) {
//     double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//         _parseDouble(record['Cloud_Refund']) +
//         _parseDouble(record['Cloud_MRefund']);
//     double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//         _parseDouble(record['Phonepe_Payment']) +
//         _parseDouble(record['VMSMoney_Payment']) +
//         _parseDouble(record['Card_Payment']) +
//         _parseDouble(record['Sodexo_Payment']) +
//         _parseDouble(record['HDFC_Payment']) +
//         _parseDouble(record['CASH_Payment']) -
//         _parseDouble(record['Paytm_Refund']) -
//         _parseDouble(record['Phonepe_Refund']) -
//         _parseDouble(record['VMSMoney_Refund']) -
//         _parseDouble(record['Card_Refund']) -
//         _parseDouble(record['Sodexo_Refund']) -
//         _parseDouble(record['HDFC_Refund']);

//     if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//       return AppTheme.sage.withOpacity(0.08); // Perfect match
//     } else if ((cloudTotal - gatewayTotal).abs() > 10) {
//       return Colors.red.withOpacity(0.08); // Major mismatch
//     } else {
//       return AppTheme.golden.withOpacity(0.08); // Minor mismatch
//     }
//   }

//   // Show column customization dialog
//   void _showColumnCustomization() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             return AlertDialog(
//               title: const Text('Customize Columns'),
//               content: SizedBox(
//                 width: double.maxFinite,
//                 height: 400,
//                 child: ListView.builder(
//                   itemCount: _columnConfigs.length,
//                   itemBuilder: (context, index) {
//                     final config = _columnConfigs[index];
//                     return CheckboxListTile(
//                       title: Text(config.label),
//                       value: config.isVisible,
//                       onChanged: config.isRequired
//                           ? null
//                           : (bool? value) {
//                               setState(() {
//                                 _columnConfigs[index] = config.copyWith(
//                                   isVisible: value ?? false,
//                                 );
//                               });
//                             },
//                       secondary: config.isRequired
//                           ? const Icon(Icons.lock_outline, size: 16)
//                           : null,
//                     );
//                   },
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.of(context).pop(),
//                   child: const Text('Cancel'),
//                 ),
//                 ElevatedButton(
//                   onPressed: () {
//                     setState(() {}); // Refresh main UI
//                     Navigator.of(context).pop();
//                   },
//                   child: const Text('Apply'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   // Get visible columns
//   List<ColumnConfig> _getVisibleColumns() {
//     return _columnConfigs.where((config) => config.isVisible).toList();
//   }

//   // Build status widget
//   Widget _buildStatusWidget(Map<String, dynamic> record) {
//     double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//         _parseDouble(record['Cloud_Refund']) +
//         _parseDouble(record['Cloud_MRefund']);
//     double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//         _parseDouble(record['Phonepe_Payment']) +
//         _parseDouble(record['VMSMoney_Payment']) +
//         _parseDouble(record['Card_Payment']) +
//         _parseDouble(record['Sodexo_Payment']) +
//         _parseDouble(record['HDFC_Payment']) +
//         _parseDouble(record['CASH_Payment']) -
//         _parseDouble(record['Paytm_Refund']) -
//         _parseDouble(record['Phonepe_Refund']) -
//         _parseDouble(record['VMSMoney_Refund']) -
//         _parseDouble(record['Card_Refund']) -
//         _parseDouble(record['Sodexo_Refund']) -
//         _parseDouble(record['HDFC_Refund']);

//     bool isMatch = (cloudTotal - gatewayTotal).abs() < 0.01;

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//       decoration: BoxDecoration(
//         color: isMatch
//             ? AppTheme.sage.withOpacity(0.15)
//             : Colors.red.withOpacity(0.15),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(
//           color: isMatch
//               ? AppTheme.sage.withOpacity(0.3)
//               : Colors.red.withOpacity(0.3),
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             isMatch ? Icons.check_circle : Icons.error,
//             color: isMatch ? AppTheme.sage : Colors.red,
//             size: 10,
//           ),
//           const SizedBox(width: 2),
//           Text(
//             isMatch ? 'OK' : 'X',
//             style: TextStyle(
//               color: isMatch ? AppTheme.sage : Colors.red,
//               fontWeight: FontWeight.bold,
//               fontSize: 9,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Theme(
//       data: AppTheme.theme,
//       child: Scaffold(
//         backgroundColor: AppTheme.cream,
//         appBar: AppBar(
//           title: const Text('Reconciliation Data'),
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.view_column_rounded),
//               onPressed: _showColumnCustomization,
//               tooltip: 'Customize Columns',
//             ),
//             IconButton(
//               icon: const Icon(Icons.refresh_rounded),
//               onPressed: _isLoading ? null : _loadReconData,
//               tooltip: 'Refresh Data',
//             ),
//           ],
//         ),
//         body: FadeTransition(
//           opacity: _fadeAnimation,
//           child: SlideTransition(
//             position: _slideAnimation,
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   // Advanced Filter Component
//                   if (_reconData.isNotEmpty)
//                     FilterComponent(
//                       originalData: _reconData,
//                       onFilterChanged: _handleFilterChanged,
//                     ),

//                   // Compact Data Table Section
//                   _isLoading
//                       ? _buildLoadingState()
//                       : (_filteredData.isEmpty && _isFilterInitialized)
//                           ? _buildEmptyState()
//                           : _reconData.isNotEmpty && !_isFilterInitialized
//                               ? _buildInitializingState()
//                               : _buildCompactDataTableSection(),

//                   // Status bar
//                   _buildStatusBar(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildLoadingState() {
//     return Container(
//       height: 300,
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: AppTheme.sage.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: const CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//               ),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Loading reconciliation data...',
//               style: TextStyle(
//                 color: AppTheme.sage,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInitializingState() {
//     return Container(
//       height: 200,
//       child: Center(
//         child: Container(
//           padding: const EdgeInsets.all(20),
//           child: const Text(
//             'Initializing filters...',
//             style: TextStyle(
//               color: AppTheme.sage,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCompactDataTableSection() {
//     final visibleColumns = _getVisibleColumns();

//     return Container(
//       margin: const EdgeInsets.all(8),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: AppTheme.darkGreen.withOpacity(0.08),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // Compact header with pagination
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   AppTheme.sage.withOpacity(0.08),
//                   AppTheme.sage.withOpacity(0.04),
//                 ],
//               ),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(12),
//                 topRight: Radius.circular(12),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   '${_getCurrentPageData().length} of ${_filteredData.length} records',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: AppTheme.darkGreen,
//                     fontSize: 13,
//                   ),
//                 ),
//                 Row(
//                   children: [
//                     Text(
//                       '${visibleColumns.length}/${_columnConfigs.length} cols',
//                       style: const TextStyle(
//                         fontSize: 11,
//                         color: AppTheme.sage,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     if (_getTotalPages() > 1)
//                       Container(
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(6),
//                           border:
//                               Border.all(color: AppTheme.sage.withOpacity(0.2)),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             InkWell(
//                               onTap: _currentPage > 0
//                                   ? () => setState(() => _currentPage--)
//                                   : null,
//                               child: Padding(
//                                 padding: const EdgeInsets.all(4),
//                                 child: Icon(
//                                   Icons.chevron_left,
//                                   size: 16,
//                                   color: _currentPage > 0
//                                       ? AppTheme.sage
//                                       : AppTheme.sage.withOpacity(0.3),
//                                 ),
//                               ),
//                             ),
//                             Container(
//                               padding:
//                                   const EdgeInsets.symmetric(horizontal: 6),
//                               child: Text(
//                                 '${_currentPage + 1}/${_getTotalPages()}',
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.w500,
//                                   color: AppTheme.darkGreen,
//                                   fontSize: 11,
//                                 ),
//                               ),
//                             ),
//                             InkWell(
//                               onTap: _currentPage < _getTotalPages() - 1
//                                   ? () => setState(() => _currentPage++)
//                                   : null,
//                               child: Padding(
//                                 padding: const EdgeInsets.all(4),
//                                 child: Icon(
//                                   Icons.chevron_right,
//                                   size: 16,
//                                   color: _currentPage < _getTotalPages() - 1
//                                       ? AppTheme.sage
//                                       : AppTheme.sage.withOpacity(0.3),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                   ],
//                 ),
//               ],
//             ),
//           ),

//           // Compact data table
//           Container(
//             constraints: BoxConstraints(
//               maxHeight: MediaQuery.of(context).size.height * 0.6,
//               minHeight: 300,
//             ),
//             child: SingleChildScrollView(
//               child: _buildCompactTable(visibleColumns),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCompactTable(List<ColumnConfig> visibleColumns) {
//     return Table(
//       columnWidths: {
//         for (int i = 0; i < visibleColumns.length; i++)
//           i: FixedColumnWidth(visibleColumns[i].width),
//       },
//       border: TableBorder(
//         horizontalInside: BorderSide(
//           color: AppTheme.sage.withOpacity(0.1),
//           width: 0.5,
//         ),
//       ),
//       children: [
//         // Header row
//         TableRow(
//           decoration: BoxDecoration(
//             color: AppTheme.sage.withOpacity(0.05),
//           ),
//           children: visibleColumns.map((config) {
//             return Container(
//               padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
//               child: Text(
//                 config.label,
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   color: AppTheme.darkGreen,
//                   fontSize: 10,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             );
//           }).toList(),
//         ),
//         // Data rows
//         ..._getCurrentPageData().map<TableRow>((item) {
//           return TableRow(
//             decoration: BoxDecoration(
//               color: _getRowColor(item),
//             ),
//             children: visibleColumns.map((config) {
//               return Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
//                 child: _buildCellContent(item, config),
//               );
//             }).toList(),
//           );
//         }).toList(),
//       ],
//     );
//   }

//   Widget _buildCellContent(Map<String, dynamic> item, ColumnConfig config) {
//     switch (config.key) {
//       case 'Status':
//         return Center(child: _buildStatusWidget(item));
//       case 'Txn_Date':
//         return Center(
//           child: Text(
//             _formatDate(item[config.key]),
//             style: const TextStyle(fontSize: 10, color: AppTheme.darkGreen),
//           ),
//         );
//       case 'Txn_RefNo':
//       case 'Txn_Machine':
//       case 'Txn_MID':
//       case 'Txn_Source':
//       case 'Txn_Type':
//         return Center(
//           child: _buildTruncatedText(
//             item[config.key]?.toString() ?? '-',
//             maxLength: config.key == 'Txn_RefNo' ? 12 : 8,
//           ),
//         );
//       default:
//         // Currency fields
//         return Center(
//           child: Text(
//             _formatCurrency(item[config.key]),
//             style: TextStyle(
//               fontSize: 10,
//               color: _parseDouble(item[config.key]) == 0
//                   ? AppTheme.sage.withOpacity(0.5)
//                   : AppTheme.darkGreen,
//               fontWeight: _parseDouble(item[config.key]) > 0
//                   ? FontWeight.w500
//                   : FontWeight.normal,
//             ),
//           ),
//         );
//     }
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Container(
//         margin: const EdgeInsets.all(24),
//         padding: const EdgeInsets.all(24),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Colors.white,
//               AppTheme.cream.withOpacity(0.5),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: AppTheme.sage.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: const Icon(
//                 Icons.search_off_rounded,
//                 size: 48,
//                 color: AppTheme.sage,
//               ),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'No data matches your criteria',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: AppTheme.darkGreen,
//               ),
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               'Try adjusting your search or filter settings',
//               style: TextStyle(
//                 fontSize: 12,
//                 color: AppTheme.sage,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusBar() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             AppTheme.sage.withOpacity(0.08),
//             AppTheme.sage.withOpacity(0.04),
//           ],
//         ),
//         border: Border(
//           top: BorderSide(color: AppTheme.sage.withOpacity(0.15)),
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppTheme.sage.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Icon(
//               _isLoading ? Icons.sync_rounded : Icons.info_rounded,
//               color: AppTheme.sage,
//               size: 14,
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               _statusMessage,
//               style: const TextStyle(
//                 fontSize: 12,
//                 color: AppTheme.darkGreen,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//           if (_isLoading)
//             const SizedBox(
//               width: 14,
//               height: 14,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

//4

// import 'package:flutter/material.dart';
// import 'database_service.dart';
// import 'filter_component.dart';
// import 'filter_results_display.dart';
// import 'services/export_service.dart';

// // Custom Theme Data (matching reference)
// class AppTheme {
//   static const Color sage = Color(0xFF606C38); // Primary green
//   static const Color darkGreen = Color(0xFF283618); // Dark accent
//   static const Color cream = Color(0xFFFEFAE0); // Light background
//   static const Color golden = Color(0xFFDDA15E); // Secondary accent
//   static const Color bronze = Color(0xFFBC6C25); // Primary action
//   static const Color accent = Color(0xFFDDA15E); // Accent color

//   static ThemeData get theme => ThemeData(
//         useMaterial3: true,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: sage,
//           brightness: Brightness.light,
//           background: cream,
//           surface: Colors.white,
//           primary: sage,
//           secondary: golden,
//         ),
//         scaffoldBackgroundColor: cream,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           foregroundColor: darkGreen,
//           titleTextStyle: TextStyle(
//             color: darkGreen,
//             fontSize: 20,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         cardTheme: CardThemeData(
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           color: Colors.white,
//           shadowColor: darkGreen.withOpacity(0.1),
//         ),
//         elevatedButtonTheme: ElevatedButtonThemeData(
//           style: ElevatedButton.styleFrom(
//             elevation: 0,
//             backgroundColor: bronze,
//             foregroundColor: Colors.white,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           ),
//         ),
//         outlinedButtonTheme: OutlinedButtonThemeData(
//           style: OutlinedButton.styleFrom(
//             foregroundColor: sage,
//             side: const BorderSide(color: golden),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           ),
//         ),
//         textButtonTheme: TextButtonThemeData(
//           style: TextButton.styleFrom(
//             foregroundColor: sage,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//         ),
//       );
// }

// class DataScreen extends StatefulWidget {
//   const DataScreen({super.key});

//   @override
//   State<DataScreen> createState() => _DataScreenState();
// }

// class _DataScreenState extends State<DataScreen> with TickerProviderStateMixin {
//   bool _isLoading = false;
//   List<dynamic> _reconData = [];
//   List<dynamic> _filteredData = [];
//   String _statusMessage = '';
//   String _searchQuery = '';
//   String _selectedFilter = 'All';
//   int _currentPage = 0;
//   final int _rowsPerPage = 100;

//   // Animation controllers
//   late AnimationController _fadeController;
//   late AnimationController _slideController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//   FilterResults? _currentFilterResults;
//   bool _isFilterInitialized = false;

//   FilterResultsSummary? _currentFilterSummary;
//   bool _isResultsExpanded = false;

//   // Filter options
//   final List<String> _filterOptions = [
//     'All',
//     'Payment Only',
//     'Refund Only',
//     'Mismatched',
//     'Perfect Match'
//   ];

//   // Statistics
//   Map<String, dynamic> _statistics = {};

//   @override
//   void initState() {
//     super.initState();
//     _loadReconData();

//     // Initialize animations
//     _fadeController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _slideController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _fadeController,
//       curve: Curves.easeInOut,
//     ));

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _slideController,
//       curve: Curves.easeOutCubic,
//     ));

//     // Start animations
//     _fadeController.forward();
//     _slideController.forward();
//   }

//   @override
//   void dispose() {
//     _fadeController.dispose();
//     _slideController.dispose();
//     super.dispose();
//   }

//   void _handleFilterChanged(FilterResults results) {
//     if (mounted) {
//       setState(() {
//         _filteredData = results.filteredData;
//         _currentFilterResults = results;
//         _currentPage = 0; // Reset pagination
//         _isFilterInitialized = true;

//         _currentFilterSummary =
//             FilterResultsSummary.fromData(results.filteredData);
//       });
//     }
//   }

//   // Helper method to create multi-line column headers
//   Widget _buildColumnHeader(String text) {
//     // Split by spaces and underscores, then join with newlines
//     List<String> words = text
//         .replaceAll('_', ' ')
//         .split(' ')
//         .where((word) => word.isNotEmpty)
//         .map((word) => word.toLowerCase())
//         .toList();

//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
//       child: Text(
//         words.join('\n'),
//         style: const TextStyle(
//           fontWeight: FontWeight.bold,
//           color: AppTheme.darkGreen,
//           fontSize: 11,
//           height: 1.1,
//         ),
//         textAlign: TextAlign.center,
//         maxLines: words.length,
//         overflow: TextOverflow.visible,
//       ),
//     );
//   }

//   // Load reconciliation data from database
//   Future<void> _loadReconData() async {
//     setState(() {
//       _isLoading = true;
//       _statusMessage = 'Loading reconciliation data...';
//     });

//     try {
//       final response = await DatabaseService.getReconSummary();
//       if (response['status'] == 'success') {
//         setState(() {
//           _reconData = response['data'] ?? [];
//           _filteredData = List.from(_reconData);
//           _statusMessage =
//               'Data loaded successfully (${_reconData.length} records)';
//           _currentFilterSummary = FilterResultsSummary.fromData(_reconData);
//         });

//         _calculateStatistics();
//         _applyFilters();
//       } else {
//         setState(() {
//           _statusMessage = 'Failed to load data: ${response['error']}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _statusMessage = 'Error loading data: $e';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _exportForVerification() async {
//     try {
//       // Check if we have data
//       if (_reconData.isEmpty) {
//         _showSnackBar('No data loaded from database', isError: true);
//         return;
//       }

//       // Show filter status first
//       _showFilterStatusDialog();
//     } catch (e) {
//       _showSnackBar('❌ Export preparation error: $e', isError: true);
//     }
//   }

//   void _showFilterStatusDialog() {
//     int totalRows = _reconData.length;
//     int filteredRows = _filteredData.length;
//     int hiddenRows = totalRows - filteredRows;

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Row(
//           children: [
//             Icon(Icons.filter_list_rounded, color: AppTheme.sage),
//             SizedBox(width: 8),
//             Text('Export Options'),
//           ],
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: AppTheme.cream.withOpacity(0.5),
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text('📊 Data Status:',
//                       style: const TextStyle(fontWeight: FontWeight.bold)),
//                   const SizedBox(height: 8),
//                   Text('• Total Database Rows: $totalRows'),
//                   Text('• Currently Filtered: $filteredRows'),
//                   Text('• Hidden by Filters: $hiddenRows'),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//             if (hiddenRows > 0) ...[
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.orange.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.orange.withOpacity(0.3)),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Row(
//                       children: [
//                         Icon(Icons.warning_rounded,
//                             color: Colors.orange, size: 16),
//                         SizedBox(width: 4),
//                         Text('Active Filters Detected',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.orange)),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     Text('$hiddenRows rows are hidden by current filters.'),
//                     const SizedBox(height: 8),
//                     const Text(
//                         'For accurate verification, consider exporting all data.'),
//                   ],
//                 ),
//               ),
//             ] else ...[
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.green.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.green.withOpacity(0.3)),
//                 ),
//                 child: const Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Icon(Icons.check_circle_rounded,
//                             color: Colors.green, size: 16),
//                         SizedBox(width: 4),
//                         Text('No Active Filters',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.green)),
//                       ],
//                     ),
//                     SizedBox(height: 8),
//                     Text('All data is visible and ready for export.'),
//                   ],
//                 ),
//               ),
//             ],
//             const SizedBox(height: 16),
//             const Text('Choose export option:',
//                 style: TextStyle(fontWeight: FontWeight.w600)),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           if (hiddenRows > 0) ...[
//             OutlinedButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 _performVerificationExport(clearFilters: false);
//               },
//               child: Text('Export Filtered ($filteredRows rows)'),
//             ),
//             const SizedBox(width: 8),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 _performVerificationExport(clearFilters: true);
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppTheme.sage,
//                 foregroundColor: Colors.white,
//               ),
//               child: Text('Export All ($totalRows rows)'),
//             ),
//           ] else ...[
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 _performVerificationExport(clearFilters: false);
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppTheme.sage,
//                 foregroundColor: Colors.white,
//               ),
//               child: Text('Export All ($totalRows rows)'),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   // NEW: Show verification success dialog
//   void _showVerificationSuccessDialog(String filePath, int exportedRows) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Row(
//             children: [
//               Icon(Icons.verified_rounded, color: Colors.green),
//               SizedBox(width: 8),
//               Text('Verification Export Complete'),
//             ],
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.green.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.green.withOpacity(0.3)),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('✅ Export Successful',
//                         style: const TextStyle(
//                             fontWeight: FontWeight.bold, color: Colors.green)),
//                     const SizedBox(height: 8),
//                     Text('• File: ${filePath.split('/').last}'),
//                     Text('• Rows Exported: $exportedRows'),
//                     Text('• Columns: 22 (matching database)'),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 16),
//               const Text('📋 Next Steps:',
//                   style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 8),
//               const Text(
//                   '1. Copy this file to your verification script folder'),
//               const Text('2. Run: python data_verification.py'),
//               const Text('3. Select this exported file for comparison'),
//               const Text('4. Check the verification results'),
//               const SizedBox(height: 16),
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: AppTheme.golden.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: const Text(
//                     '💡 Tip: Use "Share File" to transfer via WhatsApp/Email',
//                     style:
//                         TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('Close'),
//             ),
//             OutlinedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _showFileLocation(filePath);
//               },
//               child: const Text('Show Location'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 ExportService.shareFile(filePath, 'verification_export');
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppTheme.sage,
//                 foregroundColor: Colors.white,
//               ),
//               child: const Text('Share File'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _showFileLocation(String filePath) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('File Location'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('File saved to:',
//                 style: TextStyle(fontWeight: FontWeight.bold)),
//             const SizedBox(height: 8),
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: AppTheme.cream.withOpacity(0.5),
//                 borderRadius: BorderRadius.circular(4),
//               ),
//               child: SelectableText(filePath,
//                   style:
//                       const TextStyle(fontSize: 12, fontFamily: 'monospace')),
//             ),
//             const SizedBox(height: 16),
//             const Text('To access this file:'),
//             const Text('• Open File Manager'),
//             const Text('• Navigate to Android/data/[your_app]/files/'),
//             const Text('• Look for verification_reconciliation_data_*.csv'),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _exportCurrentData(String format) async {
//     try {
//       if (_filteredData.isEmpty) {
//         _showSnackBar('No data to export', isError: true);
//         return;
//       }

//       _showSnackBar('Preparing export...', isError: false);

//       List<dynamic> exportData =
//           ExportService.prepareDataForExport(_filteredData);

//       String? filePath;
//       String fileName = 'reconciliation_data';

//       if (format.toLowerCase() == 'csv') {
//         filePath = await ExportService.exportToCSV(exportData, fileName);
//       } else if (format.toLowerCase() == 'json') {
//         filePath = await ExportService.exportToJSON(exportData, fileName);
//       }

//       if (filePath != null) {
//         _showSnackBar('✅ Export successful!', isError: false);
//         _showExportDialog(filePath, fileName);
//       } else {
//         _showSnackBar('❌ Export failed', isError: true);
//       }
//     } catch (e) {
//       _showSnackBar('❌ Export error: $e', isError: true);
//     }
//   }

//   // EXISTING: Regular export dialog
//   void _showExportDialog(String filePath, String fileName) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('Export Successful'),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text('File saved: ${filePath.split('/').last}'),
//               Text('Records: ${_filteredData.length}'),
//               const SizedBox(height: 16),
//               const Text('What would you like to do?'),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('Close'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 ExportService.shareFile(filePath, fileName);
//               },
//               child: const Text('Share File'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   // UPDATED: SnackBar helper
//   void _showSnackBar(String message, {required bool isError}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isError ? Colors.red : AppTheme.sage,
//         duration: Duration(seconds: isError ? 4 : 2),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   // Calculate statistics from the data
//   void _calculateStatistics() {
//     if (_reconData.isEmpty) return;

//     int totalTransactions = _reconData.length;
//     double totalCloudAmount = 0;
//     double totalGatewayAmount = 0;
//     int perfectMatches = 0;
//     int mismatches = 0;

//     for (var record in _reconData) {
//       // Calculate cloud total (including MRefund)
//       double cloudPayment = _parseDouble(record['Cloud_Payment']);
//       double cloudRefund = _parseDouble(record['Cloud_Refund']);
//       double cloudMRefund = _parseDouble(record['Cloud_MRefund']);
//       double cloudTotal = cloudPayment + cloudRefund + cloudMRefund;
//       totalCloudAmount += cloudTotal;

//       // Calculate gateway total
//       double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//           _parseDouble(record['Phonepe_Payment']) +
//           _parseDouble(record['VMSMoney_Payment']) +
//           _parseDouble(record['Card_Payment']) +
//           _parseDouble(record['Sodexo_Payment']) +
//           _parseDouble(record['HDFC_Payment']) +
//           _parseDouble(record['CASH_Payment']) -
//           _parseDouble(record['Paytm_Refund']) -
//           _parseDouble(record['Phonepe_Refund']) -
//           _parseDouble(record['VMSMoney_Refund']) -
//           _parseDouble(record['Card_Refund']) -
//           _parseDouble(record['Sodexo_Refund']) -
//           _parseDouble(record['HDFC_Refund']);

//       totalGatewayAmount += gatewayTotal;

//       // Check for perfect match
//       if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//         perfectMatches++;
//       } else {
//         mismatches++;
//       }
//     }

//     setState(() {
//       _statistics = {
//         'totalTransactions': totalTransactions,
//         'totalCloudAmount': totalCloudAmount,
//         'totalGatewayAmount': totalGatewayAmount,
//         'perfectMatches': perfectMatches,
//         'mismatches': mismatches,
//         'matchPercentage': totalTransactions > 0
//             ? (perfectMatches / totalTransactions * 100)
//             : 0,
//         'amountDifference': totalCloudAmount - totalGatewayAmount,
//       };
//     });
//   }

//   // Parse double values safely
//   double _parseDouble(dynamic value) {
//     if (value == null) return 0.0;
//     if (value is double) return value;
//     if (value is int) return value.toDouble();
//     if (value is String) {
//       return double.tryParse(value) ?? 0.0;
//     }
//     return 0.0;
//   }

//   // Apply search and filter
//   void _applyFilters() {
//     List<dynamic> filtered = List.from(_reconData);

//     // Apply search filter
//     if (_searchQuery.isNotEmpty) {
//       filtered = filtered.where((record) {
//         return record['Txn_RefNo']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true ||
//             record['Txn_Machine']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true ||
//             record['Txn_MID']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true;
//       }).toList();
//     }

//     // Apply category filter
//     switch (_selectedFilter) {
//       case 'Payment Only':
//         filtered = filtered.where((record) {
//           double totalPayments = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']);
//           return totalPayments > 0;
//         }).toList();
//         break;
//       case 'Refund Only':
//         filtered = filtered.where((record) {
//           double totalRefunds = _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']) +
//               _parseDouble(record['Paytm_Refund']) +
//               _parseDouble(record['Phonepe_Refund']) +
//               _parseDouble(record['VMSMoney_Refund']) +
//               _parseDouble(record['Card_Refund']) +
//               _parseDouble(record['Sodexo_Refund']) +
//               _parseDouble(record['HDFC_Refund']);
//           return totalRefunds > 0;
//         }).toList();
//         break;
//       case 'Mismatched':
//         filtered = filtered.where((record) {
//           double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']);
//           double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']) -
//               _parseDouble(record['Paytm_Refund']) -
//               _parseDouble(record['Phonepe_Refund']) -
//               _parseDouble(record['VMSMoney_Refund']) -
//               _parseDouble(record['Card_Refund']) -
//               _parseDouble(record['Sodexo_Refund']) -
//               _parseDouble(record['HDFC_Refund']);
//           return (cloudTotal - gatewayTotal).abs() >= 0.01;
//         }).toList();
//         break;
//       case 'Perfect Match':
//         filtered = filtered.where((record) {
//           double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']);
//           double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']) -
//               _parseDouble(record['Paytm_Refund']) -
//               _parseDouble(record['Phonepe_Refund']) -
//               _parseDouble(record['VMSMoney_Refund']) -
//               _parseDouble(record['Card_Refund']) -
//               _parseDouble(record['Sodexo_Refund']) -
//               _parseDouble(record['HDFC_Refund']);
//           return (cloudTotal - gatewayTotal).abs() < 0.01;
//         }).toList();
//         break;
//     }

//     setState(() {
//       _filteredData = filtered;
//       _currentPage = 0; // Reset to first page when filtering
//     });
//   }

//   // Get current page data
//   List<dynamic> _getCurrentPageData() {
//     int startIndex = _currentPage * _rowsPerPage;
//     int endIndex = (startIndex + _rowsPerPage).clamp(0, _filteredData.length);
//     return _filteredData.sublist(startIndex, endIndex);
//   }

//   // Get total pages
//   int _getTotalPages() {
//     return (_filteredData.length / _rowsPerPage).ceil();
//   }

//   // Format currency
//   String _formatCurrency(dynamic value) {
//     double amount = _parseDouble(value);
//     return '₹${amount.toStringAsFixed(2)}';
//   }

//   // Get row color based on match status
//   Color? _getRowColor(Map<String, dynamic> record) {
//     double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//         _parseDouble(record['Cloud_Refund']) +
//         _parseDouble(record['Cloud_MRefund']);
//     double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//         _parseDouble(record['Phonepe_Payment']) +
//         _parseDouble(record['VMSMoney_Payment']) +
//         _parseDouble(record['Card_Payment']) +
//         _parseDouble(record['Sodexo_Payment']) +
//         _parseDouble(record['HDFC_Payment']) +
//         _parseDouble(record['CASH_Payment']) -
//         _parseDouble(record['Paytm_Refund']) -
//         _parseDouble(record['Phonepe_Refund']) -
//         _parseDouble(record['VMSMoney_Refund']) -
//         _parseDouble(record['Card_Refund']) -
//         _parseDouble(record['Sodexo_Refund']) -
//         _parseDouble(record['HDFC_Refund']);

//     if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//       return AppTheme.sage.withOpacity(0.1); // Perfect match
//     } else if ((cloudTotal - gatewayTotal).abs() > 10) {
//       return Colors.red.withOpacity(0.1); // Major mismatch
//     } else {
//       return AppTheme.golden.withOpacity(0.1); // Minor mismatch
//     }
//   }

//   @override
//   // Widget build(BuildContext context) {
//   //   return Theme(
//   //     data: AppTheme.theme,
//   //     child: Scaffold(
//   //       backgroundColor: AppTheme.cream,
//   //       appBar: AppBar(
//   //         title: const Text('Reconciliation Data'),
//   //         actions: [
//   //           IconButton(
//   //             icon: const Icon(Icons.refresh_rounded),
//   //             onPressed: _isLoading ? null : _loadReconData,
//   //             tooltip: 'Refresh Data',
//   //           ),
//   //         ],
//   //       ),
//   //       body: FadeTransition(
//   //         opacity: _fadeAnimation,
//   //         child: SlideTransition(
//   //           position: _slideAnimation,
//   //           child: SingleChildScrollView(
//   //             child: Column(
//   //               children: [
//   //                 // Advanced Filter Component
//   //                 if (_reconData.isNotEmpty)
//   //                   FilterComponent(
//   //                     originalData: _reconData,
//   //                     onFilterChanged: _handleFilterChanged,
//   //                   ),
//   //                 if (_currentFilterSummary != null && _isFilterInitialized)
//   //                   CompactFilterResultsDisplay(
//   //                     results: _currentFilterSummary!,
//   //                     isExpanded: _isResultsExpanded,
//   //                     onToggle: () {
//   //                       setState(() {
//   //                         _isResultsExpanded = !_isResultsExpanded;
//   //                       });
//   //                     },
//   //                   ),
//   //                 // Data Table Section
//   //                 _isLoading
//   //                     ? _buildLoadingState()
//   //                     : (_filteredData.isEmpty && _isFilterInitialized)
//   //                         ? _buildEmptyState()
//   //                         : _reconData.isNotEmpty && !_isFilterInitialized
//   //                             ? _buildInitializingState()
//   //                             : _buildDataTableSection(),

//   //                 // Status bar
//   //                 _buildStatusBar(),
//   //               ],
//   //             ),
//   //           ),
//   //         ),
//   //       ),
//   //     ),
//   //   );
//   // }

//   Widget _buildLoadingState() {
//     return Container(
//       height: 300,
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: AppTheme.sage.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: const CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//               ),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Loading reconciliation data...',
//               style: TextStyle(
//                 color: AppTheme.sage,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInitializingState() {
//     return Container(
//       height: 200,
//       child: Center(
//         child: Container(
//           padding: const EdgeInsets.all(20),
//           child: const Text(
//             'Initializing filters...',
//             style: TextStyle(
//               color: AppTheme.sage,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDataTableSection() {
//     return Container(
//       margin: const EdgeInsets.all(16),
//       constraints: BoxConstraints(
//         maxHeight: MediaQuery.of(context).size.height * 0.6,
//         minHeight: 400,
//       ),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: AppTheme.darkGreen.withOpacity(0.1),
//             blurRadius: 20,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // Table header with record count and pagination
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   AppTheme.sage.withOpacity(0.1),
//                   AppTheme.sage.withOpacity(0.05),
//                 ],
//               ),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(20),
//                 topRight: Radius.circular(20),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Showing ${_getCurrentPageData().length} of ${_filteredData.length} records',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: AppTheme.darkGreen,
//                     fontSize: 16,
//                   ),
//                 ),
//                 if (_getTotalPages() > 1)
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         IconButton(
//                           onPressed: _currentPage > 0
//                               ? () => setState(() => _currentPage--)
//                               : null,
//                           icon: const Icon(Icons.chevron_left_rounded),
//                           color: AppTheme.sage,
//                         ),
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 12),
//                           child: Text(
//                             '${_currentPage + 1} / ${_getTotalPages()}',
//                             style: const TextStyle(
//                               fontWeight: FontWeight.w500,
//                               color: AppTheme.darkGreen,
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           onPressed: _currentPage < _getTotalPages() - 1
//                               ? () => setState(() => _currentPage++)
//                               : null,
//                           icon: const Icon(Icons.chevron_right_rounded),
//                           color: AppTheme.sage,
//                         ),
//                       ],
//                     ),
//                   ),
//               ],
//             ),
//           ),

//           // Compact Data table with multi-line headers
//           Expanded(
//             child: SingleChildScrollView(
//               child: Theme(
//                 data: Theme.of(context).copyWith(
//                   dataTableTheme: DataTableThemeData(
//                     headingRowColor: MaterialStateProperty.all(
//                       AppTheme.sage.withOpacity(0.1),
//                     ),
//                     headingRowHeight:
//                         80, // Increased height for multi-line headers
//                     dataRowHeight: 48, // Compact row height
//                     dataTextStyle: const TextStyle(
//                       color: AppTheme.darkGreen,
//                       fontSize: 11,
//                     ),
//                     columnSpacing: 16, // Reduced spacing between columns
//                     horizontalMargin: 8, // Reduced margin
//                   ),
//                 ),
//                 child: DataTable(
//                   columns: [
//                     DataColumn(label: _buildColumnHeader('Txn Source')),
//                     DataColumn(label: _buildColumnHeader('Txn Type')),
//                     DataColumn(label: _buildColumnHeader('Txn RefNo')),
//                     DataColumn(label: _buildColumnHeader('Machine')),
//                     DataColumn(label: _buildColumnHeader('MID')),
//                     DataColumn(label: _buildColumnHeader('Date')),
//                     DataColumn(label: _buildColumnHeader('Cloud Payment')),
//                     DataColumn(label: _buildColumnHeader('Cloud Refund')),
//                     DataColumn(label: _buildColumnHeader('Cloud MRefund')),
//                     DataColumn(label: _buildColumnHeader('Paytm Payment')),
//                     DataColumn(label: _buildColumnHeader('Paytm Refund')),
//                     DataColumn(label: _buildColumnHeader('PhonePe Payment')),
//                     DataColumn(label: _buildColumnHeader('PhonePe Refund')),
//                     DataColumn(label: _buildColumnHeader('VMSMoney Payment')),
//                     DataColumn(label: _buildColumnHeader('VMSMoney Refund')),
//                     DataColumn(label: _buildColumnHeader('Card Payment')),
//                     DataColumn(label: _buildColumnHeader('Card Refund')),
//                     DataColumn(label: _buildColumnHeader('Sodexo Payment')),
//                     DataColumn(label: _buildColumnHeader('Sodexo Refund')),
//                     DataColumn(label: _buildColumnHeader('HDFC Payment')),
//                     DataColumn(label: _buildColumnHeader('HDFC Refund')),
//                     DataColumn(label: _buildColumnHeader('Cash Payment')),
//                     DataColumn(label: _buildColumnHeader('Status')),
//                   ],
//                   rows: _getCurrentPageData().map<DataRow>((item) {
//                     // Calculate match status
//                     double cloudTotal = _parseDouble(item['Cloud_Payment']) +
//                         _parseDouble(item['Cloud_Refund']) +
//                         _parseDouble(item['Cloud_MRefund']);
//                     double gatewayTotal = _parseDouble(item['Paytm_Payment']) +
//                         _parseDouble(item['Phonepe_Payment']) +
//                         _parseDouble(item['VMSMoney_Payment']) +
//                         _parseDouble(item['Card_Payment']) +
//                         _parseDouble(item['Sodexo_Payment']) +
//                         _parseDouble(item['HDFC_Payment']) +
//                         _parseDouble(item['CASH_Payment']) -
//                         _parseDouble(item['Paytm_Refund']) -
//                         _parseDouble(item['Phonepe_Refund']) -
//                         _parseDouble(item['VMSMoney_Refund']) -
//                         _parseDouble(item['Card_Refund']) -
//                         _parseDouble(item['Sodexo_Refund']) -
//                         _parseDouble(item['HDFC_Refund']);

//                     String status;
//                     Color statusColor;
//                     if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//                       status = 'Match';
//                       statusColor = AppTheme.sage;
//                     } else {
//                       status = 'Mismatch';
//                       statusColor = Colors.red;
//                     }

//                     return DataRow(
//                       color: MaterialStateProperty.all(_getRowColor(item)),
//                       cells: [
//                         DataCell(_buildCompactCell(
//                             item['Txn_Source']?.toString() ?? '')),
//                         DataCell(_buildCompactCell(
//                             item['Txn_Type']?.toString() ?? '')),
//                         DataCell(_buildCompactCell(
//                             item['Txn_RefNo']?.toString() ?? '')),
//                         DataCell(_buildCompactCell(
//                             item['Txn_Machine']?.toString() ?? '')),
//                         DataCell(_buildCompactCell(
//                             item['Txn_MID']?.toString() ?? '')),
//                         DataCell(_buildCompactCell(
//                             item['Txn_Date']?.toString().split('T')[0] ?? '')),
//                         DataCell(_buildCurrencyCell(item['Cloud_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Cloud_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Cloud_MRefund'])),
//                         DataCell(_buildCurrencyCell(item['Paytm_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Paytm_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Phonepe_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Phonepe_Refund'])),
//                         DataCell(_buildCurrencyCell(item['VMSMoney_Payment'])),
//                         DataCell(_buildCurrencyCell(item['VMSMoney_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Card_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Card_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Sodexo_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Sodexo_Refund'])),
//                         DataCell(_buildCurrencyCell(item['HDFC_Payment'])),
//                         DataCell(_buildCurrencyCell(item['HDFC_Refund'])),
//                         DataCell(_buildCurrencyCell(item['CASH_Payment'])),
//                         DataCell(_buildStatusCell(status, statusColor)),
//                       ],
//                     );
//                   }).toList(),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Helper method to build compact text cells
//   Widget _buildCompactCell(String text) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
//       child: Text(
//         text,
//         style: const TextStyle(
//           fontSize: 11,
//           color: AppTheme.darkGreen,
//         ),
//         overflow: TextOverflow.ellipsis,
//         maxLines: 1,
//       ),
//     );
//   }

//   // Helper method to build currency cells - enhanced with highlighting
//   Widget _buildCurrencyCell(dynamic value) {
//     double amount = _parseDouble(value);
//     bool isNonZero = amount != 0.0;

//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
//       decoration: isNonZero
//           ? BoxDecoration(
//               color: AppTheme.golden.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(4),
//               border: Border.all(
//                 color: AppTheme.golden.withOpacity(0.3),
//                 width: 0.5,
//               ),
//             )
//           : null,
//       child: Text(
//         _formatCurrency(value),
//         style: TextStyle(
//           fontSize: 11,
//           color:
//               isNonZero ? AppTheme.darkGreen : AppTheme.sage.withOpacity(0.6),
//           fontWeight: isNonZero ? FontWeight.bold : FontWeight.normal,
//         ),
//         textAlign: TextAlign.right,
//       ),
//     );
//   }

//   // Helper method to build status cells
//   Widget _buildStatusCell(String status, Color statusColor) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             statusColor.withOpacity(0.2),
//             statusColor.withOpacity(0.1),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: statusColor.withOpacity(0.3),
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             status == 'Match'
//                 ? Icons.check_circle_rounded
//                 : Icons.error_rounded,
//             color: statusColor,
//             size: 12,
//           ),
//           const SizedBox(width: 4),
//           Text(
//             status,
//             style: TextStyle(
//               color: statusColor,
//               fontWeight: FontWeight.bold,
//               fontSize: 10,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Container(
//         margin: const EdgeInsets.all(32),
//         padding: const EdgeInsets.all(32),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Colors.white,
//               AppTheme.cream.withOpacity(0.5),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: AppTheme.sage.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Icon(
//                 Icons.search_off_rounded,
//                 size: 64,
//                 color: AppTheme.sage,
//               ),
//             ),
//             const SizedBox(height: 24),
//             const Text(
//               'No data matches your criteria',
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: AppTheme.darkGreen,
//               ),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'Try adjusting your search or filter settings',
//               style: TextStyle(
//                 fontSize: 14,
//                 color: AppTheme.sage,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatCard(
//       String title, String value, IconData icon, Color color) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             color.withOpacity(0.1),
//             color.withOpacity(0.05),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: color.withOpacity(0.2)),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Icon(icon, color: color, size: 16),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.bold,
//               color: color,
//             ),
//           ),
//           const SizedBox(height: 2),
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 10,
//               color: AppTheme.sage,
//               fontWeight: FontWeight.w500,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSearchFilterPanel() {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             Colors.white,
//             AppTheme.sage.withOpacity(0.05),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
//         boxShadow: [
//           BoxShadow(
//             color: AppTheme.sage.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           // Search field
//           Expanded(
//             flex: 2,
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//               ),
//               child: TextField(
//                 decoration: const InputDecoration(
//                   hintText: 'Search by Txn RefNo, Machine, or MID...',
//                   hintStyle: TextStyle(color: AppTheme.sage),
//                   prefixIcon: Icon(Icons.search_rounded, color: AppTheme.sage),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.all(16),
//                 ),
//                 onChanged: (value) {
//                   setState(() {
//                     _searchQuery = value;
//                   });
//                   _applyFilters();
//                 },
//               ),
//             ),
//           ),
//           const SizedBox(width: 16),

//           // Filter dropdown
//           Expanded(
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//               ),
//               child: DropdownButtonFormField<String>(
//                 value: _selectedFilter,
//                 decoration: const InputDecoration(
//                   labelText: 'Filter',
//                   labelStyle: TextStyle(color: AppTheme.sage),
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.all(16),
//                 ),
//                 dropdownColor: Colors.white,
//                 items: _filterOptions.map((filter) {
//                   return DropdownMenuItem(
//                     value: filter,
//                     child: Text(
//                       filter,
//                       style: const TextStyle(color: AppTheme.darkGreen),
//                     ),
//                   );
//                 }).toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     _selectedFilter = value!;
//                   });
//                   _applyFilters();
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDataTable() {
//     return Container(
//       margin: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: AppTheme.darkGreen.withOpacity(0.1),
//             blurRadius: 20,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // Table header with record count and pagination
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   AppTheme.sage.withOpacity(0.1),
//                   AppTheme.sage.withOpacity(0.05),
//                 ],
//               ),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(20),
//                 topRight: Radius.circular(20),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Showing ${_getCurrentPageData().length} of ${_filteredData.length} records',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: AppTheme.darkGreen,
//                     fontSize: 16,
//                   ),
//                 ),
//                 if (_getTotalPages() > 1)
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         IconButton(
//                           onPressed: _currentPage > 0
//                               ? () => setState(() => _currentPage--)
//                               : null,
//                           icon: const Icon(Icons.chevron_left_rounded),
//                           color: AppTheme.sage,
//                         ),
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 12),
//                           child: Text(
//                             '${_currentPage + 1} / ${_getTotalPages()}',
//                             style: const TextStyle(
//                               fontWeight: FontWeight.w500,
//                               color: AppTheme.darkGreen,
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           onPressed: _currentPage < _getTotalPages() - 1
//                               ? () => setState(() => _currentPage++)
//                               : null,
//                           icon: const Icon(Icons.chevron_right_rounded),
//                           color: AppTheme.sage,
//                         ),
//                       ],
//                     ),
//                   ),
//               ],
//             ),
//           ),

//           // Data table (Legacy fallback - not used in main build)
//           Expanded(
//             child: SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: SingleChildScrollView(
//                 child: Theme(
//                   data: Theme.of(context).copyWith(
//                     dataTableTheme: DataTableThemeData(
//                       headingRowColor: MaterialStateProperty.all(
//                         AppTheme.sage.withOpacity(0.1),
//                       ),
//                       headingTextStyle: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         color: AppTheme.darkGreen,
//                         fontSize: 14,
//                       ),
//                       dataTextStyle: const TextStyle(
//                         color: AppTheme.darkGreen,
//                         fontSize: 13,
//                       ),
//                     ),
//                   ),
//                   child: DataTable(
//                     columnSpacing: 24,
//                     horizontalMargin: 20,
//                     columns: const [
//                       DataColumn(label: Text('Txn Source')),
//                       DataColumn(label: Text('Txn Type')),
//                       DataColumn(label: Text('Txn RefNo')),
//                       DataColumn(label: Text('Machine')),
//                       DataColumn(label: Text('MID')),
//                       DataColumn(label: Text('Date')),
//                       DataColumn(label: Text('Cloud Payment')),
//                       DataColumn(label: Text('Cloud Refund')),
//                       DataColumn(label: Text('Cloud MRefund')),
//                       DataColumn(label: Text('Paytm Payment')),
//                       DataColumn(label: Text('Paytm Refund')),
//                       DataColumn(label: Text('PhonePe Payment')),
//                       DataColumn(label: Text('PhonePe Refund')),
//                       DataColumn(label: Text('VMSMoney Payment')),
//                       DataColumn(label: Text('VMSMoney Refund')),
//                       DataColumn(label: Text('Card Payment')),
//                       DataColumn(label: Text('Card Refund')),
//                       DataColumn(label: Text('Sodexo Payment')),
//                       DataColumn(label: Text('Sodexo Refund')),
//                       DataColumn(label: Text('HDFC Payment')),
//                       DataColumn(label: Text('HDFC Refund')),
//                       DataColumn(label: Text('Cash Payment')),
//                       DataColumn(label: Text('Status')),
//                     ],
//                     rows: [],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatusBar() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             AppTheme.sage.withOpacity(0.1),
//             AppTheme.sage.withOpacity(0.05),
//           ],
//         ),
//         border: Border(
//           top: BorderSide(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: AppTheme.sage.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(
//               _isLoading ? Icons.sync_rounded : Icons.info_rounded,
//               color: AppTheme.sage,
//               size: 16,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               _statusMessage,
//               style: const TextStyle(
//                 fontSize: 14,
//                 color: AppTheme.darkGreen,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//           if (_isLoading)
//             const SizedBox(
//               width: 16,
//               height: 16,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

//5

// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'database_service.dart';
// import 'filter_component.dart';
// import 'filter_results_display.dart';
// import 'services/export_service.dart';

// // Custom Theme Data (matching reference)
// class AppTheme {
//   static const Color sage = Color(0xFF606C38); // Primary green
//   static const Color darkGreen = Color(0xFF283618); // Dark accent
//   static const Color cream = Color(0xFFFEFAE0); // Light background
//   static const Color golden = Color(0xFFDDA15E); // Secondary accent
//   static const Color bronze = Color(0xFFBC6C25); // Primary action
//   static const Color accent = Color(0xFFDDA15E); // Accent color

//   static ThemeData get theme => ThemeData(
//         useMaterial3: true,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: sage,
//           brightness: Brightness.light,
//           background: cream,
//           surface: Colors.white,
//           primary: sage,
//           secondary: golden,
//         ),
//         scaffoldBackgroundColor: cream,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           foregroundColor: darkGreen,
//           titleTextStyle: TextStyle(
//             color: darkGreen,
//             fontSize: 20,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         cardTheme: CardThemeData(
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           color: Colors.white,
//           shadowColor: darkGreen.withOpacity(0.1),
//         ),
//         elevatedButtonTheme: ElevatedButtonThemeData(
//           style: ElevatedButton.styleFrom(
//             elevation: 0,
//             backgroundColor: bronze,
//             foregroundColor: Colors.white,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           ),
//         ),
//         outlinedButtonTheme: OutlinedButtonThemeData(
//           style: OutlinedButton.styleFrom(
//             foregroundColor: sage,
//             side: const BorderSide(color: golden),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           ),
//         ),
//         textButtonTheme: TextButtonThemeData(
//           style: TextButton.styleFrom(
//             foregroundColor: sage,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//         ),
//       );
// }

// class DataScreen extends StatefulWidget {
//   const DataScreen({super.key});

//   @override
//   State<DataScreen> createState() => _DataScreenState();
// }

// class _DataScreenState extends State<DataScreen> with TickerProviderStateMixin {
//   bool _isLoading = false;
//   List<dynamic> _reconData = [];
//   List<dynamic> _filteredData = [];
//   String _statusMessage = '';
//   String _searchQuery = '';
//   String _selectedFilter = 'All';
//   int _currentPage = 0;
//   final int _rowsPerPage = 100;

//   // Animation controllers
//   late AnimationController _fadeController;
//   late AnimationController _slideController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//   FilterResults? _currentFilterResults;
//   bool _isFilterInitialized = false;

//   FilterResultsSummary? _currentFilterSummary;
//   bool _isResultsExpanded = false;

//   // Filter options
//   final List<String> _filterOptions = [
//     'All',
//     'Payment Only',
//     'Refund Only',
//     'Mismatched',
//     'Perfect Match'
//   ];

//   // Statistics
//   Map<String, dynamic> _statistics = {};

//   Map<String, bool> _copiedStates = {}; // Track copied states for animations
//   Timer? _copyTimer;

//   @override
//   void initState() {
//     super.initState();
//     _loadReconData();

//     // Initialize animations
//     _fadeController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _slideController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _fadeController,
//       curve: Curves.easeInOut,
//     ));

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _slideController,
//       curve: Curves.easeOutCubic,
//     ));

//     // Start animations
//     _fadeController.forward();
//     _slideController.forward();
//   }

//   @override
//   void dispose() {
//     _copyTimer?.cancel();
//     _fadeController.dispose();
//     _slideController.dispose();
//     super.dispose();
//   }

//   void _handleFilterChanged(FilterResults results) {
//     if (mounted) {
//       setState(() {
//         _filteredData = results.filteredData;
//         _currentFilterResults = results;
//         _currentPage = 0; // Reset pagination
//         _isFilterInitialized = true;

//         _currentFilterSummary =
//             FilterResultsSummary.fromData(results.filteredData);
//       });
//     }
//   }

//   // Helper method to create multi-line column headers
//   // Widget _buildColumnHeader(String text) {
//   //   // Split by spaces and underscores, then join with newlines
//   //   List<String> words = text
//   //       .replaceAll('_', ' ')
//   //       .split(' ')
//   //       .where((word) => word.isNotEmpty)
//   //       .map((word) => word.toLowerCase())
//   //       .toList();

//   //   return Container(
//   //     padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
//   //     child: Text(
//   //       words.join('\n'),
//   //       style: const TextStyle(
//   //         fontWeight: FontWeight.bold,
//   //         color: AppTheme.darkGreen,
//   //         fontSize: 11,
//   //         height: 1.1,
//   //       ),
//   //       textAlign: TextAlign.center,
//   //       maxLines: words.length,
//   //       overflow: TextOverflow.visible,
//   //     ),
//   //   );
//   // }

// //2

//   Widget _buildColumnHeader(String text) {
//     // Handle specific cases for VMS Money fields
//     String displayText;
//     if (text.toLowerCase().contains('vmsmoney payment')) {
//       displayText = 'VMS\nMoney\nPayment';
//     } else if (text.toLowerCase().contains('vmsmoney refund')) {
//       displayText = 'VMS\nMoney\nRefund';
//     } else {
//       // Split by spaces and underscores, then join with newlines for other fields
//       List<String> words = text
//           .replaceAll('_', ' ')
//           .split(' ')
//           .where((word) => word.isNotEmpty)
//           .map((word) => word.toLowerCase())
//           .toList();
//       displayText = words.join('\n');
//     }

//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
//       constraints: const BoxConstraints(maxWidth: 80),
//       child: Text(
//         displayText,
//         style: const TextStyle(
//           fontWeight: FontWeight.bold,
//           color: AppTheme.darkGreen,
//           fontSize: 11,
//           height: 1.1,
//         ),
//         textAlign: TextAlign.center,
//         maxLines: 3, // Allow up to 3 lines
//         overflow: TextOverflow.ellipsis,
//       ),
//     );
//   }

//   Future<void> _loadReconData() async {
//     setState(() {
//       _isLoading = true;
//       _statusMessage = 'Loading reconciliation data...';
//     });

//     try {
//       final response = await DatabaseService.getReconSummary();
//       if (response['status'] == 'success') {
//         setState(() {
//           _reconData = response['data'] ?? [];
//           _filteredData = List.from(_reconData);
//           _statusMessage =
//               'Data loaded successfully (${_reconData.length} records)';
//           _currentFilterSummary = FilterResultsSummary.fromData(_reconData);
//         });

//         _calculateStatistics();
//         _applyFilters();
//       } else {
//         setState(() {
//           _statusMessage = 'Failed to load data: ${response['error']}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _statusMessage = 'Error loading data: $e';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   // MISSING METHOD: _performVerificationExport
//   Future<void> _performVerificationExport({bool clearFilters = false}) async {
//     try {
//       List<dynamic> dataToExport;

//       if (clearFilters) {
//         // Export ALL data (unfiltered)
//         dataToExport = _reconData;
//         _showSnackBar('Exporting ALL ${_reconData.length} records...',
//             isError: false);
//       } else {
//         // Export filtered data
//         dataToExport = _filteredData;
//         _showSnackBar('Exporting ${_filteredData.length} filtered records...',
//             isError: false);
//       }

//       // Prepare data for export with exact database structure
//       List<dynamic> exportData =
//           ExportService.prepareDataForExport(dataToExport);

//       // Export for verification
//       String? filePath = await ExportService.exportForVerification(
//           exportData, 'reconciliation_data');

//       if (filePath != null) {
//         _showSnackBar('✅ Verification export successful!', isError: false);
//         _showVerificationSuccessDialog(filePath, dataToExport.length);
//       } else {
//         _showSnackBar('❌ Verification export failed', isError: true);
//       }
//     } catch (e) {
//       _showSnackBar('❌ Export error: $e', isError: true);
//     }
//   }

//   Future<void> _exportForVerification() async {
//     try {
//       // Check if we have data
//       if (_reconData.isEmpty) {
//         _showSnackBar('No data loaded from database', isError: true);
//         return;
//       }

//       // Show filter status first
//       // _showFilterStatusDialog();
//     } catch (e) {
//       _showSnackBar('❌ Export preparation error: $e', isError: true);
//     }
//   }

//   // void _showFilterStatusDialog() {
//   //   int totalRows = _reconData.length;
//   //   int filteredRows = _filteredData.length;
//   //   int hiddenRows = totalRows - filteredRows;

//   //   showDialog(
//   //     context: context,
//   //     builder: (context) => AlertDialog(
//   //       title: const Row(
//   //         children: [
//   //           Icon(Icons.filter_list_rounded, color: AppTheme.sage),
//   //           SizedBox(width: 8),
//   //           Text('Export Options'),
//   //         ],
//   //       ),
//   //       content: Column(
//   //         mainAxisSize: MainAxisSize.min,
//   //         crossAxisAlignment: CrossAxisAlignment.start,
//   //         children: [
//   //           Container(
//   //             padding: const EdgeInsets.all(12),
//   //             decoration: BoxDecoration(
//   //               color: AppTheme.cream.withOpacity(0.5),
//   //               borderRadius: BorderRadius.circular(8),
//   //               border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//   //             ),
//   //             child: Column(
//   //               crossAxisAlignment: CrossAxisAlignment.start,
//   //               children: [
//   //                 Text('📊 Data Status:',
//   //                     style: const TextStyle(fontWeight: FontWeight.bold)),
//   //                 const SizedBox(height: 8),
//   //                 Text('• Total Database Rows: $totalRows'),
//   //                 Text('• Currently Filtered: $filteredRows'),
//   //                 Text('• Hidden by Filters: $hiddenRows'),
//   //               ],
//   //             ),
//   //           ),
//   //           const SizedBox(height: 16),
//   //           if (hiddenRows > 0) ...[
//   //             Container(
//   //               padding: const EdgeInsets.all(12),
//   //               decoration: BoxDecoration(
//   //                 color: Colors.orange.withOpacity(0.1),
//   //                 borderRadius: BorderRadius.circular(8),
//   //                 border: Border.all(color: Colors.orange.withOpacity(0.3)),
//   //               ),
//   //               child: Column(
//   //                 crossAxisAlignment: CrossAxisAlignment.start,
//   //                 children: [
//   //                   const Row(
//   //                     children: [
//   //                       Icon(Icons.warning_rounded,
//   //                           color: Colors.orange, size: 16),
//   //                       SizedBox(width: 4),
//   //                       Text('Active Filters Detected',
//   //                           style: TextStyle(
//   //                               fontWeight: FontWeight.bold,
//   //                               color: Colors.orange)),
//   //                     ],
//   //                   ),
//   //                   const SizedBox(height: 8),
//   //                   Text('$hiddenRows rows are hidden by current filters.'),
//   //                   const SizedBox(height: 8),
//   //                   const Text(
//   //                       'For accurate verification, consider exporting all data.'),
//   //                 ],
//   //               ),
//   //             ),
//   //           ] else ...[
//   //             Container(
//   //               padding: const EdgeInsets.all(12),
//   //               decoration: BoxDecoration(
//   //                 color: Colors.green.withOpacity(0.1),
//   //                 borderRadius: BorderRadius.circular(8),
//   //                 border: Border.all(color: Colors.green.withOpacity(0.3)),
//   //               ),
//   //               child: const Column(
//   //                 crossAxisAlignment: CrossAxisAlignment.start,
//   //                 children: [
//   //                   Row(
//   //                     children: [
//   //                       Icon(Icons.check_circle_rounded,
//   //                           color: Colors.green, size: 16),
//   //                       SizedBox(width: 4),
//   //                       Text('No Active Filters',
//   //                           style: TextStyle(
//   //                               fontWeight: FontWeight.bold,
//   //                               color: Colors.green)),
//   //                     ],
//   //                   ),
//   //                   SizedBox(height: 8),
//   //                   Text('All data is visible and ready for export.'),
//   //                 ],
//   //               ),
//   //             ),
//   //           ],
//   //           const SizedBox(height: 16),
//   //           const Text('Choose export option:',
//   //               style: TextStyle(fontWeight: FontWeight.w600)),
//   //         ],
//   //       ),
//   //       actions: [
//   //         TextButton(
//   //           onPressed: () => Navigator.pop(context),
//   //           child: const Text('Cancel'),
//   //         ),
//   //         if (hiddenRows > 0) ...[
//   //           OutlinedButton(
//   //             onPressed: () {
//   //               Navigator.pop(context);
//   //               _performVerificationExport(clearFilters: false);
//   //             },
//   //             child: Text('Export Filtered ($filteredRows rows)'),
//   //           ),
//   //           const SizedBox(width: 8),
//   //           ElevatedButton(
//   //             onPressed: () {
//   //               Navigator.pop(context);
//   //               _performVerificationExport(clearFilters: true);
//   //             },
//   //             style: ElevatedButton.styleFrom(
//   //               backgroundColor: AppTheme.sage,
//   //               foregroundColor: Colors.white,
//   //             ),
//   //             child: Text('Export All ($totalRows rows)'),
//   //           ),
//   //         ] else ...[
//   //           ElevatedButton(
//   //             onPressed: () {
//   //               Navigator.pop(context);
//   //               _performVerificationExport(clearFilters: false);
//   //             },
//   //             style: ElevatedButton.styleFrom(
//   //               backgroundColor: AppTheme.sage,
//   //               foregroundColor: Colors.white,
//   //             ),
//   //             child: Text('Export All ($totalRows rows)'),
//   //           ),
//   //         ],
//   //       ],
//   //     ),
//   //   );
//   // }

//   // NEW: Show verification success dialog
//   void _showVerificationSuccessDialog(String filePath, int exportedRows) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Row(
//             children: [
//               Icon(Icons.verified_rounded, color: Colors.green),
//               SizedBox(width: 8),
//               Text('Verification Export Complete'),
//             ],
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.green.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.green.withOpacity(0.3)),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('✅ Export Successful',
//                         style: const TextStyle(
//                             fontWeight: FontWeight.bold, color: Colors.green)),
//                     const SizedBox(height: 8),
//                     Text('• File: ${filePath.split('/').last}'),
//                     Text('• Rows Exported: $exportedRows'),
//                     Text('• Columns: 22 (matching database)'),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 16),
//               const Text('📋 Next Steps:',
//                   style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 8),
//               const Text(
//                   '1. Copy this file to your verification script folder'),
//               const Text('2. Run: python data_verification.py'),
//               const Text('3. Select this exported file for comparison'),
//               const Text('4. Check the verification results'),
//               const SizedBox(height: 16),
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: AppTheme.golden.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: const Text(
//                     '💡 Tip: Use "Share File" to transfer via WhatsApp/Email',
//                     style:
//                         TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('Close'),
//             ),
//             OutlinedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _showFileLocation(filePath);
//               },
//               child: const Text('Show Location'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 ExportService.shareFile(filePath, 'verification_export');
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppTheme.sage,
//                 foregroundColor: Colors.white,
//               ),
//               child: const Text('Share File'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _showFileLocation(String filePath) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('File Location'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('File saved to:',
//                 style: TextStyle(fontWeight: FontWeight.bold)),
//             const SizedBox(height: 8),
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: AppTheme.cream.withOpacity(0.5),
//                 borderRadius: BorderRadius.circular(4),
//               ),
//               child: SelectableText(filePath,
//                   style:
//                       const TextStyle(fontSize: 12, fontFamily: 'monospace')),
//             ),
//             const SizedBox(height: 16),
//             const Text('To access this file:'),
//             const Text('• Open File Manager'),
//             const Text('• Navigate to Android/data/[your_app]/files/'),
//             const Text('• Look for verification_reconciliation_data_*.csv'),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _exportCurrentData(String format) async {
//     try {
//       if (_filteredData.isEmpty) {
//         _showSnackBar('No data to export', isError: true);
//         return;
//       }

//       _showSnackBar('Preparing export...', isError: false);

//       List<dynamic> exportData =
//           ExportService.prepareDataForExport(_filteredData);

//       String? filePath;
//       String fileName = 'reconciliation_data';

//       if (format.toLowerCase() == 'csv') {
//         filePath = await ExportService.exportToCSV(exportData, fileName);
//       } else if (format.toLowerCase() == 'json') {
//         filePath = await ExportService.exportToJSON(exportData, fileName);
//       }

//       if (filePath != null) {
//         _showSnackBar('✅ Export successful!', isError: false);
//         _showExportDialog(filePath, fileName);
//       } else {
//         _showSnackBar('❌ Export failed', isError: true);
//       }
//     } catch (e) {
//       _showSnackBar('❌ Export error: $e', isError: true);
//     }
//   }

//   // EXISTING: Regular export dialog
//   void _showExportDialog(String filePath, String fileName) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('Export Successful'),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text('File saved: ${filePath.split('/').last}'),
//               Text('Records: ${_filteredData.length}'),
//               const SizedBox(height: 16),
//               const Text('What would you like to do?'),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('Close'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 ExportService.shareFile(filePath, fileName);
//               },
//               child: const Text('Share File'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   // UPDATED: SnackBar helper
//   void _showSnackBar(String message, {required bool isError}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isError ? Colors.red : AppTheme.sage,
//         duration: Duration(seconds: isError ? 4 : 2),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   // Calculate statistics from the data
//   void _calculateStatistics() {
//     if (_reconData.isEmpty) return;

//     int totalTransactions = _reconData.length;
//     double totalCloudAmount = 0;
//     double totalGatewayAmount = 0;
//     int perfectMatches = 0;
//     int mismatches = 0;

//     for (var record in _reconData) {
//       // Calculate cloud total (including MRefund)
//       double cloudPayment = _parseDouble(record['Cloud_Payment']);
//       double cloudRefund = _parseDouble(record['Cloud_Refund']);
//       double cloudMRefund = _parseDouble(record['Cloud_MRefund']);
//       double cloudTotal = cloudPayment + cloudRefund + cloudMRefund;
//       totalCloudAmount += cloudTotal;

//       // Calculate gateway total
//       double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//           _parseDouble(record['Phonepe_Payment']) +
//           _parseDouble(record['VMSMoney_Payment']) +
//           _parseDouble(record['Card_Payment']) +
//           _parseDouble(record['Sodexo_Payment']) +
//           _parseDouble(record['HDFC_Payment']) +
//           _parseDouble(record['CASH_Payment']) -
//           _parseDouble(record['Paytm_Refund']) -
//           _parseDouble(record['Phonepe_Refund']) -
//           _parseDouble(record['VMSMoney_Refund']) -
//           _parseDouble(record['Card_Refund']) -
//           _parseDouble(record['Sodexo_Refund']) -
//           _parseDouble(record['HDFC_Refund']);

//       totalGatewayAmount += gatewayTotal;

//       // Check for perfect match
//       if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//         perfectMatches++;
//       } else {
//         mismatches++;
//       }
//     }

//     setState(() {
//       _statistics = {
//         'totalTransactions': totalTransactions,
//         'totalCloudAmount': totalCloudAmount,
//         'totalGatewayAmount': totalGatewayAmount,
//         'perfectMatches': perfectMatches,
//         'mismatches': mismatches,
//         'matchPercentage': totalTransactions > 0
//             ? (perfectMatches / totalTransactions * 100)
//             : 0,
//         'amountDifference': totalCloudAmount - totalGatewayAmount,
//       };
//     });
//   }

//   // Parse double values safely - returns "-" for zero values
//   double _parseDouble(dynamic value) {
//     if (value == null) return 0.0;
//     if (value is double) return value;
//     if (value is int) return value.toDouble();
//     if (value is String) {
//       return double.tryParse(value) ?? 0.0;
//     }
//     return 0.0;
//   }

//   // Format currency - returns "-" for zero values
//   String _formatCurrency(dynamic value) {
//     double amount = _parseDouble(value);
//     if (amount == 0.0) return '-';
//     return '₹${amount.toStringAsFixed(2)}';
//   }

//   // Apply search and filter
//   void _applyFilters() {
//     List<dynamic> filtered = List.from(_reconData);

//     // Apply search filter
//     if (_searchQuery.isNotEmpty) {
//       filtered = filtered.where((record) {
//         return record['Txn_RefNo']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true ||
//             record['Txn_Machine']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true ||
//             record['Txn_MID']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true;
//       }).toList();
//     }

//     // Apply category filter
//     switch (_selectedFilter) {
//       case 'Payment Only':
//         filtered = filtered.where((record) {
//           double totalPayments = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']);
//           return totalPayments > 0;
//         }).toList();
//         break;
//       case 'Refund Only':
//         filtered = filtered.where((record) {
//           double totalRefunds = _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']) +
//               _parseDouble(record['Paytm_Refund']) +
//               _parseDouble(record['Phonepe_Refund']) +
//               _parseDouble(record['VMSMoney_Refund']) +
//               _parseDouble(record['Card_Refund']) +
//               _parseDouble(record['Sodexo_Refund']) +
//               _parseDouble(record['HDFC_Refund']);
//           return totalRefunds > 0;
//         }).toList();
//         break;
//       case 'Mismatched':
//         filtered = filtered.where((record) {
//           double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']);
//           double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']) -
//               _parseDouble(record['Paytm_Refund']) -
//               _parseDouble(record['Phonepe_Refund']) -
//               _parseDouble(record['VMSMoney_Refund']) -
//               _parseDouble(record['Card_Refund']) -
//               _parseDouble(record['Sodexo_Refund']) -
//               _parseDouble(record['HDFC_Refund']);
//           return (cloudTotal - gatewayTotal).abs() >= 0.01;
//         }).toList();
//         break;
//       case 'Perfect Match':
//         filtered = filtered.where((record) {
//           double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']);
//           double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']) -
//               _parseDouble(record['Paytm_Refund']) -
//               _parseDouble(record['Phonepe_Refund']) -
//               _parseDouble(record['VMSMoney_Refund']) -
//               _parseDouble(record['Card_Refund']) -
//               _parseDouble(record['Sodexo_Refund']) -
//               _parseDouble(record['HDFC_Refund']);
//           return (cloudTotal - gatewayTotal).abs() < 0.01;
//         }).toList();
//         break;
//     }

//     setState(() {
//       _filteredData = filtered;
//       _currentPage = 0; // Reset to first page when filtering
//     });
//   }

//   // Get current page data
//   List<dynamic> _getCurrentPageData() {
//     int startIndex = _currentPage * _rowsPerPage;
//     int endIndex = (startIndex + _rowsPerPage).clamp(0, _filteredData.length);
//     return _filteredData.sublist(startIndex, endIndex);
//   }

//   // Get total pages
//   int _getTotalPages() {
//     return (_filteredData.length / _rowsPerPage).ceil();
//   }

//   // Get row color based on match status
//   Color? _getRowColor(Map<String, dynamic> record) {
//     double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//         _parseDouble(record['Cloud_Refund']) +
//         _parseDouble(record['Cloud_MRefund']);
//     double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//         _parseDouble(record['Phonepe_Payment']) +
//         _parseDouble(record['VMSMoney_Payment']) +
//         _parseDouble(record['Card_Payment']) +
//         _parseDouble(record['Sodexo_Payment']) +
//         _parseDouble(record['HDFC_Payment']) +
//         _parseDouble(record['CASH_Payment']) -
//         _parseDouble(record['Paytm_Refund']) -
//         _parseDouble(record['Phonepe_Refund']) -
//         _parseDouble(record['VMSMoney_Refund']) -
//         _parseDouble(record['Card_Refund']) -
//         _parseDouble(record['Sodexo_Refund']) -
//         _parseDouble(record['HDFC_Refund']);

//     if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//       return AppTheme.sage.withOpacity(0.08); // Perfect match
//     } else if ((cloudTotal - gatewayTotal).abs() > 10) {
//       return Colors.red.withOpacity(0.08); // Major mismatch
//     } else {
//       return AppTheme.golden.withOpacity(0.08); // Minor mismatch
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Theme(
//       data: AppTheme.theme,
//       child: Scaffold(
//         backgroundColor: AppTheme.cream,
//         appBar: AppBar(
//           title: const Text('Reconciliation Data'),
//           actions: [
//             // NEW: Verification Export Button
//             // IconButton(
//             //   icon: const Icon(Icons.verified_rounded),
//             //   onPressed: _exportForVerification,
//             //   tooltip: 'Export for Verification',
//             // ),

//             // Regular Export Menu
//             // PopupMenuButton<String>(
//             //   icon: const Icon(Icons.download_rounded),
//             //   tooltip: 'Export Data',
//             //   onSelected: (String format) {
//             //     _exportCurrentData(format);
//             //   },
//             //   itemBuilder: (BuildContext context) => [
//             //     const PopupMenuItem<String>(
//             //       value: 'csv',
//             //       child: Row(
//             //         children: [
//             //           Icon(Icons.table_chart_rounded, size: 18),
//             //           SizedBox(width: 8),
//             //           Text('Export as CSV'),
//             //         ],
//             //       ),
//             //     ),
//             //     const PopupMenuItem<String>(
//             //       value: 'json',
//             //       child: Row(
//             //         children: [
//             //           Icon(Icons.code_rounded, size: 18),
//             //           SizedBox(width: 8),
//             //           Text('Export as JSON'),
//             //         ],
//             //       ),
//             //     ),
//             //   ],
//             // ),

//             // Refresh Button
//             IconButton(
//               icon: const Icon(Icons.refresh_rounded),
//               onPressed: _isLoading ? null : _loadReconData,
//               tooltip: 'Refresh Data',
//             ),
//           ],
//         ),
//         body: FadeTransition(
//           opacity: _fadeAnimation,
//           child: SlideTransition(
//             position: _slideAnimation,
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   // Advanced Filter Component
//                   if (_reconData.isNotEmpty)
//                     FilterComponent(
//                       originalData: _reconData,
//                       onFilterChanged: _handleFilterChanged,
//                     ),

//                   // Filter Results Display
//                   if (_currentFilterSummary != null && _isFilterInitialized)
//                     CompactFilterResultsDisplay(
//                       results: _currentFilterSummary!,
//                       isExpanded: _isResultsExpanded,
//                       onToggle: () {
//                         setState(() {
//                           _isResultsExpanded = !_isResultsExpanded;
//                         });
//                       },
//                     ),

//                   // Data Table Section
//                   _isLoading
//                       ? _buildLoadingState()
//                       : (_filteredData.isEmpty && _isFilterInitialized)
//                           ? _buildEmptyState()
//                           : _reconData.isNotEmpty && !_isFilterInitialized
//                               ? _buildInitializingState()
//                               : _buildDataTableSection(),

//                   // Status bar
//                   // _buildStatusBar(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildLoadingState() {
//     return Container(
//       height: 300,
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: AppTheme.sage.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: const CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//               ),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Loading reconciliation data...',
//               style: TextStyle(
//                 color: AppTheme.sage,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInitializingState() {
//     return Container(
//       height: 200,
//       child: Center(
//         child: Container(
//           padding: const EdgeInsets.all(20),
//           child: const Text(
//             'Initializing filters...',
//             style: TextStyle(
//               color: AppTheme.sage,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDataTableSection() {
//     return Container(
//       margin: const EdgeInsets.all(16),
//       constraints: BoxConstraints(
//         maxHeight: MediaQuery.of(context).size.height * 0.8,
//         minHeight: 400,
//       ),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: AppTheme.darkGreen.withOpacity(0.1),
//             blurRadius: 20,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // Table header with record count and pagination
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   AppTheme.sage.withOpacity(0.1),
//                   AppTheme.sage.withOpacity(0.05),
//                 ],
//               ),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(20),
//                 topRight: Radius.circular(20),
//               ),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Showing ${_getCurrentPageData().length} of ${_filteredData.length} records',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     color: AppTheme.darkGreen,
//                     fontSize: 16,
//                   ),
//                 ),
//                 if (_getTotalPages() > 1)
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         IconButton(
//                           onPressed: _currentPage > 0
//                               ? () => setState(() => _currentPage--)
//                               : null,
//                           icon: const Icon(Icons.chevron_left_rounded),
//                           color: AppTheme.sage,
//                         ),
//                         Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 12),
//                           child: Text(
//                             '${_currentPage + 1} / ${_getTotalPages()}',
//                             style: const TextStyle(
//                               fontWeight: FontWeight.w500,
//                               color: AppTheme.darkGreen,
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           onPressed: _currentPage < _getTotalPages() - 1
//                               ? () => setState(() => _currentPage++)
//                               : null,
//                           icon: const Icon(Icons.chevron_right_rounded),
//                           color: AppTheme.sage,
//                         ),
//                       ],
//                     ),
//                   ),
//               ],
//             ),
//           ),

//           // Compact Data table with multi-line headers
//           Expanded(
//             child: SingleChildScrollView(
//               child: Theme(
//                 data: Theme.of(context).copyWith(
//                   dataTableTheme: DataTableThemeData(
//                     headingRowColor: MaterialStateProperty.all(
//                       AppTheme.sage.withOpacity(0.1),
//                     ),
//                     headingRowHeight:
//                         80, // Increased height for multi-line headers
//                     dataRowHeight: 48, // Compact row height
//                     dataTextStyle: const TextStyle(
//                       color: AppTheme.darkGreen,
//                       fontSize: 11,
//                     ),
//                     columnSpacing: 16, // Reduced spacing between columns
//                     horizontalMargin: 8, // Reduced margin
//                   ),
//                 ),
//                 child: DataTable(
//                   columns: [
//                     DataColumn(label: _buildColumnHeader('Txn Source')),
//                     DataColumn(label: _buildColumnHeader('Txn Type')),
//                     DataColumn(label: _buildColumnHeader('Txn RefNo')),
//                     DataColumn(label: _buildColumnHeader('Machine')),
//                     DataColumn(label: _buildColumnHeader('MID')),
//                     DataColumn(label: _buildColumnHeader('Date')),
//                     DataColumn(label: _buildColumnHeader('Cloud Payment')),
//                     DataColumn(label: _buildColumnHeader('Cloud Refund')),
//                     DataColumn(label: _buildColumnHeader('Cloud MRefund')),
//                     DataColumn(label: _buildColumnHeader('Paytm Payment')),
//                     DataColumn(label: _buildColumnHeader('Paytm Refund')),
//                     DataColumn(label: _buildColumnHeader('PhonePe Payment')),
//                     DataColumn(label: _buildColumnHeader('PhonePe Refund')),
//                     DataColumn(label: _buildColumnHeader('VMSMoney Payment')),
//                     DataColumn(label: _buildColumnHeader('VMSMoney Refund')),
//                     DataColumn(label: _buildColumnHeader('Card Payment')),
//                     DataColumn(label: _buildColumnHeader('Card Refund')),
//                     DataColumn(label: _buildColumnHeader('Sodexo Payment')),
//                     DataColumn(label: _buildColumnHeader('Sodexo Refund')),
//                     DataColumn(label: _buildColumnHeader('HDFC Payment')),
//                     DataColumn(label: _buildColumnHeader('HDFC Refund')),
//                     DataColumn(label: _buildColumnHeader('Cash Payment')),
//                     DataColumn(label: _buildColumnHeader('Status')),
//                   ],
//                   rows: _getCurrentPageData()
//                       .asMap()
//                       .entries
//                       .map<DataRow>((entry) {
//                     final index = entry.key;
//                     final item = entry.value;

//                     // Calculate match status
//                     double cloudTotal = _parseDouble(item['Cloud_Payment']) +
//                         _parseDouble(item['Cloud_Refund']) +
//                         _parseDouble(item['Cloud_MRefund']);
//                     double gatewayTotal = _parseDouble(item['Paytm_Payment']) +
//                         _parseDouble(item['Phonepe_Payment']) +
//                         _parseDouble(item['VMSMoney_Payment']) +
//                         _parseDouble(item['Card_Payment']) +
//                         _parseDouble(item['Sodexo_Payment']) +
//                         _parseDouble(item['HDFC_Payment']) +
//                         _parseDouble(item['CASH_Payment']) -
//                         _parseDouble(item['Paytm_Refund']) -
//                         _parseDouble(item['Phonepe_Refund']) -
//                         _parseDouble(item['VMSMoney_Refund']) -
//                         _parseDouble(item['Card_Refund']) -
//                         _parseDouble(item['Sodexo_Refund']) -
//                         _parseDouble(item['HDFC_Refund']);

//                     String status;
//                     Color statusColor;
//                     if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//                       status = 'Match';
//                       statusColor = AppTheme.sage;
//                     } else {
//                       status = 'Mismatch';
//                       statusColor = Colors.red;
//                     }

//                     return DataRow(
//                       color: MaterialStateProperty.all(_getRowColor(item)),
//                       cells: [
//                         DataCell(_buildCompactCell(
//                             item['Txn_Source']?.toString() ?? '')),
//                         DataCell(_buildCompactCell(
//                             item['Txn_Type']?.toString() ?? '')),
//                         // COPYABLE: Transaction Reference
//                         DataCell(_buildCopyableCell(
//                             item['Txn_RefNo']?.toString() ?? '',
//                             'txn_ref',
//                             index)),
//                         // COPYABLE: Machine
//                         DataCell(_buildCopyableCell(
//                             item['Txn_Machine']?.toString() ?? '',
//                             'machine',
//                             index)),
//                         // COPYABLE: MID
//                         DataCell(_buildCopyableCell(
//                             item['Txn_MID']?.toString() ?? '', 'mid', index)),
//                         DataCell(_buildCompactCell(
//                             item['Txn_Date']?.toString().split('T')[0] ?? '')),
//                         DataCell(_buildCurrencyCell(item['Cloud_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Cloud_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Cloud_MRefund'])),
//                         DataCell(_buildCurrencyCell(item['Paytm_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Paytm_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Phonepe_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Phonepe_Refund'])),
//                         DataCell(_buildCurrencyCell(item['VMSMoney_Payment'])),
//                         DataCell(_buildCurrencyCell(item['VMSMoney_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Card_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Card_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Sodexo_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Sodexo_Refund'])),
//                         DataCell(_buildCurrencyCell(item['HDFC_Payment'])),
//                         DataCell(_buildCurrencyCell(item['HDFC_Refund'])),
//                         DataCell(_buildCurrencyCell(item['CASH_Payment'])),
//                         DataCell(_buildStatusCell(status, statusColor)),
//                       ],
//                     );
//                   }).toList(),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Helper method to build compact text cells
//   Widget _buildCompactCell(String text) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
//       child: Text(
//         text,
//         style: const TextStyle(
//           fontSize: 11,
//           color: AppTheme.darkGreen,
//         ),
//         overflow: TextOverflow.ellipsis,
//         maxLines: 1,
//       ),
//     );
//   }

//   // Helper method to build currency cells - enhanced with highlighting
//   Widget _buildCurrencyCell(dynamic value) {
//     double amount = _parseDouble(value);
//     bool isNonZero = amount != 0.0;

//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
//       decoration: isNonZero
//           ? BoxDecoration(
//               color: AppTheme.golden.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(4),
//               border: Border.all(
//                 color: AppTheme.golden.withOpacity(0.3),
//                 width: 0.5,
//               ),
//             )
//           : null,
//       child: Text(
//         _formatCurrency(value),
//         style: TextStyle(
//           fontSize: 11,
//           color:
//               isNonZero ? AppTheme.darkGreen : AppTheme.sage.withOpacity(0.6),
//           fontWeight: isNonZero ? FontWeight.bold : FontWeight.normal,
//         ),
//         textAlign: TextAlign.right,
//       ),
//     );
//   }

//   // Helper method to build status cells
//   Widget _buildStatusCell(String status, Color statusColor) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             statusColor.withOpacity(0.2),
//             statusColor.withOpacity(0.1),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: statusColor.withOpacity(0.3),
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             status == 'Match'
//                 ? Icons.check_circle_rounded
//                 : Icons.error_rounded,
//             color: statusColor,
//             size: 12,
//           ),
//           const SizedBox(width: 4),
//           Text(
//             status,
//             style: TextStyle(
//               color: statusColor,
//               fontWeight: FontWeight.bold,
//               fontSize: 10,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Container(
//         margin: const EdgeInsets.all(32),
//         padding: const EdgeInsets.all(32),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Colors.white,
//               AppTheme.cream.withOpacity(0.5),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: AppTheme.sage.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Icon(
//                 Icons.search_off_rounded,
//                 size: 64,
//                 color: AppTheme.sage,
//               ),
//             ),
//             const SizedBox(height: 24),
//             const Text(
//               'No data matches your criteria',
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: AppTheme.darkGreen,
//               ),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'Try adjusting your search or filter settings',
//               style: TextStyle(
//                 fontSize: 14,
//                 color: AppTheme.sage,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusBar() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             AppTheme.sage.withOpacity(0.1),
//             AppTheme.sage.withOpacity(0.05),
//           ],
//         ),
//         border: Border(
//           top: BorderSide(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: AppTheme.sage.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(
//               _isLoading ? Icons.sync_rounded : Icons.info_rounded,
//               color: AppTheme.sage,
//               size: 16,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               _statusMessage,
//               style: const TextStyle(
//                 fontSize: 14,
//                 color: AppTheme.darkGreen,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//           if (_isLoading)
//             const SizedBox(
//               width: 16,
//               height: 16,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Future<void> _copyToClipboard(String text, String key) async {
//     if (text.isEmpty) return;

//     try {
//       await Clipboard.setData(ClipboardData(text: text));

//       setState(() {
//         _copiedStates[key] = true;
//       });

//       // Show success snackbar
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(Icons.check_circle_rounded,
//                   color: Colors.white, size: 16),
//               const SizedBox(width: 8),
//               Text('Copied: $text'),
//             ],
//           ),
//           backgroundColor: AppTheme.sage,
//           duration: const Duration(seconds: 1),
//           behavior: SnackBarBehavior.floating,
//           margin: const EdgeInsets.only(bottom: 60, left: 16, right: 16),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//       );

//       // Reset copied state after 2 seconds
//       _copyTimer?.cancel();
//       _copyTimer = Timer(const Duration(seconds: 2), () {
//         if (mounted) {
//           setState(() {
//             _copiedStates[key] = false;
//           });
//         }
//       });
//     } catch (e) {
//       _showSnackBar('Failed to copy: $e', isError: true);
//     }
//   }

//   Widget _buildCopyableCell(String text, String fieldType, int rowIndex) {
//     final copyKey = '${fieldType}_$rowIndex';
//     final isCopied = _copiedStates[copyKey] ?? false;

//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
//       child: InkWell(
//         onTap: text.isNotEmpty ? () => _copyToClipboard(text, copyKey) : null,
//         borderRadius: BorderRadius.circular(4),
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
//           decoration: BoxDecoration(
//             color: text.isNotEmpty
//                 ? (isCopied
//                     ? AppTheme.sage.withOpacity(0.2)
//                     : AppTheme.sage.withOpacity(0.05))
//                 : null,
//             borderRadius: BorderRadius.circular(4),
//             border: text.isNotEmpty
//                 ? Border.all(
//                     color: isCopied
//                         ? AppTheme.sage.withOpacity(0.4)
//                         : AppTheme.sage.withOpacity(0.1),
//                     width: 0.5)
//                 : null,
//           ),
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Expanded(
//                 child: Text(
//                   text,
//                   style: TextStyle(
//                     fontSize: 11,
//                     color: text.isNotEmpty
//                         ? AppTheme.darkGreen
//                         : AppTheme.sage.withOpacity(0.6),
//                     fontWeight:
//                         text.isNotEmpty ? FontWeight.w500 : FontWeight.normal,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                   maxLines: 1,
//                 ),
//               ),
//               if (text.isNotEmpty) ...[
//                 const SizedBox(width: 4),
//                 AnimatedSwitcher(
//                   duration: const Duration(milliseconds: 300),
//                   child: Icon(
//                     isCopied ? Icons.check_rounded : Icons.copy_rounded,
//                     key: ValueKey(isCopied),
//                     color: isCopied
//                         ? AppTheme.sage
//                         : AppTheme.sage.withOpacity(0.6),
//                     size: 12,
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

//6


// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'database_service.dart';
// import 'filter_component.dart';
// import 'filter_results_display.dart';
// import 'services/export_service.dart';

// // Custom Theme Data (matching reference)
// class AppTheme {
//   static const Color sage = Color(0xFF606C38); // Primary green
//   static const Color darkGreen = Color(0xFF283618); // Dark accent
//   static const Color cream = Color(0xFFFEFAE0); // Light background
//   static const Color golden = Color(0xFFDDA15E); // Secondary accent
//   static const Color bronze = Color(0xFFBC6C25); // Primary action
//   static const Color accent = Color(0xFFDDA15E); // Accent color

//   static ThemeData get theme => ThemeData(
//         useMaterial3: true,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: sage,
//           brightness: Brightness.light,
//           background: cream,
//           surface: Colors.white,
//           primary: sage,
//           secondary: golden,
//         ),
//         scaffoldBackgroundColor: cream,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           foregroundColor: darkGreen,
//           titleTextStyle: TextStyle(
//             color: darkGreen,
//             fontSize: 20,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         cardTheme: CardThemeData(
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           color: Colors.white,
//           shadowColor: darkGreen.withOpacity(0.1),
//         ),
//         elevatedButtonTheme: ElevatedButtonThemeData(
//           style: ElevatedButton.styleFrom(
//             elevation: 0,
//             backgroundColor: bronze,
//             foregroundColor: Colors.white,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           ),
//         ),
//         outlinedButtonTheme: OutlinedButtonThemeData(
//           style: OutlinedButton.styleFrom(
//             foregroundColor: sage,
//             side: const BorderSide(color: golden),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           ),
//         ),
//         textButtonTheme: TextButtonThemeData(
//           style: TextButton.styleFrom(
//             foregroundColor: sage,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//         ),
//       );
// }

// class DataScreen extends StatefulWidget {
//   const DataScreen({super.key});

//   @override
//   State<DataScreen> createState() => _DataScreenState();
// }

// class _DataScreenState extends State<DataScreen> with TickerProviderStateMixin {
//   bool _isLoading = false;
//   List<dynamic> _reconData = [];
//   List<dynamic> _filteredData = [];
//   String _statusMessage = '';
//   String _searchQuery = '';
//   String _selectedFilter = 'All';
//   int _currentPage = 0;
//   final int _rowsPerPage = 100;

//   // Animation controllers
//   late AnimationController _fadeController;
//   late AnimationController _slideController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;
//   FilterResults? _currentFilterResults;
//   bool _isFilterInitialized = false;

//   FilterResultsSummary? _currentFilterSummary;
//   bool _isResultsExpanded = false;

//   // Filter options
//   final List<String> _filterOptions = [
//     'All',
//     'Payment Only',
//     'Refund Only',
//     'Mismatched',
//     'Perfect Match'
//   ];

//   // Statistics
//   Map<String, dynamic> _statistics = {};

//   Map<String, bool> _copiedStates = {}; // Track copied states for animations
//   Timer? _copyTimer;

//   @override
//   void initState() {
//     super.initState();
//     _loadReconData();

//     // Initialize animations
//     _fadeController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _slideController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _fadeController,
//       curve: Curves.easeInOut,
//     ));

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _slideController,
//       curve: Curves.easeOutCubic,
//     ));

//     // Start animations
//     _fadeController.forward();
//     _slideController.forward();
//   }

//   @override
//   void dispose() {
//     _copyTimer?.cancel();
//     _fadeController.dispose();
//     _slideController.dispose();
//     super.dispose();
//   }

//   void _handleFilterChanged(FilterResults results) {
//     if (mounted) {
//       setState(() {
//         _filteredData = results.filteredData;
//         _currentFilterResults = results;
//         _currentPage = 0; // Reset pagination
//         _isFilterInitialized = true;

//         _currentFilterSummary =
//             FilterResultsSummary.fromData(results.filteredData);
//       });
//     }
//   }

//   // Helper method to create multi-line column headers
//   // Widget _buildColumnHeader(String text) {
//   //   // Split by spaces and underscores, then join with newlines
//   //   List<String> words = text
//   //       .replaceAll('_', ' ')
//   //       .split(' ')
//   //       .where((word) => word.isNotEmpty)
//   //       .map((word) => word.toLowerCase())
//   //       .toList();

//   //   return Container(
//   //     padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
//   //     child: Text(
//   //       words.join('\n'),
//   //       style: const TextStyle(
//   //         fontWeight: FontWeight.bold,
//   //         color: AppTheme.darkGreen,
//   //         fontSize: 11,
//   //         height: 1.1,
//   //       ),
//   //       textAlign: TextAlign.center,
//   //       maxLines: words.length,
//   //       overflow: TextOverflow.visible,
//   //     ),
//   //   );
//   // }

// //2

//   Widget _buildColumnHeader(String text) {
//     // Handle specific cases for VMS Money fields
//     String displayText;
//     if (text.toLowerCase().contains('vmsmoney payment')) {
//       displayText = 'VMS\nMoney\nPayment';
//     } else if (text.toLowerCase().contains('vmsmoney refund')) {
//       displayText = 'VMS\nMoney\nRefund';
//     } else {
//       // Split by spaces and underscores, then join with newlines for other fields
//       List<String> words = text
//           .replaceAll('_', ' ')
//           .split(' ')
//           .where((word) => word.isNotEmpty)
//           .map((word) => word.toLowerCase())
//           .toList();
//       displayText = words.join('\n');
//     }

//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
//       constraints: const BoxConstraints(maxWidth: 80),
//       child: Text(
//         displayText,
//         style: const TextStyle(
//           fontWeight: FontWeight.bold,
//           color: AppTheme.darkGreen,
//           fontSize: 11,
//           height: 1.1,
//         ),
//         textAlign: TextAlign.center,
//         maxLines: 3, // Allow up to 3 lines
//         overflow: TextOverflow.ellipsis,
//       ),
//     );
//   }

//   Future<void> _loadReconData() async {
//     setState(() {
//       _isLoading = true;
//       _statusMessage = 'Loading reconciliation data...';
//     });

//     try {
//       final response = await DatabaseService.getReconSummary();
//       if (response['status'] == 'success') {
//         setState(() {
//           _reconData = response['data'] ?? [];
//           _filteredData = List.from(_reconData);
//           _statusMessage =
//               'Data loaded successfully (${_reconData.length} records)';
//           _currentFilterSummary = FilterResultsSummary.fromData(_reconData);
//         });

//         _calculateStatistics();
//         _applyFilters();
//       } else {
//         setState(() {
//           _statusMessage = 'Failed to load data: ${response['error']}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _statusMessage = 'Error loading data: $e';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   // MISSING METHOD: _performVerificationExport
//   Future<void> _performVerificationExport({bool clearFilters = false}) async {
//     try {
//       List<dynamic> dataToExport;

//       if (clearFilters) {
//         // Export ALL data (unfiltered)
//         dataToExport = _reconData;
//         _showSnackBar('Exporting ALL ${_reconData.length} records...',
//             isError: false);
//       } else {
//         // Export filtered data
//         dataToExport = _filteredData;
//         _showSnackBar('Exporting ${_filteredData.length} filtered records...',
//             isError: false);
//       }

//       // Prepare data for export with exact database structure
//       List<dynamic> exportData =
//           ExportService.prepareDataForExport(dataToExport);

//       // Export for verification
//       String? filePath = await ExportService.exportForVerification(
//           exportData, 'reconciliation_data');

//       if (filePath != null) {
//         _showSnackBar('✅ Verification export successful!', isError: false);
//         _showVerificationSuccessDialog(filePath, dataToExport.length);
//       } else {
//         _showSnackBar('❌ Verification export failed', isError: true);
//       }
//     } catch (e) {
//       _showSnackBar('❌ Export error: $e', isError: true);
//     }
//   }

//   Future<void> _exportForVerification() async {
//     try {
//       // Check if we have data
//       if (_reconData.isEmpty) {
//         _showSnackBar('No data loaded from database', isError: true);
//         return;
//       }

//       // Show filter status first
//       // _showFilterStatusDialog();
//     } catch (e) {
//       _showSnackBar('❌ Export preparation error: $e', isError: true);
//     }
//   }

//   // void _showFilterStatusDialog() {
//   //   int totalRows = _reconData.length;
//   //   int filteredRows = _filteredData.length;
//   //   int hiddenRows = totalRows - filteredRows;

//   //   showDialog(
//   //     context: context,
//   //     builder: (context) => AlertDialog(
//   //       title: const Row(
//   //         children: [
//   //           Icon(Icons.filter_list_rounded, color: AppTheme.sage),
//   //           SizedBox(width: 8),
//   //           Text('Export Options'),
//   //         ],
//   //       ),
//   //       content: Column(
//   //         mainAxisSize: MainAxisSize.min,
//   //         crossAxisAlignment: CrossAxisAlignment.start,
//   //         children: [
//   //           Container(
//   //             padding: const EdgeInsets.all(12),
//   //             decoration: BoxDecoration(
//   //               color: AppTheme.cream.withOpacity(0.5),
//   //               borderRadius: BorderRadius.circular(8),
//   //               border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//   //             ),
//   //             child: Column(
//   //               crossAxisAlignment: CrossAxisAlignment.start,
//   //               children: [
//   //                 Text('📊 Data Status:',
//   //                     style: const TextStyle(fontWeight: FontWeight.bold)),
//   //                 const SizedBox(height: 8),
//   //                 Text('• Total Database Rows: $totalRows'),
//   //                 Text('• Currently Filtered: $filteredRows'),
//   //                 Text('• Hidden by Filters: $hiddenRows'),
//   //               ],
//   //             ),
//   //           ),
//   //           const SizedBox(height: 16),
//   //           if (hiddenRows > 0) ...[
//   //             Container(
//   //               padding: const EdgeInsets.all(12),
//   //               decoration: BoxDecoration(
//   //                 color: Colors.orange.withOpacity(0.1),
//   //                 borderRadius: BorderRadius.circular(8),
//   //                 border: Border.all(color: Colors.orange.withOpacity(0.3)),
//   //               ),
//   //               child: Column(
//   //                 crossAxisAlignment: CrossAxisAlignment.start,
//   //                 children: [
//   //                   const Row(
//   //                     children: [
//   //                       Icon(Icons.warning_rounded,
//   //                           color: Colors.orange, size: 16),
//   //                       SizedBox(width: 4),
//   //                       Text('Active Filters Detected',
//   //                           style: TextStyle(
//   //                               fontWeight: FontWeight.bold,
//   //                               color: Colors.orange)),
//   //                     ],
//   //                   ),
//   //                   const SizedBox(height: 8),
//   //                   Text('$hiddenRows rows are hidden by current filters.'),
//   //                   const SizedBox(height: 8),
//   //                   const Text(
//   //                       'For accurate verification, consider exporting all data.'),
//   //                 ],
//   //               ),
//   //             ),
//   //           ] else ...[
//   //             Container(
//   //               padding: const EdgeInsets.all(12),
//   //               decoration: BoxDecoration(
//   //                 color: Colors.green.withOpacity(0.1),
//   //                 borderRadius: BorderRadius.circular(8),
//   //                 border: Border.all(color: Colors.green.withOpacity(0.3)),
//   //               ),
//   //               child: const Column(
//   //                 crossAxisAlignment: CrossAxisAlignment.start,
//   //                 children: [
//   //                   Row(
//   //                     children: [
//   //                       Icon(Icons.check_circle_rounded,
//   //                           color: Colors.green, size: 16),
//   //                       SizedBox(width: 4),
//   //                       Text('No Active Filters',
//   //                           style: TextStyle(
//   //                               fontWeight: FontWeight.bold,
//   //                               color: Colors.green)),
//   //                     ],
//   //                   ),
//   //                   SizedBox(height: 8),
//   //                   Text('All data is visible and ready for export.'),
//   //                 ],
//   //               ),
//   //             ),
//   //           ],
//   //           const SizedBox(height: 16),
//   //           const Text('Choose export option:',
//   //               style: TextStyle(fontWeight: FontWeight.w600)),
//   //         ],
//   //       ),
//   //       actions: [
//   //         TextButton(
//   //           onPressed: () => Navigator.pop(context),
//   //           child: const Text('Cancel'),
//   //         ),
//   //         if (hiddenRows > 0) ...[
//   //           OutlinedButton(
//   //             onPressed: () {
//   //               Navigator.pop(context);
//   //               _performVerificationExport(clearFilters: false);
//   //             },
//   //             child: Text('Export Filtered ($filteredRows rows)'),
//   //           ),
//   //           const SizedBox(width: 8),
//   //           ElevatedButton(
//   //             onPressed: () {
//   //               Navigator.pop(context);
//   //               _performVerificationExport(clearFilters: true);
//   //             },
//   //             style: ElevatedButton.styleFrom(
//   //               backgroundColor: AppTheme.sage,
//   //               foregroundColor: Colors.white,
//   //             ),
//   //             child: Text('Export All ($totalRows rows)'),
//   //           ),
//   //         ] else ...[
//   //           ElevatedButton(
//   //             onPressed: () {
//   //               Navigator.pop(context);
//   //               _performVerificationExport(clearFilters: false);
//   //             },
//   //             style: ElevatedButton.styleFrom(
//   //               backgroundColor: AppTheme.sage,
//   //               foregroundColor: Colors.white,
//   //             ),
//   //             child: Text('Export All ($totalRows rows)'),
//   //           ),
//   //         ],
//   //       ],
//   //     ),
//   //   );
//   // }

//   // NEW: Show verification success dialog
//   void _showVerificationSuccessDialog(String filePath, int exportedRows) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Row(
//             children: [
//               Icon(Icons.verified_rounded, color: Colors.green),
//               SizedBox(width: 8),
//               Text('Verification Export Complete'),
//             ],
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.green.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.green.withOpacity(0.3)),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('✅ Export Successful',
//                         style: const TextStyle(
//                             fontWeight: FontWeight.bold, color: Colors.green)),
//                     const SizedBox(height: 8),
//                     Text('• File: ${filePath.split('/').last}'),
//                     Text('• Rows Exported: $exportedRows'),
//                     Text('• Columns: 22 (matching database)'),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 16),
//               const Text('📋 Next Steps:',
//                   style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 8),
//               const Text(
//                   '1. Copy this file to your verification script folder'),
//               const Text('2. Run: python data_verification.py'),
//               const Text('3. Select this exported file for comparison'),
//               const Text('4. Check the verification results'),
//               const SizedBox(height: 16),
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: AppTheme.golden.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: const Text(
//                     '💡 Tip: Use "Share File" to transfer via WhatsApp/Email',
//                     style:
//                         TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('Close'),
//             ),
//             OutlinedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _showFileLocation(filePath);
//               },
//               child: const Text('Show Location'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 ExportService.shareFile(filePath, 'verification_export');
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppTheme.sage,
//                 foregroundColor: Colors.white,
//               ),
//               child: const Text('Share File'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _showFileLocation(String filePath) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('File Location'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('File saved to:',
//                 style: TextStyle(fontWeight: FontWeight.bold)),
//             const SizedBox(height: 8),
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: AppTheme.cream.withOpacity(0.5),
//                 borderRadius: BorderRadius.circular(4),
//               ),
//               child: SelectableText(filePath,
//                   style:
//                       const TextStyle(fontSize: 12, fontFamily: 'monospace')),
//             ),
//             const SizedBox(height: 16),
//             const Text('To access this file:'),
//             const Text('• Open File Manager'),
//             const Text('• Navigate to Android/data/[your_app]/files/'),
//             const Text('• Look for verification_reconciliation_data_*.csv'),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _exportCurrentData(String format) async {
//     try {
//       if (_filteredData.isEmpty) {
//         _showSnackBar('No data to export', isError: true);
//         return;
//       }

//       _showSnackBar('Preparing export...', isError: false);

//       List<dynamic> exportData =
//           ExportService.prepareDataForExport(_filteredData);

//       String? filePath;
//       String fileName = 'reconciliation_data';

//       if (format.toLowerCase() == 'csv') {
//         filePath = await ExportService.exportToCSV(exportData, fileName);
//       } else if (format.toLowerCase() == 'json') {
//         filePath = await ExportService.exportToJSON(exportData, fileName);
//       }

//       if (filePath != null) {
//         _showSnackBar('✅ Export successful!', isError: false);
//         _showExportDialog(filePath, fileName);
//       } else {
//         _showSnackBar('❌ Export failed', isError: true);
//       }
//     } catch (e) {
//       _showSnackBar('❌ Export error: $e', isError: true);
//     }
//   }

//   // EXISTING: Regular export dialog
//   void _showExportDialog(String filePath, String fileName) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text('Export Successful'),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text('File saved: ${filePath.split('/').last}'),
//               Text('Records: ${_filteredData.length}'),
//               const SizedBox(height: 16),
//               const Text('What would you like to do?'),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('Close'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 ExportService.shareFile(filePath, fileName);
//               },
//               child: const Text('Share File'),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   // UPDATED: SnackBar helper
//   void _showSnackBar(String message, {required bool isError}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: isError ? Colors.red : AppTheme.sage,
//         duration: Duration(seconds: isError ? 4 : 2),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   // Calculate statistics from the data
//   void _calculateStatistics() {
//     if (_reconData.isEmpty) return;

//     int totalTransactions = _reconData.length;
//     double totalCloudAmount = 0;
//     double totalGatewayAmount = 0;
//     int perfectMatches = 0;
//     int mismatches = 0;

//     for (var record in _reconData) {
//       // Calculate cloud total (including MRefund)
//       double cloudPayment = _parseDouble(record['Cloud_Payment']);
//       double cloudRefund = _parseDouble(record['Cloud_Refund']);
//       double cloudMRefund = _parseDouble(record['Cloud_MRefund']);
//       double cloudTotal = cloudPayment + cloudRefund + cloudMRefund;
//       totalCloudAmount += cloudTotal;

//       // Calculate gateway total
//       double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//           _parseDouble(record['Phonepe_Payment']) +
//           _parseDouble(record['VMSMoney_Payment']) +
//           _parseDouble(record['Card_Payment']) +
//           _parseDouble(record['Sodexo_Payment']) +
//           _parseDouble(record['HDFC_Payment']) +
//           _parseDouble(record['CASH_Payment']) -
//           _parseDouble(record['Paytm_Refund']) -
//           _parseDouble(record['Phonepe_Refund']) -
//           _parseDouble(record['VMSMoney_Refund']) -
//           _parseDouble(record['Card_Refund']) -
//           _parseDouble(record['Sodexo_Refund']) -
//           _parseDouble(record['HDFC_Refund']);

//       totalGatewayAmount += gatewayTotal;

//       // Check for perfect match
//       if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//         perfectMatches++;
//       } else {
//         mismatches++;
//       }
//     }

//     setState(() {
//       _statistics = {
//         'totalTransactions': totalTransactions,
//         'totalCloudAmount': totalCloudAmount,
//         'totalGatewayAmount': totalGatewayAmount,
//         'perfectMatches': perfectMatches,
//         'mismatches': mismatches,
//         'matchPercentage': totalTransactions > 0
//             ? (perfectMatches / totalTransactions * 100)
//             : 0,
//         'amountDifference': totalCloudAmount - totalGatewayAmount,
//       };
//     });
//   }

//   // Parse double values safely - returns "-" for zero values
//   double _parseDouble(dynamic value) {
//     if (value == null) return 0.0;
//     if (value is double) return value;
//     if (value is int) return value.toDouble();
//     if (value is String) {
//       return double.tryParse(value) ?? 0.0;
//     }
//     return 0.0;
//   }

//   // Format currency - returns "-" for zero values
//   String _formatCurrency(dynamic value) {
//     double amount = _parseDouble(value);
//     if (amount == 0.0) return '-';
//     return '₹${amount.toStringAsFixed(2)}';
//   }

//   // Apply search and filter
//   void _applyFilters() {
//     List<dynamic> filtered = List.from(_reconData);

//     // Apply search filter
//     if (_searchQuery.isNotEmpty) {
//       filtered = filtered.where((record) {
//         return record['Txn_RefNo']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true ||
//             record['Txn_Machine']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true ||
//             record['Txn_MID']
//                     ?.toString()
//                     .toLowerCase()
//                     .contains(_searchQuery.toLowerCase()) ==
//                 true;
//       }).toList();
//     }

//     // Apply category filter
//     switch (_selectedFilter) {
//       case 'Payment Only':
//         filtered = filtered.where((record) {
//           double totalPayments = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']);
//           return totalPayments > 0;
//         }).toList();
//         break;
//       case 'Refund Only':
//         filtered = filtered.where((record) {
//           double totalRefunds = _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']) +
//               _parseDouble(record['Paytm_Refund']) +
//               _parseDouble(record['Phonepe_Refund']) +
//               _parseDouble(record['VMSMoney_Refund']) +
//               _parseDouble(record['Card_Refund']) +
//               _parseDouble(record['Sodexo_Refund']) +
//               _parseDouble(record['HDFC_Refund']);
//           return totalRefunds > 0;
//         }).toList();
//         break;
//       case 'Mismatched':
//         filtered = filtered.where((record) {
//           double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']);
//           double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']) -
//               _parseDouble(record['Paytm_Refund']) -
//               _parseDouble(record['Phonepe_Refund']) -
//               _parseDouble(record['VMSMoney_Refund']) -
//               _parseDouble(record['Card_Refund']) -
//               _parseDouble(record['Sodexo_Refund']) -
//               _parseDouble(record['HDFC_Refund']);
//           return (cloudTotal - gatewayTotal).abs() >= 0.01;
//         }).toList();
//         break;
//       case 'Perfect Match':
//         filtered = filtered.where((record) {
//           double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//               _parseDouble(record['Cloud_Refund']) +
//               _parseDouble(record['Cloud_MRefund']);
//           double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//               _parseDouble(record['Phonepe_Payment']) +
//               _parseDouble(record['VMSMoney_Payment']) +
//               _parseDouble(record['Card_Payment']) +
//               _parseDouble(record['Sodexo_Payment']) +
//               _parseDouble(record['HDFC_Payment']) +
//               _parseDouble(record['CASH_Payment']) -
//               _parseDouble(record['Paytm_Refund']) -
//               _parseDouble(record['Phonepe_Refund']) -
//               _parseDouble(record['VMSMoney_Refund']) -
//               _parseDouble(record['Card_Refund']) -
//               _parseDouble(record['Sodexo_Refund']) -
//               _parseDouble(record['HDFC_Refund']);
//           return (cloudTotal - gatewayTotal).abs() < 0.01;
//         }).toList();
//         break;
//     }

//     setState(() {
//       _filteredData = filtered;
//       _currentPage = 0; // Reset to first page when filtering
//     });
//   }

//   // Get current page data
//   List<dynamic> _getCurrentPageData() {
//     int startIndex = _currentPage * _rowsPerPage;
//     int endIndex = (startIndex + _rowsPerPage).clamp(0, _filteredData.length);
//     return _filteredData.sublist(startIndex, endIndex);
//   }

//   // Get total pages
//   int _getTotalPages() {
//     return (_filteredData.length / _rowsPerPage).ceil();
//   }

//   // Get row color based on match status
//   Color? _getRowColor(Map<String, dynamic> record) {
//     double cloudTotal = _parseDouble(record['Cloud_Payment']) +
//         _parseDouble(record['Cloud_Refund']) +
//         _parseDouble(record['Cloud_MRefund']);
//     double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
//         _parseDouble(record['Phonepe_Payment']) +
//         _parseDouble(record['VMSMoney_Payment']) +
//         _parseDouble(record['Card_Payment']) +
//         _parseDouble(record['Sodexo_Payment']) +
//         _parseDouble(record['HDFC_Payment']) +
//         _parseDouble(record['CASH_Payment']) -
//         _parseDouble(record['Paytm_Refund']) -
//         _parseDouble(record['Phonepe_Refund']) -
//         _parseDouble(record['VMSMoney_Refund']) -
//         _parseDouble(record['Card_Refund']) -
//         _parseDouble(record['Sodexo_Refund']) -
//         _parseDouble(record['HDFC_Refund']);

//     if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//       return AppTheme.sage.withOpacity(0.08); // Perfect match
//     } else if ((cloudTotal - gatewayTotal).abs() > 10) {
//       return Colors.red.withOpacity(0.08); // Major mismatch
//     } else {
//       return AppTheme.golden.withOpacity(0.08); // Minor mismatch
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Theme(
//       data: AppTheme.theme,
//       child: Scaffold(
//         backgroundColor: AppTheme.cream,
//         appBar: AppBar(
//           title: const Text('Reconciliation Data'),
//           actions: [
//             // NEW: Verification Export Button
//             // IconButton(
//             //   icon: const Icon(Icons.verified_rounded),
//             //   onPressed: _exportForVerification,
//             //   tooltip: 'Export for Verification',
//             // ),

//             // Regular Export Menu
//             // PopupMenuButton<String>(
//             //   icon: const Icon(Icons.download_rounded),
//             //   tooltip: 'Export Data',
//             //   onSelected: (String format) {
//             //     _exportCurrentData(format);
//             //   },
//             //   itemBuilder: (BuildContext context) => [
//             //     const PopupMenuItem<String>(
//             //       value: 'csv',
//             //       child: Row(
//             //         children: [
//             //           Icon(Icons.table_chart_rounded, size: 18),
//             //           SizedBox(width: 8),
//             //           Text('Export as CSV'),
//             //         ],
//             //       ),
//             //     ),
//             //     const PopupMenuItem<String>(
//             //       value: 'json',
//             //       child: Row(
//             //         children: [
//             //           Icon(Icons.code_rounded, size: 18),
//             //           SizedBox(width: 8),
//             //           Text('Export as JSON'),
//             //         ],
//             //       ),
//             //     ),
//             //   ],
//             // ),

//             // Refresh Button
//             IconButton(
//               icon: const Icon(Icons.refresh_rounded),
//               onPressed: _isLoading ? null : _loadReconData,
//               tooltip: 'Refresh Data',
//             ),
//           ],
//         ),
//         body: FadeTransition(
//           opacity: _fadeAnimation,
//           child: SlideTransition(
//             position: _slideAnimation,
//             child: SingleChildScrollView(
//               child: Column(
//                 children: [
//                   // Advanced Filter Component
//                   if (_reconData.isNotEmpty)
//                     FilterComponent(
//                       originalData: _reconData,
//                       onFilterChanged: _handleFilterChanged,
//                     ),

//                   // Filter Results Display
//                   if (_currentFilterSummary != null && _isFilterInitialized)
//                     CompactFilterResultsDisplay(
//                       results: _currentFilterSummary!,
//                       isExpanded: _isResultsExpanded,
//                       onToggle: () {
//                         setState(() {
//                           _isResultsExpanded = !_isResultsExpanded;
//                         });
//                       },
//                     ),

//                   // Data Table Section
//                   _isLoading
//                       ? _buildLoadingState()
//                       : (_filteredData.isEmpty && _isFilterInitialized)
//                           ? _buildEmptyState()
//                           : _reconData.isNotEmpty && !_isFilterInitialized
//                               ? _buildInitializingState()
//                               : _buildDataTableSection(),

//                   // Status bar
//                   // _buildStatusBar(),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildLoadingState() {
//     return Container(
//       height: 300,
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: AppTheme.sage.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: const CircularProgressIndicator(
//                 valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//               ),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Loading reconciliation data...',
//               style: TextStyle(
//                 color: AppTheme.sage,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInitializingState() {
//     return Container(
//       height: 200,
//       child: Center(
//         child: Container(
//           padding: const EdgeInsets.all(20),
//           child: const Text(
//             'Initializing filters...',
//             style: TextStyle(
//               color: AppTheme.sage,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ),
//     );
//   }



// Widget _buildDataTableSection() {
//   return Container(
//     margin: const EdgeInsets.all(16),
//     constraints: BoxConstraints(
//       maxHeight: MediaQuery.of(context).size.height * 0.8,
//       minHeight: 400,
//     ),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(20),
//       boxShadow: [
//         BoxShadow(
//           color: AppTheme.darkGreen.withOpacity(0.1),
//           blurRadius: 20,
//           offset: const Offset(0, 6),
//         ),
//       ],
//     ),
//     child: Column(
//       children: [
//         // Table header with record count and pagination
//         Container(
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 AppTheme.sage.withOpacity(0.1),
//                 AppTheme.sage.withOpacity(0.05),
//               ],
//             ),
//             borderRadius: const BorderRadius.only(
//               topLeft: Radius.circular(20),
//               topRight: Radius.circular(20),
//             ),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Showing ${_getCurrentPageData().length} of ${_filteredData.length} records',
//                 style: const TextStyle(
//                   fontWeight: FontWeight.w600,
//                   color: AppTheme.darkGreen,
//                   fontSize: 16,
//                 ),
//               ),
//               if (_getTotalPages() > 1)
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       IconButton(
//                         onPressed: _currentPage > 0
//                             ? () => setState(() => _currentPage--)
//                             : null,
//                         icon: const Icon(Icons.chevron_left_rounded),
//                         color: AppTheme.sage,
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         child: Text(
//                           '${_currentPage + 1} / ${_getTotalPages()}',
//                           style: const TextStyle(
//                             fontWeight: FontWeight.w500,
//                             color: AppTheme.darkGreen,
//                           ),
//                         ),
//                       ),
//                       IconButton(
//                         onPressed: _currentPage < _getTotalPages() - 1
//                             ? () => setState(() => _currentPage++)
//                             : null,
//                         icon: const Icon(Icons.chevron_right_rounded),
//                         color: AppTheme.sage,
//                       ),
//                     ],
//                   ),
//                 ),
//             ],
//           ),
//         ),

//         // DataTable with sticky headers and horizontal scrolling
//         Expanded(
//           child: SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: SingleChildScrollView(
//               scrollDirection: Axis.vertical,
//               child: Theme(
//                 data: Theme.of(context).copyWith(
//                   dataTableTheme: DataTableThemeData(
//                     headingRowColor: MaterialStateProperty.all(
//                       AppTheme.sage.withOpacity(0.1),
//                     ),
//                     headingRowHeight: 80, // Increased height for multi-line headers
//                     dataRowHeight: 48, // Compact row height
//                     dataTextStyle: const TextStyle(
//                       color: AppTheme.darkGreen,
//                       fontSize: 11,
//                     ),
//                     columnSpacing: 16, // Reduced spacing between columns
//                     horizontalMargin: 8, // Reduced margin
//                   ),
//                 ),
//                 child: DataTable(
//                   headingRowHeight: 80,
//                   columns: [
//                     DataColumn(label: _buildColumnHeader('Txn Source')),
//                     DataColumn(label: _buildColumnHeader('Txn Type')),
//                     DataColumn(label: _buildColumnHeader('Txn RefNo')),
//                     DataColumn(label: _buildColumnHeader('Machine')),
//                     DataColumn(label: _buildColumnHeader('MID')),
//                     DataColumn(label: _buildColumnHeader('Date')),
//                     DataColumn(label: _buildColumnHeader('Cloud Payment')),
//                     DataColumn(label: _buildColumnHeader('Cloud Refund')),
//                     DataColumn(label: _buildColumnHeader('Cloud MRefund')),
//                     DataColumn(label: _buildColumnHeader('Paytm Payment')),
//                     DataColumn(label: _buildColumnHeader('Paytm Refund')),
//                     DataColumn(label: _buildColumnHeader('PhonePe Payment')),
//                     DataColumn(label: _buildColumnHeader('PhonePe Refund')),
//                     DataColumn(label: _buildColumnHeader('VMSMoney Payment')),
//                     DataColumn(label: _buildColumnHeader('VMSMoney Refund')),
//                     DataColumn(label: _buildColumnHeader('Card Payment')),
//                     DataColumn(label: _buildColumnHeader('Card Refund')),
//                     DataColumn(label: _buildColumnHeader('Sodexo Payment')),
//                     DataColumn(label: _buildColumnHeader('Sodexo Refund')),
//                     DataColumn(label: _buildColumnHeader('HDFC Payment')),
//                     DataColumn(label: _buildColumnHeader('HDFC Refund')),
//                     DataColumn(label: _buildColumnHeader('Cash Payment')),
//                     DataColumn(label: _buildColumnHeader('Status')),
//                   ],
//                   rows: _getCurrentPageData()
//                       .asMap()
//                       .entries
//                       .map<DataRow>((entry) {
//                     final index = entry.key;
//                     final item = entry.value;

//                     // Calculate match status
//                     double cloudTotal = _parseDouble(item['Cloud_Payment']) +
//                         _parseDouble(item['Cloud_Refund']) +
//                         _parseDouble(item['Cloud_MRefund']);
//                     double gatewayTotal = _parseDouble(item['Paytm_Payment']) +
//                         _parseDouble(item['Phonepe_Payment']) +
//                         _parseDouble(item['VMSMoney_Payment']) +
//                         _parseDouble(item['Card_Payment']) +
//                         _parseDouble(item['Sodexo_Payment']) +
//                         _parseDouble(item['HDFC_Payment']) +
//                         _parseDouble(item['CASH_Payment']) -
//                         _parseDouble(item['Paytm_Refund']) -
//                         _parseDouble(item['Phonepe_Refund']) -
//                         _parseDouble(item['VMSMoney_Refund']) -
//                         _parseDouble(item['Card_Refund']) -
//                         _parseDouble(item['Sodexo_Refund']) -
//                         _parseDouble(item['HDFC_Refund']);

//                     String status;
//                     Color statusColor;
//                     if ((cloudTotal - gatewayTotal).abs() < 0.01) {
//                       status = 'Match';
//                       statusColor = AppTheme.sage;
//                     } else {
//                       status = 'Mismatch';
//                       statusColor = Colors.red;
//                     }

//                     return DataRow(
//                       color: MaterialStateProperty.all(_getRowColor(item)),
//                       cells: [
//                         DataCell(_buildCompactCell(
//                             item['Txn_Source']?.toString() ?? '')),
//                         DataCell(_buildCompactCell(
//                             item['Txn_Type']?.toString() ?? '')),
//                         // COPYABLE: Transaction Reference
//                         DataCell(_buildCopyableCell(
//                             item['Txn_RefNo']?.toString() ?? '',
//                             'txn_ref',
//                             index)),
//                         // COPYABLE: Machine
//                         DataCell(_buildCopyableCell(
//                             item['Txn_Machine']?.toString() ?? '',
//                             'machine',
//                             index)),
//                         // COPYABLE: MID
//                         DataCell(_buildCopyableCell(
//                             item['Txn_MID']?.toString() ?? '', 'mid', index)),
//                         DataCell(_buildCompactCell(
//                             item['Txn_Date']?.toString().split('T')[0] ?? '')),
//                         DataCell(_buildCurrencyCell(item['Cloud_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Cloud_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Cloud_MRefund'])),
//                         DataCell(_buildCurrencyCell(item['Paytm_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Paytm_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Phonepe_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Phonepe_Refund'])),
//                         DataCell(_buildCurrencyCell(item['VMSMoney_Payment'])),
//                         DataCell(_buildCurrencyCell(item['VMSMoney_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Card_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Card_Refund'])),
//                         DataCell(_buildCurrencyCell(item['Sodexo_Payment'])),
//                         DataCell(_buildCurrencyCell(item['Sodexo_Refund'])),
//                         DataCell(_buildCurrencyCell(item['HDFC_Payment'])),
//                         DataCell(_buildCurrencyCell(item['HDFC_Refund'])),
//                         DataCell(_buildCurrencyCell(item['CASH_Payment'])),
//                         DataCell(_buildStatusCell(status, statusColor)),
//                       ],
//                     );
//                   }                  ).toList(),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // The existing helper methods (_buildCompactCell, _buildCurrencyCell, _buildCopyableCell, _buildStatusCell) 
// // are used with the DataTable implementation - no custom cell builders needed
// // Add these new helper methods for the sticky table implementation

// Widget _buildStickyHeaderCell(String text, double width) {
//   return Container(
//     width: width,
//     height: 80,
//     padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
//     decoration: BoxDecoration(
//       border: Border(
//         right: BorderSide(
//           color: AppTheme.sage.withOpacity(0.2),
//           width: 0.5,
//         ),
//       ),
//     ),
//     child: _buildColumnHeader(text),
//   );
// }

// Widget _buildDataCell(String text, double width) {
//   return Container(
//     width: width,
//     height: 48,
//     padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
//     decoration: BoxDecoration(
//       border: Border(
//         right: BorderSide(
//           color: AppTheme.sage.withOpacity(0.1),
//           width: 0.5,
//         ),
//       ),
//     ),
//     child: Align(
//       alignment: Alignment.centerLeft,
//       child: Text(
//         text,
//         style: const TextStyle(
//           fontSize: 11,
//           color: AppTheme.darkGreen,
//         ),
//         overflow: TextOverflow.ellipsis,
//         maxLines: 1,
//       ),
//     ),
//   );
// }

// Widget _buildCurrencyDataCell(dynamic value, double width) {
//   double amount = _parseDouble(value);
//   bool isNonZero = amount != 0.0;

//   return Container(
//     width: width,
//     height: 48,
//     padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
//     decoration: BoxDecoration(
//       color: isNonZero ? AppTheme.golden.withOpacity(0.15) : null,
//       border: Border(
//         right: BorderSide(
//           color: AppTheme.sage.withOpacity(0.1),
//           width: 0.5,
//         ),
//       ),
//     ),
//     child: Align(
//       alignment: Alignment.centerRight,
//       child: Text(
//         _formatCurrency(value),
//         style: TextStyle(
//           fontSize: 11,
//           color: isNonZero ? AppTheme.darkGreen : AppTheme.sage.withOpacity(0.6),
//           fontWeight: isNonZero ? FontWeight.bold : FontWeight.normal,
//         ),
//       ),
//     ),
//   );
// }

// Widget _buildCopyableDataCell(String text, String fieldType, int rowIndex, double width) {
//   final copyKey = '${fieldType}_$rowIndex';
//   final isCopied = _copiedStates[copyKey] ?? false;

//   return Container(
//     width: width,
//     height: 48,
//     decoration: BoxDecoration(
//       border: Border(
//         right: BorderSide(
//           color: AppTheme.sage.withOpacity(0.1),
//           width: 0.5,
//         ),
//       ),
//     ),
//     child: InkWell(
//       onTap: text.isNotEmpty ? () => _copyToClipboard(text, copyKey) : null,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//         decoration: BoxDecoration(
//           color: text.isNotEmpty
//               ? (isCopied
//                   ? AppTheme.sage.withOpacity(0.2)
//                   : AppTheme.sage.withOpacity(0.05))
//               : null,
//           border: text.isNotEmpty
//               ? Border.all(
//                   color: isCopied
//                       ? AppTheme.sage.withOpacity(0.4)
//                       : AppTheme.sage.withOpacity(0.1),
//                   width: 0.5)
//               : null,
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               child: Text(
//                 text,
//                 style: TextStyle(
//                   fontSize: 11,
//                   color: text.isNotEmpty
//                       ? AppTheme.darkGreen
//                       : AppTheme.sage.withOpacity(0.6),
//                   fontWeight: text.isNotEmpty ? FontWeight.w500 : FontWeight.normal,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//                 maxLines: 1,
//               ),
//             ),
//             if (text.isNotEmpty) ...[
//               const SizedBox(width: 4),
//               AnimatedSwitcher(
//                 duration: const Duration(milliseconds: 300),
//                 child: Icon(
//                   isCopied ? Icons.check_rounded : Icons.copy_rounded,
//                   key: ValueKey(isCopied),
//                   color: isCopied ? AppTheme.sage : AppTheme.sage.withOpacity(0.6),
//                   size: 12,
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     ),
//   );
// }

// Widget _buildStatusDataCell(String status, Color statusColor, double width) {
//   return Container(
//     width: width,
//     height: 48,
//     padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
//     decoration: BoxDecoration(
//       border: Border(
//         right: BorderSide(
//           color: AppTheme.sage.withOpacity(0.1),
//           width: 0.5,
//         ),
//       ),
//     ),
//     child: Center(
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               statusColor.withOpacity(0.2),
//               statusColor.withOpacity(0.1),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(
//             color: statusColor.withOpacity(0.3),
//           ),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               status == 'Match' ? Icons.check_circle_rounded : Icons.error_rounded,
//               color: statusColor,
//               size: 12,
//             ),
//             const SizedBox(width: 4),
//             Text(
//               status,
//               style: TextStyle(
//                 color: statusColor,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 10,
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }

//   // Helper method to build compact text cells
//   Widget _buildCompactCell(String text) {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
//       child: Text(
//         text,
//         style: const TextStyle(
//           fontSize: 11,
//           color: AppTheme.darkGreen,
//         ),
//         overflow: TextOverflow.ellipsis,
//         maxLines: 1,
//       ),
//     );
//   }

//   // Helper method to build currency cells - enhanced with highlighting
//   Widget _buildCurrencyCell(dynamic value) {
//     double amount = _parseDouble(value);
//     bool isNonZero = amount != 0.0;

//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
//       decoration: isNonZero
//           ? BoxDecoration(
//               color: AppTheme.golden.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(4),
//               border: Border.all(
//                 color: AppTheme.golden.withOpacity(0.3),
//                 width: 0.5,
//               ),
//             )
//           : null,
//       child: Text(
//         _formatCurrency(value),
//         style: TextStyle(
//           fontSize: 11,
//           color:
//               isNonZero ? AppTheme.darkGreen : AppTheme.sage.withOpacity(0.6),
//           fontWeight: isNonZero ? FontWeight.bold : FontWeight.normal,
//         ),
//         textAlign: TextAlign.right,
//       ),
//     );
//   }

//   // Helper method to build status cells
//   Widget _buildStatusCell(String status, Color statusColor) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             statusColor.withOpacity(0.2),
//             statusColor.withOpacity(0.1),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: statusColor.withOpacity(0.3),
//         ),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             status == 'Match'
//                 ? Icons.check_circle_rounded
//                 : Icons.error_rounded,
//             color: statusColor,
//             size: 12,
//           ),
//           const SizedBox(width: 4),
//           Text(
//             status,
//             style: TextStyle(
//               color: statusColor,
//               fontWeight: FontWeight.bold,
//               fontSize: 10,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Container(
//         margin: const EdgeInsets.all(32),
//         padding: const EdgeInsets.all(32),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Colors.white,
//               AppTheme.cream.withOpacity(0.5),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: AppTheme.sage.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Icon(
//                 Icons.search_off_rounded,
//                 size: 64,
//                 color: AppTheme.sage,
//               ),
//             ),
//             const SizedBox(height: 24),
//             const Text(
//               'No data matches your criteria',
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: AppTheme.darkGreen,
//               ),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'Try adjusting your search or filter settings',
//               style: TextStyle(
//                 fontSize: 14,
//                 color: AppTheme.sage,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusBar() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             AppTheme.sage.withOpacity(0.1),
//             AppTheme.sage.withOpacity(0.05),
//           ],
//         ),
//         border: Border(
//           top: BorderSide(color: AppTheme.sage.withOpacity(0.2)),
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: AppTheme.sage.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(
//               _isLoading ? Icons.sync_rounded : Icons.info_rounded,
//               color: AppTheme.sage,
//               size: 16,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               _statusMessage,
//               style: const TextStyle(
//                 fontSize: 14,
//                 color: AppTheme.darkGreen,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//           if (_isLoading)
//             const SizedBox(
//               width: 16,
//               height: 16,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Future<void> _copyToClipboard(String text, String key) async {
//     if (text.isEmpty) return;

//     try {
//       await Clipboard.setData(ClipboardData(text: text));

//       setState(() {
//         _copiedStates[key] = true;
//       });

//       // Show success snackbar
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(Icons.check_circle_rounded,
//                   color: Colors.white, size: 16),
//               const SizedBox(width: 8),
//               Text('Copied: $text'),
//             ],
//           ),
//           backgroundColor: AppTheme.sage,
//           duration: const Duration(seconds: 1),
//           behavior: SnackBarBehavior.floating,
//           margin: const EdgeInsets.only(bottom: 60, left: 16, right: 16),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//       );

//       // Reset copied state after 2 seconds
//       _copyTimer?.cancel();
//       _copyTimer = Timer(const Duration(seconds: 2), () {
//         if (mounted) {
//           setState(() {
//             _copiedStates[key] = false;
//           });
//         }
//       });
//     } catch (e) {
//       _showSnackBar('Failed to copy: $e', isError: true);
//     }
//   }

//   Widget _buildCopyableCell(String text, String fieldType, int rowIndex) {
//     final copyKey = '${fieldType}_$rowIndex';
//     final isCopied = _copiedStates[copyKey] ?? false;

//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
//       child: InkWell(
//         onTap: text.isNotEmpty ? () => _copyToClipboard(text, copyKey) : null,
//         borderRadius: BorderRadius.circular(4),
//         child: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
//           decoration: BoxDecoration(
//             color: text.isNotEmpty
//                 ? (isCopied
//                     ? AppTheme.sage.withOpacity(0.2)
//                     : AppTheme.sage.withOpacity(0.05))
//                 : null,
//             borderRadius: BorderRadius.circular(4),
//             border: text.isNotEmpty
//                 ? Border.all(
//                     color: isCopied
//                         ? AppTheme.sage.withOpacity(0.4)
//                         : AppTheme.sage.withOpacity(0.1),
//                     width: 0.5)
//                 : null,
//           ),
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Expanded(
//                 child: Text(
//                   text,
//                   style: TextStyle(
//                     fontSize: 11,
//                     color: text.isNotEmpty
//                         ? AppTheme.darkGreen
//                         : AppTheme.sage.withOpacity(0.6),
//                     fontWeight:
//                         text.isNotEmpty ? FontWeight.w500 : FontWeight.normal,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                   maxLines: 1,
//                 ),
//               ),
//               if (text.isNotEmpty) ...[
//                 const SizedBox(width: 4),
//                 AnimatedSwitcher(
//                   duration: const Duration(milliseconds: 300),
//                   child: Icon(
//                     isCopied ? Icons.check_rounded : Icons.copy_rounded,
//                     key: ValueKey(isCopied),
//                     color: isCopied
//                         ? AppTheme.sage
//                         : AppTheme.sage.withOpacity(0.6),
//                     size: 12,
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


//7



import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'database_service.dart';
import 'filter_component.dart';
import 'filter_results_display.dart';
import 'services/export_service.dart';

// Custom Theme Data (matching reference)
class AppTheme {
  static const Color sage = Color(0xFF606C38); // Primary green
  static const Color darkGreen = Color(0xFF283618); // Dark accent
  static const Color cream = Color(0xFFFEFAE0); // Light background
  static const Color golden = Color(0xFFDDA15E); // Secondary accent
  static const Color bronze = Color(0xFFBC6C25); // Primary action
  static const Color accent = Color(0xFFDDA15E); // Accent color

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: sage,
          brightness: Brightness.light,
          background: cream,
          surface: Colors.white,
          primary: sage,
          secondary: golden,
        ),
        scaffoldBackgroundColor: cream,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: darkGreen,
          titleTextStyle: TextStyle(
            color: darkGreen,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
          shadowColor: darkGreen.withOpacity(0.1),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: bronze,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: sage,
            side: const BorderSide(color: golden),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: sage,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      );
}

class DataScreen extends StatefulWidget {
  const DataScreen({super.key});

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> with TickerProviderStateMixin {
  bool _isLoading = false;
  List<dynamic> _reconData = [];
  List<dynamic> _filteredData = [];
  String _statusMessage = '';
  String _searchQuery = '';
  String _selectedFilter = 'All';
  int _currentPage = 0;
  final int _rowsPerPage = 100;

  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  FilterResults? _currentFilterResults;
  bool _isFilterInitialized = false;

  FilterResultsSummary? _currentFilterSummary;
  bool _isResultsExpanded = false;

  // Filter options
  final List<String> _filterOptions = [
    'All',
    'Payment Only',
    'Refund Only',
    'Mismatched',
    'Perfect Match'
  ];

  // Statistics
  Map<String, dynamic> _statistics = {};

  Map<String, bool> _copiedStates = {}; // Track copied states for animations
  Timer? _copyTimer;



ScrollController _headerScrollController = ScrollController();
ScrollController _dataScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadReconData();

    // Initialize animations
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    // Start animations
    _fadeController.forward();
    _slideController.forward();
     _setupScrollSynchronization();
  }

  void _setupScrollSynchronization() {
  _headerScrollController.addListener(() {
    if (_dataScrollController.hasClients && _headerScrollController.hasClients) {
      _dataScrollController.jumpTo(_headerScrollController.offset);
    }
  });
  
  _dataScrollController.addListener(() {
    if (_headerScrollController.hasClients && _dataScrollController.hasClients) {
      _headerScrollController.jumpTo(_dataScrollController.offset);
    }
  });
}


  @override
  void dispose() {
    _copyTimer?.cancel();
    _fadeController.dispose();
    _slideController.dispose();
    _headerScrollController.dispose();
  _dataScrollController.dispose();
    super.dispose();
  }

  void _handleFilterChanged(FilterResults results) {
    if (mounted) {
      setState(() {
        _filteredData = results.filteredData;
        _currentFilterResults = results;
        _currentPage = 0; // Reset pagination
        _isFilterInitialized = true;

        _currentFilterSummary =
            FilterResultsSummary.fromData(results.filteredData);
      });
    }
  }

  // Helper method to create multi-line column headers
  // Widget _buildColumnHeader(String text) {
  //   // Split by spaces and underscores, then join with newlines
  //   List<String> words = text
  //       .replaceAll('_', ' ')
  //       .split(' ')
  //       .where((word) => word.isNotEmpty)
  //       .map((word) => word.toLowerCase())
  //       .toList();

  //   return Container(
  //     padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
  //     child: Text(
  //       words.join('\n'),
  //       style: const TextStyle(
  //         fontWeight: FontWeight.bold,
  //         color: AppTheme.darkGreen,
  //         fontSize: 11,
  //         height: 1.1,
  //       ),
  //       textAlign: TextAlign.center,
  //       maxLines: words.length,
  //       overflow: TextOverflow.visible,
  //     ),
  //   );
  // }

//2

  Widget _buildColumnHeader(String text) {
    // Handle specific cases for VMS Money fields
    String displayText;
    if (text.toLowerCase().contains('vmsmoney payment')) {
      displayText = 'VMS\nMoney\nPayment';
    } else if (text.toLowerCase().contains('vmsmoney refund')) {
      displayText = 'VMS\nMoney\nRefund';
    } else {
      // Split by spaces and underscores, then join with newlines for other fields
      List<String> words = text
          .replaceAll('_', ' ')
          .split(' ')
          .where((word) => word.isNotEmpty)
          .map((word) => word.toLowerCase())
          .toList();
      displayText = words.join('\n');
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      constraints: const BoxConstraints(maxWidth: 80),
      child: Text(
        displayText,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppTheme.darkGreen,
          fontSize: 11,
          height: 1.1,
        ),
        textAlign: TextAlign.center,
        maxLines: 3, // Allow up to 3 lines
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Future<void> _loadReconData() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Loading reconciliation data...';
    });

    try {
      final response = await DatabaseService.getReconSummary();
      if (response['status'] == 'success') {
        setState(() {
          _reconData = response['data'] ?? [];
          _filteredData = List.from(_reconData);
          _statusMessage =
              'Data loaded successfully (${_reconData.length} records)';
          _currentFilterSummary = FilterResultsSummary.fromData(_reconData);
        });

        _calculateStatistics();
        _applyFilters();
      } else {
        setState(() {
          _statusMessage = 'Failed to load data: ${response['error']}';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error loading data: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // MISSING METHOD: _performVerificationExport
  Future<void> _performVerificationExport({bool clearFilters = false}) async {
    try {
      List<dynamic> dataToExport;

      if (clearFilters) {
        // Export ALL data (unfiltered)
        dataToExport = _reconData;
        _showSnackBar('Exporting ALL ${_reconData.length} records...',
            isError: false);
      } else {
        // Export filtered data
        dataToExport = _filteredData;
        _showSnackBar('Exporting ${_filteredData.length} filtered records...',
            isError: false);
      }

      // Prepare data for export with exact database structure
      List<dynamic> exportData =
          ExportService.prepareDataForExport(dataToExport);

      // Export for verification
      String? filePath = await ExportService.exportForVerification(
          exportData, 'reconciliation_data');

      if (filePath != null) {
        _showSnackBar('✅ Verification export successful!', isError: false);
        _showVerificationSuccessDialog(filePath, dataToExport.length);
      } else {
        _showSnackBar('❌ Verification export failed', isError: true);
      }
    } catch (e) {
      _showSnackBar('❌ Export error: $e', isError: true);
    }
  }

  Future<void> _exportForVerification() async {
    try {
      // Check if we have data
      if (_reconData.isEmpty) {
        _showSnackBar('No data loaded from database', isError: true);
        return;
      }

      // Show filter status first
      // _showFilterStatusDialog();
    } catch (e) {
      _showSnackBar('❌ Export preparation error: $e', isError: true);
    }
  }

  // void _showFilterStatusDialog() {
  //   int totalRows = _reconData.length;
  //   int filteredRows = _filteredData.length;
  //   int hiddenRows = totalRows - filteredRows;

  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Row(
  //         children: [
  //           Icon(Icons.filter_list_rounded, color: AppTheme.sage),
  //           SizedBox(width: 8),
  //           Text('Export Options'),
  //         ],
  //       ),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Container(
  //             padding: const EdgeInsets.all(12),
  //             decoration: BoxDecoration(
  //               color: AppTheme.cream.withOpacity(0.5),
  //               borderRadius: BorderRadius.circular(8),
  //               border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
  //             ),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text('📊 Data Status:',
  //                     style: const TextStyle(fontWeight: FontWeight.bold)),
  //                 const SizedBox(height: 8),
  //                 Text('• Total Database Rows: $totalRows'),
  //                 Text('• Currently Filtered: $filteredRows'),
  //                 Text('• Hidden by Filters: $hiddenRows'),
  //               ],
  //             ),
  //           ),
  //           const SizedBox(height: 16),
  //           if (hiddenRows > 0) ...[
  //             Container(
  //               padding: const EdgeInsets.all(12),
  //               decoration: BoxDecoration(
  //                 color: Colors.orange.withOpacity(0.1),
  //                 borderRadius: BorderRadius.circular(8),
  //                 border: Border.all(color: Colors.orange.withOpacity(0.3)),
  //               ),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   const Row(
  //                     children: [
  //                       Icon(Icons.warning_rounded,
  //                           color: Colors.orange, size: 16),
  //                       SizedBox(width: 4),
  //                       Text('Active Filters Detected',
  //                           style: TextStyle(
  //                               fontWeight: FontWeight.bold,
  //                               color: Colors.orange)),
  //                     ],
  //                   ),
  //                   const SizedBox(height: 8),
  //                   Text('$hiddenRows rows are hidden by current filters.'),
  //                   const SizedBox(height: 8),
  //                   const Text(
  //                       'For accurate verification, consider exporting all data.'),
  //                 ],
  //               ),
  //             ),
  //           ] else ...[
  //             Container(
  //               padding: const EdgeInsets.all(12),
  //               decoration: BoxDecoration(
  //                 color: Colors.green.withOpacity(0.1),
  //                 borderRadius: BorderRadius.circular(8),
  //                 border: Border.all(color: Colors.green.withOpacity(0.3)),
  //               ),
  //               child: const Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Row(
  //                     children: [
  //                       Icon(Icons.check_circle_rounded,
  //                           color: Colors.green, size: 16),
  //                       SizedBox(width: 4),
  //                       Text('No Active Filters',
  //                           style: TextStyle(
  //                               fontWeight: FontWeight.bold,
  //                               color: Colors.green)),
  //                     ],
  //                   ),
  //                   SizedBox(height: 8),
  //                   Text('All data is visible and ready for export.'),
  //                 ],
  //               ),
  //             ),
  //           ],
  //           const SizedBox(height: 16),
  //           const Text('Choose export option:',
  //               style: TextStyle(fontWeight: FontWeight.w600)),
  //         ],
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text('Cancel'),
  //         ),
  //         if (hiddenRows > 0) ...[
  //           OutlinedButton(
  //             onPressed: () {
  //               Navigator.pop(context);
  //               _performVerificationExport(clearFilters: false);
  //             },
  //             child: Text('Export Filtered ($filteredRows rows)'),
  //           ),
  //           const SizedBox(width: 8),
  //           ElevatedButton(
  //             onPressed: () {
  //               Navigator.pop(context);
  //               _performVerificationExport(clearFilters: true);
  //             },
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: AppTheme.sage,
  //               foregroundColor: Colors.white,
  //             ),
  //             child: Text('Export All ($totalRows rows)'),
  //           ),
  //         ] else ...[
  //           ElevatedButton(
  //             onPressed: () {
  //               Navigator.pop(context);
  //               _performVerificationExport(clearFilters: false);
  //             },
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: AppTheme.sage,
  //               foregroundColor: Colors.white,
  //             ),
  //             child: Text('Export All ($totalRows rows)'),
  //           ),
  //         ],
  //       ],
  //     ),
  //   );
  // }

  // NEW: Show verification success dialog
  void _showVerificationSuccessDialog(String filePath, int exportedRows) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.verified_rounded, color: Colors.green),
              SizedBox(width: 8),
              Text('Verification Export Complete'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('✅ Export Successful',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.green)),
                    const SizedBox(height: 8),
                    Text('• File: ${filePath.split('/').last}'),
                    Text('• Rows Exported: $exportedRows'),
                    Text('• Columns: 22 (matching database)'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('📋 Next Steps:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                  '1. Copy this file to your verification script folder'),
              const Text('2. Run: python data_verification.py'),
              const Text('3. Select this exported file for comparison'),
              const Text('4. Check the verification results'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.golden.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                    '💡 Tip: Use "Share File" to transfer via WhatsApp/Email',
                    style:
                        TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showFileLocation(filePath);
              },
              child: const Text('Show Location'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ExportService.shareFile(filePath, 'verification_export');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.sage,
                foregroundColor: Colors.white,
              ),
              child: const Text('Share File'),
            ),
          ],
        );
      },
    );
  }

  void _showFileLocation(String filePath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('File Location'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('File saved to:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.cream.withOpacity(0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: SelectableText(filePath,
                  style:
                      const TextStyle(fontSize: 12, fontFamily: 'monospace')),
            ),
            const SizedBox(height: 16),
            const Text('To access this file:'),
            const Text('• Open File Manager'),
            const Text('• Navigate to Android/data/[your_app]/files/'),
            const Text('• Look for verification_reconciliation_data_*.csv'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportCurrentData(String format) async {
    try {
      if (_filteredData.isEmpty) {
        _showSnackBar('No data to export', isError: true);
        return;
      }

      _showSnackBar('Preparing export...', isError: false);

      List<dynamic> exportData =
          ExportService.prepareDataForExport(_filteredData);

      String? filePath;
      String fileName = 'reconciliation_data';

      if (format.toLowerCase() == 'csv') {
        filePath = await ExportService.exportToCSV(exportData, fileName);
      } else if (format.toLowerCase() == 'json') {
        filePath = await ExportService.exportToJSON(exportData, fileName);
      }

      if (filePath != null) {
        _showSnackBar('✅ Export successful!', isError: false);
        _showExportDialog(filePath, fileName);
      } else {
        _showSnackBar('❌ Export failed', isError: true);
      }
    } catch (e) {
      _showSnackBar('❌ Export error: $e', isError: true);
    }
  }

  // EXISTING: Regular export dialog
  void _showExportDialog(String filePath, String fileName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Export Successful'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('File saved: ${filePath.split('/').last}'),
              Text('Records: ${_filteredData.length}'),
              const SizedBox(height: 16),
              const Text('What would you like to do?'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                ExportService.shareFile(filePath, fileName);
              },
              child: const Text('Share File'),
            ),
          ],
        );
      },
    );
  }

  // UPDATED: SnackBar helper
  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : AppTheme.sage,
        duration: Duration(seconds: isError ? 4 : 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Calculate statistics from the data
  void _calculateStatistics() {
    if (_reconData.isEmpty) return;

    int totalTransactions = _reconData.length;
    double totalCloudAmount = 0;
    double totalGatewayAmount = 0;
    int perfectMatches = 0;
    int mismatches = 0;

    for (var record in _reconData) {
      // Calculate cloud total (including MRefund)
      double cloudPayment = _parseDouble(record['Cloud_Payment']);
      double cloudRefund = _parseDouble(record['Cloud_Refund']);
      double cloudMRefund = _parseDouble(record['Cloud_MRefund']);
      double cloudTotal = cloudPayment + cloudRefund + cloudMRefund;
      totalCloudAmount += cloudTotal;

      // Calculate gateway total
      double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
          _parseDouble(record['Phonepe_Payment']) +
          _parseDouble(record['VMSMoney_Payment']) +
          _parseDouble(record['Card_Payment']) +
          _parseDouble(record['Sodexo_Payment']) +
          _parseDouble(record['HDFC_Payment']) +
          _parseDouble(record['CASH_Payment']) -
          _parseDouble(record['Paytm_Refund']) -
          _parseDouble(record['Phonepe_Refund']) -
          _parseDouble(record['VMSMoney_Refund']) -
          _parseDouble(record['Card_Refund']) -
          _parseDouble(record['Sodexo_Refund']) -
          _parseDouble(record['HDFC_Refund']);

      totalGatewayAmount += gatewayTotal;

      // Check for perfect match
      if ((cloudTotal - gatewayTotal).abs() < 0.01) {
        perfectMatches++;
      } else {
        mismatches++;
      }
    }

    setState(() {
      _statistics = {
        'totalTransactions': totalTransactions,
        'totalCloudAmount': totalCloudAmount,
        'totalGatewayAmount': totalGatewayAmount,
        'perfectMatches': perfectMatches,
        'mismatches': mismatches,
        'matchPercentage': totalTransactions > 0
            ? (perfectMatches / totalTransactions * 100)
            : 0,
        'amountDifference': totalCloudAmount - totalGatewayAmount,
      };
    });
  }

  // Parse double values safely - returns "-" for zero values
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  // Format currency - returns "-" for zero values
  // String _formatCurrency(dynamic value) {
  //   double amount = _parseDouble(value);
  //   if (amount == 0.0) return '-';
  //   return '₹${amount.toStringAsFixed(2)}';
  // }

  // Apply search and filter
  void _applyFilters() {
    List<dynamic> filtered = List.from(_reconData);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((record) {
        return record['Txn_RefNo']
                    ?.toString()
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase()) ==
                true ||
            record['Txn_Machine']
                    ?.toString()
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase()) ==
                true ||
            record['Txn_MID']
                    ?.toString()
                    .toLowerCase()
                    .contains(_searchQuery.toLowerCase()) ==
                true;
      }).toList();
    }

    // Apply category filter
    switch (_selectedFilter) {
      case 'Payment Only':
        filtered = filtered.where((record) {
          double totalPayments = _parseDouble(record['Cloud_Payment']) +
              _parseDouble(record['Paytm_Payment']) +
              _parseDouble(record['Phonepe_Payment']) +
              _parseDouble(record['VMSMoney_Payment']) +
              _parseDouble(record['Card_Payment']) +
              _parseDouble(record['Sodexo_Payment']) +
              _parseDouble(record['HDFC_Payment']) +
              _parseDouble(record['CASH_Payment']);
          return totalPayments > 0;
        }).toList();
        break;
      case 'Refund Only':
        filtered = filtered.where((record) {
          double totalRefunds = _parseDouble(record['Cloud_Refund']) +
              _parseDouble(record['Cloud_MRefund']) +
              _parseDouble(record['Paytm_Refund']) +
              _parseDouble(record['Phonepe_Refund']) +
              _parseDouble(record['VMSMoney_Refund']) +
              _parseDouble(record['Card_Refund']) +
              _parseDouble(record['Sodexo_Refund']) +
              _parseDouble(record['HDFC_Refund']);
          return totalRefunds > 0;
        }).toList();
        break;
      case 'Mismatched':
        filtered = filtered.where((record) {
          double cloudTotal = _parseDouble(record['Cloud_Payment']) +
              _parseDouble(record['Cloud_Refund']) +
              _parseDouble(record['Cloud_MRefund']);
          double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
              _parseDouble(record['Phonepe_Payment']) +
              _parseDouble(record['VMSMoney_Payment']) +
              _parseDouble(record['Card_Payment']) +
              _parseDouble(record['Sodexo_Payment']) +
              _parseDouble(record['HDFC_Payment']) +
              _parseDouble(record['CASH_Payment']) -
              _parseDouble(record['Paytm_Refund']) -
              _parseDouble(record['Phonepe_Refund']) -
              _parseDouble(record['VMSMoney_Refund']) -
              _parseDouble(record['Card_Refund']) -
              _parseDouble(record['Sodexo_Refund']) -
              _parseDouble(record['HDFC_Refund']);
          return (cloudTotal - gatewayTotal).abs() >= 0.01;
        }).toList();
        break;
      case 'Perfect Match':
        filtered = filtered.where((record) {
          double cloudTotal = _parseDouble(record['Cloud_Payment']) +
              _parseDouble(record['Cloud_Refund']) +
              _parseDouble(record['Cloud_MRefund']);
          double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
              _parseDouble(record['Phonepe_Payment']) +
              _parseDouble(record['VMSMoney_Payment']) +
              _parseDouble(record['Card_Payment']) +
              _parseDouble(record['Sodexo_Payment']) +
              _parseDouble(record['HDFC_Payment']) +
              _parseDouble(record['CASH_Payment']) -
              _parseDouble(record['Paytm_Refund']) -
              _parseDouble(record['Phonepe_Refund']) -
              _parseDouble(record['VMSMoney_Refund']) -
              _parseDouble(record['Card_Refund']) -
              _parseDouble(record['Sodexo_Refund']) -
              _parseDouble(record['HDFC_Refund']);
          return (cloudTotal - gatewayTotal).abs() < 0.01;
        }).toList();
        break;
    }

    setState(() {
      _filteredData = filtered;
      _currentPage = 0; // Reset to first page when filtering
    });
  }

  // Get current page data
  List<dynamic> _getCurrentPageData() {
    int startIndex = _currentPage * _rowsPerPage;
    int endIndex = (startIndex + _rowsPerPage).clamp(0, _filteredData.length);
    return _filteredData.sublist(startIndex, endIndex);
  }

  // Get total pages
  int _getTotalPages() {
    return (_filteredData.length / _rowsPerPage).ceil();
  }

  // Get row color based on match status
  Color? _getRowColor(Map<String, dynamic> record) {
    double cloudTotal = _parseDouble(record['Cloud_Payment']) +
        _parseDouble(record['Cloud_Refund']) +
        _parseDouble(record['Cloud_MRefund']);
    double gatewayTotal = _parseDouble(record['Paytm_Payment']) +
        _parseDouble(record['Phonepe_Payment']) +
        _parseDouble(record['VMSMoney_Payment']) +
        _parseDouble(record['Card_Payment']) +
        _parseDouble(record['Sodexo_Payment']) +
        _parseDouble(record['HDFC_Payment']) +
        _parseDouble(record['CASH_Payment']) -
        _parseDouble(record['Paytm_Refund']) -
        _parseDouble(record['Phonepe_Refund']) -
        _parseDouble(record['VMSMoney_Refund']) -
        _parseDouble(record['Card_Refund']) -
        _parseDouble(record['Sodexo_Refund']) -
        _parseDouble(record['HDFC_Refund']);

    if ((cloudTotal - gatewayTotal).abs() < 0.01) {
      return AppTheme.sage.withOpacity(0.08); // Perfect match
    } else if ((cloudTotal - gatewayTotal).abs() > 10) {
      return Colors.red.withOpacity(0.08); // Major mismatch
    } else {
      return AppTheme.golden.withOpacity(0.08); // Minor mismatch
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.theme,
      child: Scaffold(
        backgroundColor: AppTheme.cream,
        appBar: AppBar(
          title: const Text('Reconciliation Data'),
          actions: [
            // NEW: Verification Export Button
            // IconButton(
            //   icon: const Icon(Icons.verified_rounded),
            //   onPressed: _exportForVerification,
            //   tooltip: 'Export for Verification',
            // ),

            // Regular Export Menu
            // PopupMenuButton<String>(
            //   icon: const Icon(Icons.download_rounded),
            //   tooltip: 'Export Data',
            //   onSelected: (String format) {
            //     _exportCurrentData(format);
            //   },
            //   itemBuilder: (BuildContext context) => [
            //     const PopupMenuItem<String>(
            //       value: 'csv',
            //       child: Row(
            //         children: [
            //           Icon(Icons.table_chart_rounded, size: 18),
            //           SizedBox(width: 8),
            //           Text('Export as CSV'),
            //         ],
            //       ),
            //     ),
            //     const PopupMenuItem<String>(
            //       value: 'json',
            //       child: Row(
            //         children: [
            //           Icon(Icons.code_rounded, size: 18),
            //           SizedBox(width: 8),
            //           Text('Export as JSON'),
            //         ],
            //       ),
            //     ),
            //   ],
            // ),

            // Refresh Button
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _isLoading ? null : _loadReconData,
              tooltip: 'Refresh Data',
            ),
          ],
        ),
        body: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Advanced Filter Component
                  if (_reconData.isNotEmpty)
                    FilterComponent(
                      originalData: _reconData,
                      onFilterChanged: _handleFilterChanged,
                    ),

                  // Filter Results Display
                  if (_currentFilterSummary != null && _isFilterInitialized)
                    CompactFilterResultsDisplay(
                      results: _currentFilterSummary!,
                      isExpanded: _isResultsExpanded,
                      onToggle: () {
                        setState(() {
                          _isResultsExpanded = !_isResultsExpanded;
                        });
                      },
                    ),

                  // Data Table Section
                  _isLoading
                      ? _buildLoadingState()
                      : (_filteredData.isEmpty && _isFilterInitialized)
                          ? _buildEmptyState()
                          : _reconData.isNotEmpty && !_isFilterInitialized
                              ? _buildInitializingState()
                              : _buildDataTableSection(),

                  // Status bar
                  // _buildStatusBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      height: 300,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.sage.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Loading reconciliation data...',
              style: TextStyle(
                color: AppTheme.sage,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitializingState() {
    return Container(
      height: 200,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          child: const Text(
            'Initializing filters...',
            style: TextStyle(
              color: AppTheme.sage,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }


Widget _buildDataTableSection() {
  return Container(
    margin: const EdgeInsets.all(16),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.8,
      minHeight: 400,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: AppTheme.darkGreen.withOpacity(0.1),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      children: [
        // Table header with record count and pagination
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.sage.withOpacity(0.1),
                AppTheme.sage.withOpacity(0.05),
              ],
            ),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Showing ${_getCurrentPageData().length} of ${_filteredData.length} records',
                style: const TextStyle(
                  fontWeight: FontWeight.w300,
                  color: AppTheme.darkGreen,
                  fontSize: 12,
                ),
              ),
              if (_getTotalPages() > 1)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: _currentPage > 0
                            ? () => setState(() => _currentPage--)
                            : null,
                        icon: const Icon(Icons.chevron_left_rounded),
                        color: AppTheme.sage,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          '${_currentPage + 1} / ${_getTotalPages()}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            color: AppTheme.darkGreen,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _currentPage < _getTotalPages() - 1
                            ? () => setState(() => _currentPage++)
                            : null,
                        icon: const Icon(Icons.chevron_right_rounded),
                        color: AppTheme.sage,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // STICKY HEADER WITH ALL PAYMENT FIELDS
        Expanded(
          child: Column(
            children: [
              // Fixed Header Row - All Fields
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.sage.withOpacity(0.1),
                  border: Border(
                    bottom: BorderSide(
                      color: AppTheme.sage.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.darkGreen.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: _buildCompactHeaderRow(),
              ),
              
              // Scrollable Data Rows - Only Vertical Scrolling
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: _buildCompactDataRows(),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}


//2

// Widget _buildDataTableSection() {
//   return Container(
//     margin: const EdgeInsets.all(16),
//     constraints: BoxConstraints(
//       maxHeight: MediaQuery.of(context).size.height * 0.8,
//       minHeight: 400,
//     ),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(20),
//       boxShadow: [
//         BoxShadow(
//           color: AppTheme.darkGreen.withOpacity(0.1),
//           blurRadius: 20,
//           offset: const Offset(0, 6),
//         ),
//       ],
//     ),
//     child: Column(
//       children: [
//         // Table header with record count and pagination
//         Container(
//           padding: const EdgeInsets.all(5),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 AppTheme.sage.withOpacity(0.1),
//                 AppTheme.sage.withOpacity(0.05),
//               ],
//             ),
//             borderRadius: const BorderRadius.only(
//               topLeft: Radius.circular(20),
//               topRight: Radius.circular(20),
//             ),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               // ENHANCED: Show summary statistics from server data
//               Row(
//                 children: [
//                   Text(
//                     'Showing ${_getCurrentPageData().length} of ${_filteredData.length} records',
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w300,
//                       color: AppTheme.darkGreen,
//                       fontSize: 12,
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   // NEW: Quick status summary using server-calculated status
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: Colors.green.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Text(
//                       'Perfect: ${_getStatusCount('PERFECT_MATCH')}',
//                       style: const TextStyle(
//                         fontSize: 10,
//                         color: Colors.green,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: Colors.orange.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: Text(
//                       'Investigate: ${_getStatusCount('INVESTIGATE')}',
//                       style: const TextStyle(
//                         fontSize: 10,
//                         color: Colors.orange,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               if (_getTotalPages() > 1)
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       IconButton(
//                         onPressed: _currentPage > 0
//                             ? () => setState(() => _currentPage--)
//                             : null,
//                         icon: const Icon(Icons.chevron_left_rounded),
//                         color: AppTheme.sage,
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 12),
//                         child: Text(
//                           '${_currentPage + 1} / ${_getTotalPages()}',
//                           style: const TextStyle(
//                             fontWeight: FontWeight.w500,
//                             color: AppTheme.darkGreen,
//                           ),
//                         ),
//                       ),
//                       IconButton(
//                         onPressed: _currentPage < _getTotalPages() - 1
//                             ? () => setState(() => _currentPage++)
//                             : null,
//                         icon: const Icon(Icons.chevron_right_rounded),
//                         color: AppTheme.sage,
//                       ),
//                     ],
//                   ),
//                 ),
//             ],
//           ),
//         ),

//         // ENHANCED STICKY HEADER WITH NEW CALCULATED FIELDS
//         Expanded(
//           child: Column(
//             children: [
//               // Fixed Header Row - Including New Server Fields
//               Container(
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: AppTheme.sage.withOpacity(0.1),
//                   border: Border(
//                     bottom: BorderSide(
//                       color: AppTheme.sage.withOpacity(0.3),
//                       width: 2,
//                     ),
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppTheme.darkGreen.withOpacity(0.1),
//                       blurRadius: 4,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: _buildEnhancedHeaderRow(), // UPDATED: New header with calculated fields
//               ),
              
//               // Scrollable Data Rows - Only Vertical Scrolling
//               Expanded(
//                 child: SingleChildScrollView(
//                   physics: const ClampingScrollPhysics(),
//                   child: _buildEnhancedDataRows(), // UPDATED: New data rows with calculated fields
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }

// NEW HELPER METHOD: Count records by server-provided status
int _getStatusCount(String status) {
  return _filteredData.where((record) {
    return record['Reconciliation_Status']?.toString() == status;
  }).length;
}

// UPDATED HEADER METHOD: Include new calculated fields
Widget _buildEnhancedHeaderRow() {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        // Basic Info Columns
        _buildHeaderCell('Ref No', 120),
        _buildHeaderCell('Date', 100),
        _buildHeaderCell('Machine', 80),
        _buildHeaderCell('MID', 100),
        
        // Cloud Columns
        _buildHeaderCell('Cloud Pay', 90),
        _buildHeaderCell('Cloud Ref', 90),
        _buildHeaderCell('Cloud Total', 100, color: Colors.blue), // NEW
        
        // Gateway Columns (condensed)
        _buildHeaderCell('PayTM', 80),
        _buildHeaderCell('PhonePe', 80),
        _buildHeaderCell('Card', 70),
        _buildHeaderCell('HDFC', 70),
        _buildHeaderCell('Cash', 70),
        _buildHeaderCell('Gateway Total', 100, color: Colors.green), // NEW
        
        // Status & Analysis Columns
        _buildHeaderCell('Status', 120, color: Colors.orange), // NEW
        _buildHeaderCell('Difference', 90, color: Colors.red), // NEW
      ],
    ),
  );
}

// UPDATED DATA ROWS METHOD: Include new calculated fields
Widget _buildEnhancedDataRows() {
  final currentPageData = _getCurrentPageData();
  
  return Column(
    children: currentPageData.asMap().entries.map((entry) {
      final index = entry.key;
      final record = entry.value;
      final isEven = index % 2 == 0;
      
      // Use server-provided status for styling
      final status = record['Reconciliation_Status']?.toString() ?? '';
      final isPerfectMatch = status == 'PERFECT_MATCH';
      final needsInvestigation = status == 'INVESTIGATE';
      
      return Container(
        decoration: BoxDecoration(
          color: isPerfectMatch 
              ? Colors.green.withOpacity(0.05)
              : needsInvestigation 
                  ? Colors.orange.withOpacity(0.05)
                  : (isEven ? Colors.grey.withOpacity(0.02) : Colors.white),
          border: Border(
            bottom: BorderSide(
              color: AppTheme.sage.withOpacity(0.1),
              width: 1,
            ),
          ),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // Basic Info
              _buildDataCell(record['Txn_RefNo']?.toString() ?? '', 120),
              _buildDataCell(_formatDate(record['Txn_Date']), 100),
              _buildDataCell(record['Txn_Machine']?.toString() ?? '', 80),
              _buildDataCell(record['Txn_MID']?.toString() ?? '', 100),
              
              // Cloud amounts
              _buildDataCell(_formatCurrency(record['Cloud_Payment']), 90),
              _buildDataCell(_formatCurrency(record['Cloud_Refund']), 90),
              _buildDataCell(_formatCurrency(record['Cloud_Total']), 100, // NEW: Server-calculated
                color: Colors.blue, isBold: true),
              
              // Gateway amounts (condensed)
              _buildDataCell(_formatCurrency(record['Paytm_Payment']), 80),
              _buildDataCell(_formatCurrency(record['Phonepe_Payment']), 80),
              _buildDataCell(_formatCurrency(record['Card_Payment']), 70),
              _buildDataCell(_formatCurrency(record['HDFC_Payment']), 70),
              _buildDataCell(_formatCurrency(record['CASH_Payment']), 70), // FIXED: CASH_Payment
              _buildDataCell(_formatCurrency(record['Gateway_Total']), 100, // NEW: Server-calculated
                color: Colors.green, isBold: true),
              
              // Status & Analysis
              _buildDataCell(
                _formatStatus(status), 120, // NEW: Server-provided status
                color: isPerfectMatch ? Colors.green : Colors.orange,
                isBold: true,
              ),
              _buildDataCell(_formatCurrency(record['Difference_Amount']), 90, // NEW: Server-calculated
                color: Colors.red, isBold: true),
            ],
          ),
        ),
      );
    }).toList(),
  );
}
  
// NEW HELPER METHOD: Format status for display
String _formatStatus(String status) {
  switch (status) {
    case 'PERFECT_MATCH':
      return '✅ Perfect';
    case 'INVESTIGATE':
      return '🔍 Investigate';
    default:
      return '❓ Unknown';
  }
}

// HELPER METHODS (add these if not already present)
Widget _buildHeaderCell(String text, double width, {Color? color}) {
  return Container(
    width: width,
    padding: const EdgeInsets.all(8),
    child: Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12,
        color: color ?? AppTheme.darkGreen,
      ),
      textAlign: TextAlign.center,
    ),
  );
}

Widget _buildDataCell(String text, double width, {Color? color, bool isBold = false}) {
  return Container(
    width: width,
    padding: const EdgeInsets.all(8),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 11,
        color: color ?? AppTheme.darkGreen,
        fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
      ),
      textAlign: TextAlign.center,
    ),
  );
}

String _formatCurrency(dynamic value) {
  if (value == null) return '₹0.00';
  final amount = double.tryParse(value.toString()) ?? 0.0;
  return '₹${amount.toStringAsFixed(2)}';
}

String _formatDate(dynamic date) {
  if (date == null) return '';
  // Add your date formatting logic here
  return date.toString().split(' ')[0]; // Simple date format
}

// Build compact header row with all payment fields
Widget _buildCompactHeaderRow() {
  const double headerHeight = 75.0;
  
  // All headers with abbreviated names to fit
  final headers = [
    'Source', 'Type', 'RefNo', 'Machine', 'MID', 'Date',
    'Cloud\nPay', 'Cloud\nRef', 'Cloud\nMRef', 
    'Paytm\nPay', 'Paytm\nRef', 'PhonePe\nPay', 'PhonePe\nRef',
    'VMS\nPay', 'VMS\nRef', 'Card\nPay', 'Card\nRef',
    'Sodexo\nPay', 'Sodexo\nRef', 'HDFC\nPay', 'HDFC\nRef',
    'Cash\nPay', 'Status'
  ];

  return Container(
    height: headerHeight,
    padding: const EdgeInsets.symmetric(horizontal: 1),
    child: Row(
      children: headers.asMap().entries.map((entry) {
        final index = entry.key;
        final header = entry.value;
        
        return Expanded(
          flex: _getCompactColumnFlex(header, index),
          child: Container(
            height: headerHeight,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: AppTheme.sage.withOpacity(0.2),
                  width: 0.5,
                ),
              ),
            ),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 1),
                child: Text(
                  header,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGreen,
                    fontSize: 9,
                    height: 1.0,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    ),
  );
}

// Helper method for compact column flex values
int _getCompactColumnFlex(String header, int index) {
  // Basic info columns - slightly larger
  if (index <= 5) {
    if (header.contains('RefNo') || header.contains('Machine')) return 2;
    if (header.contains('Date')) return 2;
    return 2; // Source, Type, MID
  }
  
  // Payment columns - smaller but equal
  if (index >= 6 && index <= 21) {
    return 2; // All payment fields same size
  }
  
  // Status column
  if (header.contains('Status')) return 2;
  
  return 2; // Default
}

// Build compact data rows with all payment fields
Widget _buildCompactDataRows() {
  const double rowHeight = 48.0;

  return Column(
    children: _getCurrentPageData().asMap().entries.map<Widget>((entry) {
      final index = entry.key;
      final item = entry.value;

      // Calculate match status
      double cloudTotal = _parseDouble(item['Cloud_Payment']) +
          _parseDouble(item['Cloud_Refund']) +
          _parseDouble(item['Cloud_MRefund']);
      double gatewayTotal = _parseDouble(item['Paytm_Payment']) +
          _parseDouble(item['Phonepe_Payment']) +
          _parseDouble(item['VMSMoney_Payment']) +
          _parseDouble(item['Card_Payment']) +
          _parseDouble(item['Sodexo_Payment']) +
          _parseDouble(item['HDFC_Payment']) +
          _parseDouble(item['CASH_Payment']) -
          _parseDouble(item['Paytm_Refund']) -
          _parseDouble(item['Phonepe_Refund']) -
          _parseDouble(item['VMSMoney_Refund']) -
          _parseDouble(item['Card_Refund']) -
          _parseDouble(item['Sodexo_Refund']) -
          _parseDouble(item['HDFC_Refund']);

      String status;
      Color statusColor;
      if ((cloudTotal - gatewayTotal).abs() < 0.01) {
        status = 'Match';
        statusColor = AppTheme.sage;
      } else {
        status = 'Mismatch';
        statusColor = Colors.red;
      }

      // ALL payment fields as requested
      final cells = [
        _buildCompactTextCell(item['Txn_Source']?.toString() ?? ''),
        _buildCompactTextCell(item['Txn_Type']?.toString() ?? ''),
        _buildCompactCopyableCell(item['Txn_RefNo']?.toString() ?? '', 'txn_ref', index),
        _buildCompactCopyableCell(item['Txn_Machine']?.toString() ?? '', 'machine', index),
        _buildCompactCopyableCell(item['Txn_MID']?.toString() ?? '', 'mid', index),
        _buildCompactTextCell(item['Txn_Date']?.toString().split('T')[0] ?? ''),
        _buildCompactCurrencyCell(item['Cloud_Payment']),
        _buildCompactCurrencyCell(item['Cloud_Refund']),
        _buildCompactCurrencyCell(item['Cloud_MRefund']),
        _buildCompactCurrencyCell(item['Paytm_Payment']),
        _buildCompactCurrencyCell(item['Paytm_Refund']),
        _buildCompactCurrencyCell(item['Phonepe_Payment']),
        _buildCompactCurrencyCell(item['Phonepe_Refund']),
        _buildCompactCurrencyCell(item['VMSMoney_Payment']),
        _buildCompactCurrencyCell(item['VMSMoney_Refund']),
        _buildCompactCurrencyCell(item['Card_Payment']),
        _buildCompactCurrencyCell(item['Card_Refund']),
        _buildCompactCurrencyCell(item['Sodexo_Payment']),
        _buildCompactCurrencyCell(item['Sodexo_Refund']),
        _buildCompactCurrencyCell(item['HDFC_Payment']),
        _buildCompactCurrencyCell(item['HDFC_Refund']),
        _buildCompactCurrencyCell(item['CASH_Payment']),
        _buildCompactStatusCell(status, statusColor),
      ];

      return Container(
        height: rowHeight,
        decoration: BoxDecoration(
          color: _getRowColor(item),
          border: Border(
            bottom: BorderSide(
              color: AppTheme.sage.withOpacity(0.15),
              width: 0.5,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Row(
          children: cells.asMap().entries.map((cellEntry) {
            final cellIndex = cellEntry.key;
            final cell = cellEntry.value;
            
            return Expanded(
              flex: _getCompactColumnFlex('', cellIndex),
              child: Container(
                height: rowHeight,
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      color: AppTheme.sage.withOpacity(0.1),
                      width: 0.5,
                    ),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
                  child: Center(child: cell),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }).toList(),
  );
}

// Compact cell builders with smaller text
Widget _buildCompactTextCell(String text) {
  return Container(
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 8,
        color: AppTheme.darkGreen,
      ),
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
      textAlign: TextAlign.center,
    ),
  );
}

Widget _buildCompactCurrencyCell(dynamic value) {
  double amount = _parseDouble(value);
  bool isNonZero = amount != 0.0;

  return Container(
    padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 1),
    decoration: isNonZero
        ? BoxDecoration(
            color: AppTheme.golden.withOpacity(0.15),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: AppTheme.golden.withOpacity(0.3),
              width: 0.5,
            ),
          )
        : null,
    child: Text(
      amount == 0.0 ? '-' : '₹${amount.toStringAsFixed(0)}', // Removed decimals to save space
      style: TextStyle(
        fontSize: 8,
        color: isNonZero ? AppTheme.darkGreen : AppTheme.sage.withOpacity(0.6),
        fontWeight: isNonZero ? FontWeight.bold : FontWeight.normal,
      ),
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
    ),
  );
}

Widget _buildCompactCopyableCell(String text, String fieldType, int rowIndex) {
  final copyKey = '${fieldType}_$rowIndex';
  final isCopied = _copiedStates[copyKey] ?? false;

  return InkWell(
    onTap: text.isNotEmpty ? () => _copyToClipboard(text, copyKey) : null,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      decoration: BoxDecoration(
        color: text.isNotEmpty
            ? (isCopied
                ? AppTheme.sage.withOpacity(0.2)
                : AppTheme.sage.withOpacity(0.05))
            : null,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 8,
          color: text.isNotEmpty
              ? AppTheme.darkGreen
              : AppTheme.sage.withOpacity(0.6),
          fontWeight: text.isNotEmpty ? FontWeight.w500 : FontWeight.normal,
        ),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
        textAlign: TextAlign.center,
      ),
    ),
  );
}

Widget _buildCompactStatusCell(String status, Color statusColor) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          statusColor.withOpacity(0.2),
          statusColor.withOpacity(0.1),
        ],
      ),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: statusColor.withOpacity(0.3),
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          status == 'Match'
              ? Icons.check_circle_rounded
              : Icons.error_rounded,
          color: statusColor,
          size: 8,
        ),
        const SizedBox(width: 2),
        Text(
          status,
          style: TextStyle(
            color: statusColor,
            fontWeight: FontWeight.bold,
            fontSize: 7,
          ),
        ),
      ],
    ),
  );
}

// New method to build responsive header row that fits screen width
Widget _buildResponsiveHeaderRow() {
  const double headerHeight = 85.0;
  
  // Priority columns that should always be visible
  final priorityHeaders = [
    'Source', 'Type', 'RefNo', 'Machine', 'Date', 
    'Cloud Pay', 'Gateway Pay', 'Status'
  ];

  return Container(
    height: headerHeight,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Row(
      children: priorityHeaders.asMap().entries.map((entry) {
        final index = entry.key;
        final header = entry.value;
        
        return Expanded(
          flex: _getColumnFlex(header),
          child: Container(
            height: headerHeight,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: AppTheme.sage.withOpacity(0.3),
                  width: 0.5,
                ),
              ),
            ),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Text(
                  header,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGreen,
                    fontSize: 10,
                    height: 1.1,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    ),
  );
}

// Helper method to assign flex values for different column widths
int _getColumnFlex(String header) {
  switch (header) {
    case 'Source':
    case 'Type':
    case 'Status':
      return 1; // Smaller columns
    case 'RefNo':
    case 'Machine':
      return 2; // Medium columns
    case 'Date':
      return 1; // Small column
    case 'Cloud Pay':
    case 'Gateway Pay':
      return 2; // Wider for amounts
    default:
      return 1;
  }
}

// New method to build responsive data rows that fit screen width
Widget _buildResponsiveDataRows() {
  const double rowHeight = 52.0;

  return Column(
    children: _getCurrentPageData().asMap().entries.map<Widget>((entry) {
      final index = entry.key;
      final item = entry.value;

      // Calculate totals for simplified display
      double cloudTotal = _parseDouble(item['Cloud_Payment']) +
          _parseDouble(item['Cloud_Refund']) +
          _parseDouble(item['Cloud_MRefund']);
      
      double gatewayTotal = _parseDouble(item['Paytm_Payment']) +
          _parseDouble(item['Phonepe_Payment']) +
          _parseDouble(item['VMSMoney_Payment']) +
          _parseDouble(item['Card_Payment']) +
          _parseDouble(item['Sodexo_Payment']) +
          _parseDouble(item['HDFC_Payment']) +
          _parseDouble(item['CASH_Payment']) -
          _parseDouble(item['Paytm_Refund']) -
          _parseDouble(item['Phonepe_Refund']) -
          _parseDouble(item['VMSMoney_Refund']) -
          _parseDouble(item['Card_Refund']) -
          _parseDouble(item['Sodexo_Refund']) -
          _parseDouble(item['HDFC_Refund']);

      String status;
      Color statusColor;
      if ((cloudTotal - gatewayTotal).abs() < 0.01) {
        status = 'Match';
        statusColor = AppTheme.sage;
      } else {
        status = 'Mismatch';
        statusColor = Colors.red;
      }

      // Simplified cells array matching priority headers
      final cells = [
        _buildCompactCell(item['Txn_Source']?.toString() ?? ''),
        _buildCompactCell(item['Txn_Type']?.toString() ?? ''),
        _buildCopyableCell(item['Txn_RefNo']?.toString() ?? '', 'txn_ref', index),
        _buildCopyableCell(item['Txn_Machine']?.toString() ?? '', 'machine', index),
        _buildCompactCell(item['Txn_Date']?.toString().split('T')[0] ?? ''),
        _buildCurrencyCell(cloudTotal), // Combined cloud amount
        _buildCurrencyCell(gatewayTotal), // Combined gateway amount
        _buildStatusCell(status, statusColor),
      ];

      return Container(
        height: rowHeight,
        decoration: BoxDecoration(
          color: _getRowColor(item),
          border: Border(
            bottom: BorderSide(
              color: AppTheme.sage.withOpacity(0.15),
              width: 0.5,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: cells.asMap().entries.map((cellEntry) {
            final cellIndex = cellEntry.key;
            final cell = cellEntry.value;
            final header = ['Source', 'Type', 'RefNo', 'Machine', 'Date', 'Cloud Pay', 'Gateway Pay', 'Status'][cellIndex];
            
            return Expanded(
              flex: _getColumnFlex(header),
              child: Container(
                height: rowHeight,
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      color: AppTheme.sage.withOpacity(0.15),
                      width: 0.5,
                    ),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                  child: Center(child: cell),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }).toList(),
  );
}

Widget _buildHeaderRow() {
  const double columnWidth = 130.0; // Slightly wider for better readability
  const double headerHeight = 85.0;
  
  final headers = [
    'Txn Source', 'Txn Type', 'Txn RefNo', 'Machine', 'MID', 'Date',
    'Cloud Payment', 'Cloud Refund', 'Cloud MRefund', 'Paytm Payment',
    'Paytm Refund', 'PhonePe Payment', 'PhonePe Refund', 'VMSMoney Payment',
    'VMSMoney Refund', 'Card Payment', 'Card Refund', 'Sodexo Payment',
    'Sodexo Refund', 'HDFC Payment', 'HDFC Refund', 'Cash Payment', 'Status'
  ];

  return Container(
    height: headerHeight,
    child: Row(
      children: headers.asMap().entries.map((entry) {
        final index = entry.key;
        final header = entry.value;
        
        return Container(
          width: columnWidth,
          height: headerHeight,
          decoration: BoxDecoration(
            color: AppTheme.sage.withOpacity(0.1),
            border: Border(
              right: BorderSide(
                color: AppTheme.sage.withOpacity(0.3),
                width: 1,
              ),
            ),
          ),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              child: _buildColumnHeader(header),
            ),
          ),
        );
      }).toList(),
    ),
  );
}

// Updated data rows with better alignment
Widget _buildDataRows() {
  const double columnWidth = 130.0;
  const double rowHeight = 52.0;

  return Column(
    children: _getCurrentPageData().asMap().entries.map<Widget>((entry) {
      final index = entry.key;
      final item = entry.value;

      // Calculate match status (existing logic)
      double cloudTotal = _parseDouble(item['Cloud_Payment']) +
          _parseDouble(item['Cloud_Refund']) +
          _parseDouble(item['Cloud_MRefund']);
      double gatewayTotal = _parseDouble(item['Paytm_Payment']) +
          _parseDouble(item['Phonepe_Payment']) +
          _parseDouble(item['VMSMoney_Payment']) +
          _parseDouble(item['Card_Payment']) +
          _parseDouble(item['Sodexo_Payment']) +
          _parseDouble(item['HDFC_Payment']) +
          _parseDouble(item['CASH_Payment']) -
          _parseDouble(item['Paytm_Refund']) -
          _parseDouble(item['Phonepe_Refund']) -
          _parseDouble(item['VMSMoney_Refund']) -
          _parseDouble(item['Card_Refund']) -
          _parseDouble(item['Sodexo_Refund']) -
          _parseDouble(item['HDFC_Refund']);

      String status;
      Color statusColor;
      if ((cloudTotal - gatewayTotal).abs() < 0.01) {
        status = 'Match';
        statusColor = AppTheme.sage;
      } else {
        status = 'Mismatch';
        statusColor = Colors.red;
      }

      final cells = [
        _buildCompactCell(item['Txn_Source']?.toString() ?? ''),
        _buildCompactCell(item['Txn_Type']?.toString() ?? ''),
        _buildCopyableCell(item['Txn_RefNo']?.toString() ?? '', 'txn_ref', index),
        _buildCopyableCell(item['Txn_Machine']?.toString() ?? '', 'machine', index),
        _buildCopyableCell(item['Txn_MID']?.toString() ?? '', 'mid', index),
        _buildCompactCell(item['Txn_Date']?.toString().split('T')[0] ?? ''),
        _buildCurrencyCell(item['Cloud_Payment']),
        _buildCurrencyCell(item['Cloud_Refund']),
        _buildCurrencyCell(item['Cloud_MRefund']),
        _buildCurrencyCell(item['Paytm_Payment']),
        _buildCurrencyCell(item['Paytm_Refund']),
        _buildCurrencyCell(item['Phonepe_Payment']),
        _buildCurrencyCell(item['Phonepe_Refund']),
        _buildCurrencyCell(item['VMSMoney_Payment']),
        _buildCurrencyCell(item['VMSMoney_Refund']),
        _buildCurrencyCell(item['Card_Payment']),
        _buildCurrencyCell(item['Card_Refund']),
        _buildCurrencyCell(item['Sodexo_Payment']),
        _buildCurrencyCell(item['Sodexo_Refund']),
        _buildCurrencyCell(item['HDFC_Payment']),
        _buildCurrencyCell(item['HDFC_Refund']),
        _buildCurrencyCell(item['CASH_Payment']),
        _buildStatusCell(status, statusColor),
      ];

      return Container(
        height: rowHeight,
        decoration: BoxDecoration(
          color: _getRowColor(item),
          border: Border(
            bottom: BorderSide(
              color: AppTheme.sage.withOpacity(0.15),
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: cells.asMap().entries.map((cellEntry) => Container(
            width: columnWidth,
            height: rowHeight,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: AppTheme.sage.withOpacity(0.15),
                  width: 0.5,
                ),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Center(child: cellEntry.value),
            ),
          )).toList(),
        ),
      );
    }).toList(),
  );
}

  // Helper method to build compact text cells
  Widget _buildCompactCell(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 1),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          color: AppTheme.darkGreen,
        ),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }

  // Helper method to build currency cells - enhanced with highlighting
  Widget _buildCurrencyCell(dynamic value) {
    double amount = _parseDouble(value);
    bool isNonZero = amount != 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      decoration: isNonZero
          ? BoxDecoration(
              color: AppTheme.golden.withOpacity(0.15),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: AppTheme.golden.withOpacity(0.3),
                width: 0.5,
              ),
            )
          : null,
      child: Text(
        _formatCurrency(value),
        style: TextStyle(
          fontSize: 11,
          color:
              isNonZero ? AppTheme.darkGreen : AppTheme.sage.withOpacity(0.6),
          fontWeight: isNonZero ? FontWeight.bold : FontWeight.normal,
        ),
        textAlign: TextAlign.right,
      ),
    );
  }

  // Helper method to build status cells
  Widget _buildStatusCell(String status, Color statusColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            statusColor.withOpacity(0.2),
            statusColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statusColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status == 'Match'
                ? Icons.check_circle_rounded
                : Icons.error_rounded,
            color: statusColor,
            size: 12,
          ),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white,
              AppTheme.cream.withOpacity(0.5),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.sage.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 64,
                color: AppTheme.sage,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No data matches your criteria',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppTheme.darkGreen,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Try adjusting your search or filter settings',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.sage,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.sage.withOpacity(0.1),
            AppTheme.sage.withOpacity(0.05),
          ],
        ),
        border: Border(
          top: BorderSide(color: AppTheme.sage.withOpacity(0.2)),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.sage.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _isLoading ? Icons.sync_rounded : Icons.info_rounded,
              color: AppTheme.sage,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _statusMessage,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.darkGreen,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (_isLoading)
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.sage),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _copyToClipboard(String text, String key) async {
    if (text.isEmpty) return;

    try {
      await Clipboard.setData(ClipboardData(text: text));

      setState(() {
        _copiedStates[key] = true;
      });

      // Show success snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Text('Copied: $text'),
            ],
          ),
          backgroundColor: AppTheme.sage,
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.only(bottom: 60, left: 16, right: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

      // Reset copied state after 2 seconds
      _copyTimer?.cancel();
      _copyTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _copiedStates[key] = false;
          });
        }
      });
    } catch (e) {
      _showSnackBar('Failed to copy: $e', isError: true);
    }
  }

  Widget _buildCopyableCell(String text, String fieldType, int rowIndex) {
    final copyKey = '${fieldType}_$rowIndex';
    final isCopied = _copiedStates[copyKey] ?? false;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: InkWell(
        onTap: text.isNotEmpty ? () => _copyToClipboard(text, copyKey) : null,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: text.isNotEmpty
                ? (isCopied
                    ? AppTheme.sage.withOpacity(0.2)
                    : AppTheme.sage.withOpacity(0.05))
                : null,
            borderRadius: BorderRadius.circular(4),
            border: text.isNotEmpty
                ? Border.all(
                    color: isCopied
                        ? AppTheme.sage.withOpacity(0.4)
                        : AppTheme.sage.withOpacity(0.1),
                    width: 0.5)
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 11,
                    color: text.isNotEmpty
                        ? AppTheme.darkGreen
                        : AppTheme.sage.withOpacity(0.6),
                    fontWeight:
                        text.isNotEmpty ? FontWeight.w500 : FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              if (text.isNotEmpty) ...[
                const SizedBox(width: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    isCopied ? Icons.check_rounded : Icons.copy_rounded,
                    key: ValueKey(isCopied),
                    color: isCopied
                        ? AppTheme.sage
                        : AppTheme.sage.withOpacity(0.6),
                    size: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
