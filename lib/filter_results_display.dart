

import 'package:flutter/material.dart';

// Custom Theme Data (matching your app theme)
class AppTheme {
  static const Color sage = Color(0xFF606C38);
  static const Color darkGreen = Color(0xFF283618);
  static const Color cream = Color(0xFFFEFAE0);
  static const Color golden = Color(0xFFDDA15E);
  static const Color bronze = Color(0xFFBC6C25);
}

// Enhanced Filter Results Model
class FilterResultsSummary {
  final List<dynamic> filteredData;
  final int totalRecords;
  final double totalCloudAmount;
  final double totalGatewayAmount;
  final int matchedRecords;
  final int mismatchedRecords;
  final double matchPercentage;
  final double amountDifference;

  FilterResultsSummary({
    required this.filteredData,
    required this.totalRecords,
    required this.totalCloudAmount,
    required this.totalGatewayAmount,
    required this.matchedRecords,
    required this.mismatchedRecords,
    required this.matchPercentage,
    required this.amountDifference,
  });

  // ✅ UPDATED: Factory method using ONLY backend-calculated fields
  // factory FilterResultsSummary.fromData(List<dynamic> filteredData) {
  //   double totalCloudAmount = 0;
  //   double totalGatewayAmount = 0;
  //   int matchedRecords = 0;
  //   int mismatchedRecords = 0;

  //   for (var record in filteredData) {
  //     // ✅ STRICTLY USE BACKEND-CALCULATED VALUES
  //     totalCloudAmount += _parseDouble(record['Cloud_Total']);
  //     totalGatewayAmount += _parseDouble(record['Gateway_Total']);

  //     // ✅ STRICTLY USE BACKEND-CALCULATED STATUS
  //     final status = record['Reconciliation_Status']?.toString() ?? '';
  //     if (status == 'PERFECT_MATCH') {
  //       matchedRecords++;
  //     } else if (status == 'INVESTIGATE') {
  //       mismatchedRecords++;
  //     }
  //   }

  //   final matchPercentage = filteredData.isNotEmpty
  //       ? (matchedRecords / filteredData.length * 100)
  //       : 0.0;

  //   return FilterResultsSummary(
  //     filteredData: filteredData,
  //     totalRecords: filteredData.length,
  //     totalCloudAmount: totalCloudAmount,
  //     totalGatewayAmount: totalGatewayAmount,
  //     matchedRecords: matchedRecords,
  //     mismatchedRecords: mismatchedRecords,
  //     matchPercentage: matchPercentage,
  //     amountDifference: totalCloudAmount - totalGatewayAmount,
  //   );
  // }

// ✅ UPDATED: Factory method using ONLY backend-calculated fields
factory FilterResultsSummary.fromData(List<dynamic> filteredData) {
  double totalCloudAmount = 0;
  double totalGatewayAmount = 0;
  int matchedRecords = 0;
  int mismatchedRecords = 0;

  for (var record in filteredData) {
    // ✅ STRICTLY USE BACKEND-CALCULATED VALUES
    totalCloudAmount += _parseDouble(record['Cloud_Total']);
    totalGatewayAmount += _parseDouble(record['Gateway_Total']);

    // ✅ STRICTLY USE BACKEND-CALCULATED STATUS
    final status = record['Reconciliation_Status']?.toString() ?? '';
    if (status == 'PERFECT_MATCH') {
      matchedRecords++;
    } else if (status == 'INVESTIGATE') {
      mismatchedRecords++;
    }
  }

  final matchPercentage = filteredData.isNotEmpty
      ? (matchedRecords / filteredData.length * 100)
      : 0.0;

  return FilterResultsSummary(
    filteredData: filteredData,
    totalRecords: filteredData.length,
    totalCloudAmount: totalCloudAmount,
    totalGatewayAmount: totalGatewayAmount,
    matchedRecords: matchedRecords,
    mismatchedRecords: mismatchedRecords,
    matchPercentage: matchPercentage,
    amountDifference: totalCloudAmount - totalGatewayAmount,
  );
}


  // ✅ HELPER METHOD: Parse double values safely
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }
}

// Ultra Minimal Filter Results Display Widget
class UltraMinimalFilterResultsDisplay extends StatelessWidget {
  final FilterResultsSummary results;
  final bool isExpanded;
  final VoidCallback? onToggle;

  const UltraMinimalFilterResultsDisplay({
    super.key,
    required this.results,
    this.isExpanded = false,
    this.onToggle,
  });

  // Compact currency formatting with abbreviations
  String _formatCurrency(double amount) {
    if (amount == 0) return '₹0';
    if (amount >= 100000) return '₹${(amount / 100000).toStringAsFixed(1)}L';
    if (amount >= 1000) return '₹${(amount / 1000).toStringAsFixed(1)}k';
    return '₹${amount.toStringAsFixed(0)}';
  }

  // Detailed currency formatting for expanded view
  String _formatLargeCurrency(double amount) {
    if (amount == 0) return '₹0.00';
    return '₹${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white,
                  AppTheme.cream.withOpacity(0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppTheme.sage.withOpacity(0.15)),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.darkGreen.withOpacity(0.03),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              children: [
                // Ultra Compact Summary (Always Visible)
                _buildUltraCompactSummary(),

                // Detailed Breakdown (Expandable)
                if (isExpanded)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _buildExpandedContent(),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUltraCompactSummary() {
    return Row(
      children: [
        // Results Icon
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.sage, AppTheme.darkGreen],
            ),
            borderRadius: BorderRadius.circular(3),
          ),
          child: const Icon(
            Icons.analytics_outlined,
            color: Colors.white,
            size: 10,
          ),
        ),

        const SizedBox(width: 8),

        // Compact Stats - Single Line
        Expanded(
          child: Row(
            children: [
              // Records
              _buildMicroStat(
                  results.totalRecords.toString(), 'records', AppTheme.sage),

              const SizedBox(width: 12),

              // Cloud vs Gateway
              _buildMicroStat(_formatCurrency(results.totalCloudAmount),
                  'cloud', AppTheme.golden),

              const Text(' / ',
                  style: TextStyle(color: AppTheme.sage, fontSize: 10)),

              _buildMicroStat(_formatCurrency(results.totalGatewayAmount),
                  'gateway', AppTheme.bronze),
            ],
          ),
        ),

        // Match Status Badge
        _buildMicroMatchBadge(),

        const SizedBox(width: 6),

        // Expand Arrow (if onToggle provided)
        if (onToggle != null)
          AnimatedRotation(
            turns: isExpanded ? 0.5 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppTheme.sage.withOpacity(0.7),
              size: 14,
            ),
          ),
      ],
    );
  }

  Widget _buildMicroStat(String value, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(width: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 8,
            color: color.withOpacity(0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildMicroMatchBadge() {
    final bool hasMatches = results.matchedRecords > 0;
    final bool hasMismatches = results.mismatchedRecords > 0;

    Color badgeColor;
    String badgeText;

    if (hasMatches && !hasMismatches) {
      badgeColor = Colors.green;
      badgeText = '✓';
    } else if (!hasMatches && hasMismatches) {
      badgeColor = Colors.red;
      badgeText = '✗';
    } else if (hasMatches && hasMismatches) {
      badgeColor = Colors.orange;
      badgeText = '~';
    } else {
      badgeColor = AppTheme.sage;
      badgeText = '?';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: badgeColor.withOpacity(0.3), width: 0.5),
      ),
      child: Text(
        badgeText,
        style: TextStyle(
          color: badgeColor,
          fontWeight: FontWeight.bold,
          fontSize: 9,
        ),
      ),
    );
  }

  Widget _buildExpandedContent() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.sage.withOpacity(0.03),
            AppTheme.sage.withOpacity(0.01),
          ],
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: [
          // Detailed amounts row
          Row(
            children: [
              Expanded(
                child: _buildDetailStat(
                  'Cloud Total',
                  _formatLargeCurrency(results.totalCloudAmount),
                  AppTheme.golden,
                  Icons.cloud_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDetailStat(
                  'Gateway Total',
                  _formatLargeCurrency(results.totalGatewayAmount),
                  AppTheme.bronze,
                  Icons.payment_outlined,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // Match statistics row
          Row(
            children: [
              Expanded(
                child: _buildDetailStat(
                  'Matches',
                  '${results.matchedRecords} (${results.matchPercentage.toStringAsFixed(1)}%)',
                  Colors.green,
                  Icons.check_circle_outline,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDetailStat(
                  'Mismatches',
                  results.mismatchedRecords.toString(),
                  Colors.red,
                  Icons.error_outline,
                ),
              ),
            ],
          ),

          // Amount difference (if significant)
          if (results.amountDifference.abs() > 0.01) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Colors.orange.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warning_amber_outlined,
                      color: Colors.orange, size: 12),
                  const SizedBox(width: 4),
                  Text(
                    'Difference: ${_formatLargeCurrency(results.amountDifference.abs())}',
                    style: const TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.w600,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailStat(
      String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 10),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 9,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// Original CompactFilterResultsDisplay for backward compatibility
class CompactFilterResultsDisplay extends StatelessWidget {
  final FilterResultsSummary results;
  final bool isExpanded;
  final VoidCallback? onToggle;

  const CompactFilterResultsDisplay({
    super.key,
    required this.results,
    this.isExpanded = false,
    this.onToggle,
  });

  String _formatCurrency(double amount) {
    if (amount == 0) return '₹0';
    return amount >= 1000
        ? '₹${(amount / 1000).toStringAsFixed(1)}k'
        : '₹${amount.toStringAsFixed(0)}';
  }

  String _formatLargeCurrency(double amount) {
    if (amount == 0) return '₹0.00';
    return '₹${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            AppTheme.cream.withOpacity(0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darkGreen.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: AppTheme.sage.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Compact Summary Row (Always Visible)
          _buildCompactSummary(),

          // Detailed Breakdown (Expandable)
          if (isExpanded)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: _buildDetailedBreakdown(),
            ),
        ],
      ),
    );
  }

  Widget _buildCompactSummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Summary Icon
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.sage, AppTheme.darkGreen],
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.summarize_rounded,
              color: Colors.white,
              size: 16,
            ),
          ),

          const SizedBox(width: 12),

          // Quick Stats
          Expanded(
            child: Row(
              children: [
                // Records Count
                _buildQuickStat(
                  'Records',
                  results.totalRecords.toString(),
                  AppTheme.sage,
                  Icons.receipt_long_rounded,
                ),

                const SizedBox(width: 16),

                // Cloud Amount
                _buildQuickStat(
                  'Cloud',
                  _formatCurrency(results.totalCloudAmount),
                  AppTheme.golden,
                  Icons.cloud_rounded,
                ),

                const SizedBox(width: 16),

                // Gateway Amount
                _buildQuickStat(
                  'Gateway',
                  _formatCurrency(results.totalGatewayAmount),
                  AppTheme.bronze,
                  Icons.payment_rounded,
                ),
              ],
            ),
          ),

          // Match Status Indicator
          _buildMatchIndicator(),

          // Expand/Collapse Button
          if (onToggle != null)
            IconButton(
              onPressed: onToggle,
              icon: AnimatedRotation(
                turns: isExpanded ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.expand_more_rounded,
                  color: AppTheme.sage,
                  size: 18,
                ),
              ),
              tooltip: isExpanded ? 'Hide Details' : 'Show Details',
            ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(
      String label, String value, Color color, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 12),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildMatchIndicator() {
    final bool hasMatches = results.matchedRecords > 0;
    final bool hasMismatches = results.mismatchedRecords > 0;

    Color indicatorColor;
    IconData indicatorIcon;
    String indicatorText;

    if (hasMatches && !hasMismatches) {
      indicatorColor = Colors.green;
      indicatorIcon = Icons.check_circle_rounded;
      indicatorText = 'All Match';
    } else if (!hasMatches && hasMismatches) {
      indicatorColor = Colors.red;
      indicatorIcon = Icons.error_rounded;
      indicatorText = 'All Mismatch';
    } else if (hasMatches && hasMismatches) {
      indicatorColor = Colors.orange;
      indicatorIcon = Icons.warning_rounded;
      indicatorText = 'Mixed';
    } else {
      indicatorColor = AppTheme.sage;
      indicatorIcon = Icons.info_rounded;
      indicatorText = 'No Data';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: indicatorColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: indicatorColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(indicatorIcon, color: indicatorColor, size: 12),
          const SizedBox(width: 4),
          Text(
            indicatorText,
            style: TextStyle(
              color: indicatorColor,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedBreakdown() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.sage.withOpacity(0.05),
            AppTheme.sage.withOpacity(0.02),
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Detailed Amount Display
          Row(
            children: [
              Expanded(
                child: _buildDetailedMetric(
                  'Cloud Total',
                  _formatLargeCurrency(results.totalCloudAmount),
                  AppTheme.golden,
                  Icons.cloud_rounded,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDetailedMetric(
                  'Gateway Total',
                  _formatLargeCurrency(results.totalGatewayAmount),
                  AppTheme.bronze,
                  Icons.payment_rounded,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Match Statistics
          Row(
            children: [
              Expanded(
                child: _buildDetailedMetric(
                  'Perfect Matches',
                  '${results.matchedRecords} (${results.matchPercentage.toStringAsFixed(1)}%)',
                  Colors.green,
                  Icons.check_circle_rounded,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDetailedMetric(
                  'Mismatches',
                  results.mismatchedRecords.toString(),
                  Colors.red,
                  Icons.error_rounded,
                ),
              ),
            ],
          ),

          // Amount Difference (if any)
          if (results.amountDifference.abs() > 0.01) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.orange.withOpacity(0.15),
                    Colors.orange.withOpacity(0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Amount Difference',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _formatLargeCurrency(results.amountDifference.abs()),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailedMetric(
      String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}