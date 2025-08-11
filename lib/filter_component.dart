

import 'package:flutter/material.dart';

// Custom Theme Data (matching your app theme)
class AppTheme {
  static const Color sage = Color(0xFF606C38);
  static const Color darkGreen = Color(0xFF283618);
  static const Color cream = Color(0xFFFEFAE0);
  static const Color golden = Color(0xFFDDA15E);
  static const Color bronze = Color(0xFFBC6C25);
}

// Filter Model for managing filter state
class FilterModel {
  // Text Search Filters
  String searchQuery = '';
  String txnRefNo = '';
  String txnMachine = '';
  String txnMID = '';
  String txnSource = '';

  // Dropdown Filters
  String selectedTxnType = 'All';
  String selectedStatus = 'All';
  String selectedPaymentMethod = 'All';

  // Date Range Filters
  DateTime? startDate;
  DateTime? endDate;

  // Amount Range Filters
  double? minAmount;
  double? maxAmount;

  // Boolean Filters
  bool showOnlyMatches = false;
  bool showOnlyMismatches = false;
  bool showOnlyPayments = false;
  bool showOnlyRefunds = false;

  // Gateway Specific Filters
  bool hasPaytmTransactions = false;
  bool hasPhonepeTransactions = false;
  bool hasCardTransactions = false;
  bool hasCashTransactions = false;

  // Clear all filters
  void clearAll() {
    searchQuery = '';
    txnRefNo = '';
    txnMachine = '';
    txnMID = '';
    txnSource = '';
    selectedTxnType = 'All';
    selectedStatus = 'All';
    selectedPaymentMethod = 'All';
    startDate = null;
    endDate = null;
    minAmount = null;
    maxAmount = null;
    showOnlyMatches = false;
    showOnlyMismatches = false;
    showOnlyPayments = false;
    showOnlyRefunds = false;
    hasPaytmTransactions = false;
    hasPhonepeTransactions = false;
    hasCardTransactions = false;
    hasCashTransactions = false;
  }

  // Check if any filters are active
  bool get hasActiveFilters {
    return searchQuery.isNotEmpty ||
        txnRefNo.isNotEmpty ||
        txnMachine.isNotEmpty ||
        txnMID.isNotEmpty ||
        txnSource.isNotEmpty ||
        selectedTxnType != 'All' ||
        selectedStatus != 'All' ||
        selectedPaymentMethod != 'All' ||
        startDate != null ||
        endDate != null ||
        minAmount != null ||
        maxAmount != null ||
        showOnlyMatches ||
        showOnlyMismatches ||
        showOnlyPayments ||
        showOnlyRefunds ||
        hasPaytmTransactions ||
        hasPhonepeTransactions ||
        hasCardTransactions ||
        hasCashTransactions;
  }
}

// Filter Results Model
class FilterResults {
  final List<dynamic> filteredData;
  final int totalRecords;
  final double totalCloudAmount;
  final double totalGatewayAmount;
  final int matchedRecords;
  final int mismatchedRecords;
  final double matchPercentage;
  final Map<String, int> statusBreakdown;
  final Map<String, double> amountBreakdown;

  FilterResults({
    required this.filteredData,
    required this.totalRecords,
    required this.totalCloudAmount,
    required this.totalGatewayAmount,
    required this.matchedRecords,
    required this.mismatchedRecords,
    required this.matchPercentage,
    required this.statusBreakdown,
    required this.amountBreakdown,
  });
}

// Main Filter Component
class FilterComponent extends StatefulWidget {
  final List<dynamic> originalData;
  final Function(FilterResults) onFilterChanged;
  final FilterModel? initialFilter;

  const FilterComponent({
    super.key,
    required this.originalData,
    required this.onFilterChanged,
    this.initialFilter,
  });

  @override
  State<FilterComponent> createState() => _FilterComponentState();
}



class _FilterComponentState extends State<FilterComponent>
    with TickerProviderStateMixin {
  late FilterModel _filterModel;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isExpanded = false; // START COLLAPSED

  // Dropdown options
  final List<String> _txnTypes = [
    'All',
    'Payment',
    'Refund',
    'Transfer',
    'Adjustment'
  ];
  final List<String> _statusOptions = [
    'All',
    'Perfect Match',
    'Mismatch',
  ];
  final List<String> _paymentMethods = [
    'All',
    'Paytm',
    'PhonePe',
    'Card',
    'Cash',
    'VMSMoney',
    'Sodexo',
    'HDFC'
  ];

  @override
  void initState() {
    super.initState();
    _filterModel = widget.initialFilter ?? FilterModel();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    // Apply initial filter after the build completes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyFilters();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Parse double values safely
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  // ✅ UPDATED: Apply all filters to data using BACKEND-CALCULATED fields
  void _applyFilters() {
    List<dynamic> filtered = List.from(widget.originalData);

    // Text search filters
    if (_filterModel.searchQuery.isNotEmpty) {
      final query = _filterModel.searchQuery.toLowerCase();
      filtered = filtered.where((record) {
        return record['Txn_RefNo']?.toString().toLowerCase().contains(query) == true ||
            record['Txn_Machine']?.toString().toLowerCase().contains(query) == true ||
            record['Txn_MID']?.toString().toLowerCase().contains(query) == true ||
            record['Txn_Source']?.toString().toLowerCase().contains(query) == true;
      }).toList();
    }

    // Specific field filters
    if (_filterModel.txnRefNo.isNotEmpty) {
      filtered = filtered.where((record) {
        return record['Txn_RefNo']
                ?.toString()
                .toLowerCase()
                .contains(_filterModel.txnRefNo.toLowerCase()) ==
            true;
      }).toList();
    }

    if (_filterModel.txnMachine.isNotEmpty) {
      filtered = filtered.where((record) {
        return record['Txn_Machine']
                ?.toString()
                .toLowerCase()
                .contains(_filterModel.txnMachine.toLowerCase()) ==
            true;
      }).toList();
    }

    if (_filterModel.txnMID.isNotEmpty) {
      filtered = filtered.where((record) {
        return record['Txn_MID']
                ?.toString()
                .toLowerCase()
                .contains(_filterModel.txnMID.toLowerCase()) ==
            true;
      }).toList();
    }

    if (_filterModel.txnSource.isNotEmpty) {
      filtered = filtered.where((record) {
        return record['Txn_Source']
                ?.toString()
                .toLowerCase()
                .contains(_filterModel.txnSource.toLowerCase()) ==
            true;
      }).toList();
    }

    // Dropdown filters
    if (_filterModel.selectedTxnType != 'All') {
      filtered = filtered.where((record) {
        return record['Txn_Type']?.toString() == _filterModel.selectedTxnType;
      }).toList();
    }

    // Payment Method Filter Logic
    if (_filterModel.selectedPaymentMethod != 'All') {
      filtered = filtered.where((record) {
        final method = _filterModel.selectedPaymentMethod;

        switch (method) {
          case 'Paytm':
            return _parseDouble(record['Paytm_Payment']) > 0 ||
                _parseDouble(record['Paytm_Refund']) > 0;
          case 'PhonePe':
            return _parseDouble(record['Phonepe_Payment']) > 0 ||
                _parseDouble(record['Phonepe_Refund']) > 0;
          case 'Card':
            return _parseDouble(record['Card_Payment']) > 0 ||
                _parseDouble(record['Card_Refund']) > 0;
          case 'Cash':
            return _parseDouble(record['CASH_Payment']) > 0;
          case 'VMSMoney':
            return _parseDouble(record['VMSMoney_Payment']) > 0 ||
                _parseDouble(record['VMSMoney_Refund']) > 0;
          case 'Sodexo':
            return _parseDouble(record['Sodexo_Payment']) > 0 ||
                _parseDouble(record['Sodexo_Refund']) > 0;
          case 'HDFC':
            return _parseDouble(record['HDFC_Payment']) > 0 ||
                _parseDouble(record['HDFC_Refund']) > 0;
          default:
            return record['Txn_Type']
                        ?.toString()
                        .toLowerCase()
                        .contains(method.toLowerCase()) ==
                    true ||
                record['Txn_Source']
                        ?.toString()
                        .toLowerCase()
                        .contains(method.toLowerCase()) ==
                    true;
        }
      }).toList();
    }

    // ✅ UPDATED: Status filter using BACKEND-CALCULATED field
    if (_filterModel.selectedStatus != 'All') {
      filtered = filtered.where((record) {
        final serverStatus = record['Reconciliation_Status']?.toString() ?? '';
        
        if (_filterModel.selectedStatus == 'Perfect Match') {
          return serverStatus == 'PERFECT_MATCH';
        } else if (_filterModel.selectedStatus == 'Mismatch') {
          return serverStatus == 'INVESTIGATE';
        }
        return true;
      }).toList();
    }

    // Date range filters
    if (_filterModel.startDate != null || _filterModel.endDate != null) {
      filtered = filtered.where((record) {
        final dateStr = record['Txn_Date']?.toString();
        if (dateStr == null) return false;

        try {
          final recordDate = DateTime.parse(dateStr.split('T')[0]);

          if (_filterModel.startDate != null &&
              recordDate.isBefore(_filterModel.startDate!)) {
            return false;
          }
          if (_filterModel.endDate != null &&
              recordDate.isAfter(_filterModel.endDate!)) {
            return false;
          }
          return true;
        } catch (e) {
          return false;
        }
      }).toList();
    }

    // ✅ UPDATED: Amount range filters using BACKEND-CALCULATED Cloud_Total
    if (_filterModel.minAmount != null || _filterModel.maxAmount != null) {
      filtered = filtered.where((record) {
        final cloudTotal = _parseDouble(record['Cloud_Total']);

        if (_filterModel.minAmount != null &&
            cloudTotal < _filterModel.minAmount!) {
          return false;
        }
        if (_filterModel.maxAmount != null &&
            cloudTotal > _filterModel.maxAmount!) {
          return false;
        }
        return true;
      }).toList();
    }

    // ✅ UPDATED: Boolean filters using BACKEND-CALCULATED status
    if (_filterModel.showOnlyMatches || _filterModel.showOnlyMismatches) {
      filtered = filtered.where((record) {
        final serverStatus = record['Reconciliation_Status']?.toString() ?? '';
        final isMatch = serverStatus == 'PERFECT_MATCH';
        
        if (_filterModel.showOnlyMatches && !isMatch) return false;
        if (_filterModel.showOnlyMismatches && isMatch) return false;
        return true;
      }).toList();
    }

    // ✅ UPDATED: Payment filter using BACKEND values
    if (_filterModel.showOnlyPayments) {
      filtered = filtered.where((record) {
        final cloudTotal = _parseDouble(record['Cloud_Total']);
        final gatewayTotal = _parseDouble(record['Gateway_Total']);
        return cloudTotal > 0 || gatewayTotal > 0;
      }).toList();
    }

    // ✅ UPDATED: Refund filter using backend logic  
    if (_filterModel.showOnlyRefunds) {
      filtered = filtered.where((record) {
        final cloudRefund = _parseDouble(record['Cloud_Refund']);
        final cloudMRefund = _parseDouble(record['Cloud_MRefund']);
        final hasCloudRefunds = cloudRefund < 0 || cloudMRefund < 0;
        
        final hasGatewayRefunds = _parseDouble(record['Paytm_Refund']) > 0 ||
            _parseDouble(record['Phonepe_Refund']) > 0 ||
            _parseDouble(record['VMSMoney_Refund']) > 0 ||
            _parseDouble(record['Card_Refund']) > 0 ||
            _parseDouble(record['Sodexo_Refund']) > 0 ||
            _parseDouble(record['HDFC_Refund']) > 0;
        
        return hasCloudRefunds || hasGatewayRefunds;
      }).toList();
    }

    // Gateway specific filters (unchanged - these are based on individual payment fields)
    if (_filterModel.hasPaytmTransactions) {
      filtered = filtered.where((record) {
        return _parseDouble(record['Paytm_Payment']) > 0 ||
            _parseDouble(record['Paytm_Refund']) > 0;
      }).toList();
    }

    if (_filterModel.hasPhonepeTransactions) {
      filtered = filtered.where((record) {
        return _parseDouble(record['Phonepe_Payment']) > 0 ||
            _parseDouble(record['Phonepe_Refund']) > 0;
      }).toList();
    }

    if (_filterModel.hasCardTransactions) {
      filtered = filtered.where((record) {
        return _parseDouble(record['Card_Payment']) > 0 ||
            _parseDouble(record['Card_Refund']) > 0;
      }).toList();
    }

    if (_filterModel.hasCashTransactions) {
      filtered = filtered.where((record) {
        return _parseDouble(record['CASH_Payment']) > 0;
      }).toList();
    }

    // Calculate results and notify parent
    final results = _calculateResults(filtered);
    widget.onFilterChanged(results);
  }


  // ✅ UPDATED: Calculate comprehensive filter results using BACKEND fields only
  // FilterResults _calculateResults(List<dynamic> filteredData) {
  //   double totalCloudAmount = 0;
  //   double totalGatewayAmount = 0;
  //   int matchedRecords = 0;
  //   int mismatchedRecords = 0;
  //   Map<String, int> statusBreakdown = {};
  //   Map<String, double> amountBreakdown = {};

  //   for (var record in filteredData) {
  //     // ✅ USE ONLY BACKEND-CALCULATED VALUES (NO FRONTEND CALCULATIONS)
  //     final cloudTotal = _parseDouble(record['Cloud_Total']);
  //     final gatewayTotal = _parseDouble(record['Gateway_Total']);
      
  //     totalCloudAmount += cloudTotal;
  //     totalGatewayAmount += gatewayTotal;

  //     // ✅ USE ONLY BACKEND-CALCULATED STATUS
  //     final reconciliationStatus = record['Reconciliation_Status']?.toString() ?? '';
  //     if (reconciliationStatus == 'PERFECT_MATCH') {
  //       matchedRecords++;
  //     } else if (reconciliationStatus == 'INVESTIGATE') {
  //       mismatchedRecords++;
  //     }

  //     // Status breakdown by transaction type (display only)
  //     final txnType = record['Txn_Type']?.toString() ?? 'Unknown';
  //     statusBreakdown[txnType] = (statusBreakdown[txnType] ?? 0) + 1;

  //     // Individual gateway amounts for breakdown (display only, not for main totals)
  //     for (String gateway in ['Paytm', 'Phonepe', 'VMSMoney', 'Card', 'Sodexo', 'HDFC', 'CASH']) {
  //       final paymentField = gateway == 'CASH' ? 'CASH_Payment' : '${gateway}_Payment';
  //       final refundField = gateway == 'CASH' ? 'CASH_Refund' : '${gateway}_Refund';
        
  //       final payment = _parseDouble(record[paymentField]);
  //       final refund = _parseDouble(record[refundField] ?? 0);
  //       final amount = payment - refund;
        
  //       if (amount != 0) {
  //         amountBreakdown[gateway] = (amountBreakdown[gateway] ?? 0) + amount;
  //       }
  //     }
  //   }

  //   final matchPercentage = filteredData.isNotEmpty
  //       ? (matchedRecords / filteredData.length * 100)
  //       : 0.0;

  //   return FilterResults(
  //     filteredData: filteredData,
  //     totalRecords: filteredData.length,
  //     totalCloudAmount: totalCloudAmount,      // From backend Cloud_Total
  //     totalGatewayAmount: totalGatewayAmount,  // From backend Gateway_Total
  //     matchedRecords: matchedRecords,          // From backend status
  //     mismatchedRecords: mismatchedRecords,    // From backend status
  //     matchPercentage: matchPercentage,        // From backend counts
  //     statusBreakdown: statusBreakdown,
  //     amountBreakdown: amountBreakdown,
  //   );
  // }

FilterResults _calculateResults(List<dynamic> filteredData) {
  double totalCloudAmount = 0;
  double totalGatewayAmount = 0;
  int matchedRecords = 0;
  int mismatchedRecords = 0;
  Map<String, int> statusBreakdown = {};
  Map<String, double> amountBreakdown = {};

  for (var record in filteredData) {
    // ✅ USE ONLY BACKEND-CALCULATED VALUES (NO FRONTEND CALCULATIONS)
    final cloudTotal = _parseDouble(record['Cloud_Total']);
    final gatewayTotal = _parseDouble(record['Gateway_Total']);
    
    totalCloudAmount += cloudTotal;
    totalGatewayAmount += gatewayTotal;

    // ✅ USE ONLY BACKEND-CALCULATED STATUS
    final reconciliationStatus = record['Reconciliation_Status']?.toString() ?? '';
    if (reconciliationStatus == 'PERFECT_MATCH') {
      matchedRecords++;
    } else if (reconciliationStatus == 'INVESTIGATE') {
      mismatchedRecords++;
    }

    // Status breakdown by transaction type (display only)
    final txnType = record['Txn_Type']?.toString() ?? 'Unknown';
    statusBreakdown[txnType] = (statusBreakdown[txnType] ?? 0) + 1;

    // Individual gateway amounts for breakdown (display only, not for main totals)
    for (String gateway in ['Paytm', 'Phonepe', 'VMSMoney', 'Card', 'Sodexo', 'HDFC', 'CASH']) {
      final paymentField = gateway == 'CASH' ? 'CASH_Payment' : '${gateway}_Payment';
      final refundField = gateway == 'CASH' ? 'CASH_Refund' : '${gateway}_Refund';
      
      final payment = _parseDouble(record[paymentField]);
      final refund = _parseDouble(record[refundField] ?? 0);
      final amount = payment - refund;
      
      if (amount != 0) {
        amountBreakdown[gateway] = (amountBreakdown[gateway] ?? 0) + amount;
      }
    }
  }

  final matchPercentage = filteredData.isNotEmpty
      ? (matchedRecords / filteredData.length * 100)
      : 0.0;

  return FilterResults(
    filteredData: filteredData,
    totalRecords: filteredData.length,
    totalCloudAmount: totalCloudAmount,      // From backend Cloud_Total
    totalGatewayAmount: totalGatewayAmount,  // From backend Gateway_Total
    matchedRecords: matchedRecords,          // From backend status
    mismatchedRecords: mismatchedRecords,    // From backend status
    matchPercentage: matchPercentage,        // From backend counts
    statusBreakdown: statusBreakdown,
    amountBreakdown: amountBreakdown,
  );
}


  // ✅ UPDATED: Matching record check using BACKEND status only
  bool _isMatchingRecord(dynamic record) {
    // ✅ USE ONLY BACKEND-CALCULATED STATUS
    final status = record['Reconciliation_Status']?.toString() ?? '';
    return status == 'PERFECT_MATCH';
  }

  // GET ACTIVE FILTER COUNT
  int _getActiveFilterCount() {
    int count = 0;
    if (_filterModel.searchQuery.isNotEmpty) count++;
    if (_filterModel.txnRefNo.isNotEmpty) count++;
    if (_filterModel.txnMachine.isNotEmpty) count++;
    if (_filterModel.txnMID.isNotEmpty) count++;
    if (_filterModel.selectedTxnType != 'All') count++;
    if (_filterModel.selectedStatus != 'All') count++;
    if (_filterModel.selectedPaymentMethod != 'All') count++;
    if (_filterModel.startDate != null) count++;
    if (_filterModel.endDate != null) count++;
    if (_filterModel.minAmount != null) count++;
    if (_filterModel.maxAmount != null) count++;
    if (_filterModel.showOnlyMatches) count++;
    if (_filterModel.showOnlyMismatches) count++;
    if (_filterModel.showOnlyPayments) count++;
    if (_filterModel.showOnlyRefunds) count++;
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            AppTheme.cream.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darkGreen.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Filter Header - ALWAYS VISIBLE
          _buildFilterHeader(),

          // Expandable Filter Content - COLLAPSED BY DEFAULT
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _isExpanded ? null : 0,
            child: _isExpanded
                ? FadeTransition(
                    opacity: _fadeAnimation,
                    child: _buildFilterContent(),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }


  Widget _buildFilterHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            AppTheme.cream.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darkGreen.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
              if (_isExpanded) {
                _animationController.forward();
              } else {
                _animationController.reverse();
              }
            });
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              children: [
                Row(
                  children: [
                    // Filter Icon
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.sage.withOpacity(0.8),
                            AppTheme.sage.withOpacity(0.6),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: Colors.white,
                        size: 12,
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Compact Search Field (when collapsed)
                    if (!_isExpanded)
                      Expanded(
                        child: Container(
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
                          ),
                          child: TextField(
                            controller: TextEditingController(text: _filterModel.searchQuery),
                            decoration: const InputDecoration(
                              hintText: 'Quick search...',
                              hintStyle: TextStyle(color: AppTheme.sage, fontSize: 11),
                              prefixIcon: Icon(Icons.search_rounded, color: AppTheme.sage, size: 14),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                              isDense: true,
                            ),
                            style: const TextStyle(fontSize: 11),
                            onChanged: (value) {
                              setState(() {
                                _filterModel.searchQuery = value;
                              });
                              _applyFilters();
                            },
                          ),
                        ),
                      ),

                    // Filter Title (when expanded)
                    if (_isExpanded)
                      const Expanded(
                        child: Text(
                          'Advanced Filters',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkGreen,
                          ),
                        ),
                      ),

                    // Active Filter Count Badge
                    if (_filterModel.hasActiveFilters) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.bronze, AppTheme.golden],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${_getActiveFilterCount()}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(width: 8),

                    // Expand/Collapse Arrow
                    AnimatedRotation(
                      turns: _isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppTheme.sage,
                        size: 18,
                      ),
                    ),
                  ],
                ),

                // Show active filter summary when collapsed
                if (!_isExpanded && _filterModel.hasActiveFilters) ...[
                  const SizedBox(height: 8),
                  _buildActiveFiltersSummary(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveFiltersSummary() {
    List<String> activeFilters = [];

    // Collect active filter descriptions
    if (_filterModel.selectedStatus != 'All') {
      activeFilters.add('Status: ${_filterModel.selectedStatus}');
    }
    if (_filterModel.selectedPaymentMethod != 'All') {
      activeFilters.add('Payment: ${_filterModel.selectedPaymentMethod}');
    }
    if (_filterModel.startDate != null || _filterModel.endDate != null) {
      String dateRange = '';
      if (_filterModel.startDate != null && _filterModel.endDate != null) {
        dateRange = 'Date: ${_filterModel.startDate!.day}/${_filterModel.startDate!.month} - ${_filterModel.endDate!.day}/${_filterModel.endDate!.month}';
      } else if (_filterModel.startDate != null) {
        dateRange = 'From: ${_filterModel.startDate!.day}/${_filterModel.startDate!.month}/${_filterModel.startDate!.year}';
      } else if (_filterModel.endDate != null) {
        dateRange = 'Until: ${_filterModel.endDate!.day}/${_filterModel.endDate!.month}/${_filterModel.endDate!.year}';
      }
      if (dateRange.isNotEmpty) activeFilters.add(dateRange);
    }
    if (_filterModel.minAmount != null || _filterModel.maxAmount != null) {
      String amountRange = '';
      if (_filterModel.minAmount != null && _filterModel.maxAmount != null) {
        amountRange = 'Amount: ₹${_filterModel.minAmount!.toStringAsFixed(0)} - ₹${_filterModel.maxAmount!.toStringAsFixed(0)}';
      } else if (_filterModel.minAmount != null) {
        amountRange = 'Min: ₹${_filterModel.minAmount!.toStringAsFixed(0)}';
      } else if (_filterModel.maxAmount != null) {
        amountRange = 'Max: ₹${_filterModel.maxAmount!.toStringAsFixed(0)}';
      }
      if (amountRange.isNotEmpty) activeFilters.add(amountRange);
    }
    if (_filterModel.showOnlyPayments) {
      activeFilters.add('Payments Only');
    }
    if (_filterModel.showOnlyRefunds) {
      activeFilters.add('Refunds Only');
    }

    if (activeFilters.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppTheme.sage.withOpacity(0.05),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.sage.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.filter_alt_rounded, color: AppTheme.sage, size: 12),
              const SizedBox(width: 4),
              Text(
                'Active Filters:',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.sage,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: activeFilters
                .map((filter) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.sage.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.sage.withOpacity(0.2)),
                      ),
                      child: Text(
                        filter,
                        style: const TextStyle(
                          fontSize: 9,
                          color: AppTheme.darkGreen,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  // COMPACT FILTER CONTENT
  Widget _buildFilterContent() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // QUICK FILTERS ROW - Most commonly used
          _buildQuickFiltersRow(),

          const SizedBox(height: 12),

          // EXPANDABLE DETAILED FILTERS
          ExpansionTile(
            title: const Text(
              'More Filters',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            children: [
              const SizedBox(height: 8),
              _buildTextFilters(),
              const SizedBox(height: 12),
              _buildDateFilters(),
              const SizedBox(height: 12),
              _buildAmountFilters(),
            ],
          ),
        ],
      ),
    );
  }

  // QUICK FILTERS - Most important ones in a single row
  Widget _buildQuickFiltersRow() {
    return Row(
      children: [
        Expanded(
          child: _buildDropdown('Status', _filterModel.selectedStatus,
              ['All', 'Perfect Match', 'Mismatch'], (value) {
            setState(() {
              _filterModel.selectedStatus = value!;
            });
            _applyFilters();
          }),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildDropdown(
              'Payment Method', _filterModel.selectedPaymentMethod, [
            'All',
            'Paytm',
            'PhonePe',
            'Card',
            'Cash',
            'VMSMoney',
            'Sodexo',
            'HDFC'
          ], (value) {
            setState(() {
              _filterModel.selectedPaymentMethod = value!;
            });
            _applyFilters();
          }),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 120,
          child: ElevatedButton.icon(
            onPressed: () {
              setState(() {
                _filterModel.clearAll();
              });
              _applyFilters();
            },
            icon: const Icon(Icons.clear_all_rounded, size: 14),
            label: const Text('Clear', style: TextStyle(fontSize: 11)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // COMPACT DROPDOWN
  Widget _buildDropdown(String label, String value, List<String> options,
      Function(String?) onChanged) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppTheme.sage, fontSize: 11),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          isDense: true,
        ),
        dropdownColor: Colors.white,
        style: const TextStyle(fontSize: 12, color: AppTheme.darkGreen),
        items: options.map((option) {
          return DropdownMenuItem(
            value: option,
            child: Text(option, style: const TextStyle(fontSize: 12)),
          );
        }).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTextFilters() {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _buildTextField('Transaction RefNo', _filterModel.txnRefNo, (value) {
          setState(() {
            _filterModel.txnRefNo = value;
          });
          _applyFilters();
        }),
        _buildTextField('Machine', _filterModel.txnMachine, (value) {
          setState(() {
            _filterModel.txnMachine = value;
          });
          _applyFilters();
        }),
        _buildTextField('MID', _filterModel.txnMID, (value) {
          setState(() {
            _filterModel.txnMID = value;
          });
          _applyFilters();
        }),
        _buildTextField('Source', _filterModel.txnSource, (value) {
          setState(() {
            _filterModel.txnSource = value;
          });
          _applyFilters();
        }),
      ],
    );
  }

  Widget _buildTextField(String label, String value, Function(String) onChanged) {
    return SizedBox(
      width: 200,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
        ),
        child: TextField(
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(color: AppTheme.sage),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.all(12),
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildDateFilters() {
    return Row(
      children: [
        Expanded(
          child: _buildDateField('Start Date', _filterModel.startDate, (date) {
            setState(() {
              _filterModel.startDate = date;
            });
            _applyFilters();
          }),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildDateField('End Date', _filterModel.endDate, (date) {
            setState(() {
              _filterModel.endDate = date;
            });
            _applyFilters();
          }),
        ),
      ],
    );
  }

  Widget _buildDateField(String label, DateTime? value, Function(DateTime?) onChanged) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
      ),
      child: InkWell(
        onTap: () async {
          final date = await showDatePicker(
            context: context,
            initialDate: value ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
          );
          if (date != null) {
            onChanged(date);
          }
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_rounded, color: AppTheme.sage, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  value != null
                      ? '${value.day}/${value.month}/${value.year}'
                      : label,
                  style: TextStyle(
                    color: value != null ? AppTheme.darkGreen : AppTheme.sage,
                    fontSize: 14,
                  ),
                ),
              ),
              if (value != null)
                InkWell(
                  onTap: () => onChanged(null),
                  child: const Icon(Icons.clear_rounded, color: AppTheme.sage, size: 16),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountFilters() {
    return Row(
      children: [
        Expanded(
          child: _buildAmountField('Min Amount', _filterModel.minAmount, (value) {
            setState(() {
              _filterModel.minAmount = value;
            });
            _applyFilters();
          }),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildAmountField('Max Amount', _filterModel.maxAmount, (value) {
            setState(() {
              _filterModel.maxAmount = value;
            });
            _applyFilters();
          }),
        ),
      ],
    );
  }

  Widget _buildAmountField(String label, double? value, Function(double?) onChanged) {
    final controller = TextEditingController(
      text: value != null ? value.toStringAsFixed(0) : '',
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.sage.withOpacity(0.3)),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: AppTheme.sage),
          prefixText: '₹',
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(12),
        ),
        keyboardType: TextInputType.number,
        onChanged: (text) {
          final amount = double.tryParse(text);
          onChanged(amount);
        },
      ),
    );
  }
}