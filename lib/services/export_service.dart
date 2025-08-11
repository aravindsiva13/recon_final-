import 'dart:io';
import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';

class ExportService {
  /// Export data with EXACT database column structure for verification
  static Future<String?> exportForVerification(
      List<dynamic> data, String fileName) async {
    try {
      if (data.isEmpty) {
        throw Exception('No data to export');
      }

      print('🔄 Preparing verification export with ${data.length} rows');

      // EXACT database column structure
      List<List<dynamic>> csvData = [];

      // Headers matching your database structure
      List<String> headers = [
        'Txn_Source',
        'Txn_Type',
        'Txn_RefNo',
        'Txn_Machine',
        'Txn_MID',
        'Txn_Date',
        'Cloud_Payment',
        'Cloud_Refund',
        'Cloud_MRefund',
        'Paytm_Payment',
        'Paytm_Refund',
        'Phonepe_Payment',
        'Phonepe_Refund',
        'VMSMoney_Payment',
        'VMSMoney_Refund',
        'Card_Payment',
        'Card_Refund',
        'Sodexo_Payment',
        'Sodexo_Refund',
        'HDFC_Payment',
        'HDFC_Refund',
        'CASH_Payment'
      ];

      csvData.add(headers);

      // Export data rows with EXACT mapping
      for (var row in data) {
        List<dynamic> csvRow = [
          row['Txn_Source']?.toString() ?? '',
          row['Txn_Type']?.toString() ?? '',
          row['Txn_RefNo']?.toString() ?? '',
          row['Txn_Machine']?.toString() ?? '',
          row['Txn_MID']?.toString() ?? '',
          _formatDate(row['Txn_Date']),
          _formatDouble(row['Cloud_Payment']),
          _formatDouble(row['Cloud_Refund']),
          _formatDouble(row['Cloud_MRefund']),
          _formatDouble(row['Paytm_Payment']),
          _formatDouble(row['Paytm_Refund']),
          _formatDouble(row['Phonepe_Payment']),
          _formatDouble(row['Phonepe_Refund']),
          _formatDouble(row['VMSMoney_Payment']),
          _formatDouble(row['VMSMoney_Refund']),
          _formatDouble(row['Card_Payment']),
          _formatDouble(row['Card_Refund']),
          _formatDouble(row['Sodexo_Payment']),
          _formatDouble(row['Sodexo_Refund']),
          _formatDouble(row['HDFC_Payment']),
          _formatDouble(row['HDFC_Refund']),
          _formatDouble(row['CASH_Payment']),
        ];
        csvData.add(csvRow);
      }

      // Convert to CSV
      String csvString = const ListToCsvConverter().convert(csvData);

      // Get storage directory
      Directory? directory;
      if (Platform.isAndroid) {
        var status = await Permission.storage.request();
        if (status.isDenied) {
          throw Exception('Storage permission denied');
        }
        directory = await getExternalStorageDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        throw Exception('Could not access storage directory');
      }

      // Save file with verification prefix
      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String fullFileName = 'verification_${fileName}_$timestamp.csv';
      File file = File('${directory.path}/$fullFileName');

      await file.writeAsString(csvString);

      print('✅ Verification export saved: ${file.path}');
      print('📊 Exported ${data.length} rows with ${headers.length} columns');

      return file.path;
    } catch (e) {
      print('❌ Verification export failed: $e');
      return null;
    }
  }

  /// Export data to CSV format (regular export)
  static Future<String?> exportToCSV(
      List<dynamic> data, String fileName) async {
    try {
      if (data.isEmpty) {
        throw Exception('No data to export');
      }

      // Get headers from first row
      Map<String, dynamic> firstRow = data.first;
      List<String> headers = firstRow.keys.toList();

      // Create CSV rows
      List<List<dynamic>> csvData = [];
      csvData.add(headers);

      // Add data rows
      for (var row in data) {
        List<dynamic> csvRow = [];
        for (String header in headers) {
          var value = row[header];
          if (value == null) {
            csvRow.add('');
          } else if (value is double) {
            csvRow.add(value.toStringAsFixed(2));
          } else {
            csvRow.add(value.toString());
          }
        }
        csvData.add(csvRow);
      }

      String csvString = const ListToCsvConverter().convert(csvData);

      Directory? directory;
      if (Platform.isAndroid) {
        var status = await Permission.storage.request();
        if (status.isDenied) {
          throw Exception('Storage permission denied');
        }
        directory = await getExternalStorageDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        throw Exception('Could not access storage directory');
      }

      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String fullFileName = '${fileName}_$timestamp.csv';
      File file = File('${directory.path}/$fullFileName');

      await file.writeAsString(csvString);

      print('✅ CSV exported to: ${file.path}');
      return file.path;
    } catch (e) {
      print('❌ CSV export failed: $e');
      return null;
    }
  }

  /// Export data to JSON format
  static Future<String?> exportToJSON(
      List<dynamic> data, String fileName) async {
    try {
      if (data.isEmpty) {
        throw Exception('No data to export');
      }

      // Convert to JSON
      String jsonString = const JsonEncoder.withIndent('  ').convert({
        'export_timestamp': DateTime.now().toIso8601String(),
        'total_records': data.length,
        'data': data
      });

      Directory? directory;
      if (Platform.isAndroid) {
        var status = await Permission.storage.request();
        if (status.isDenied) {
          throw Exception('Storage permission denied');
        }
        directory = await getExternalStorageDirectory();
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        throw Exception('Could not access storage directory');
      }

      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String fullFileName = '${fileName}_$timestamp.json';
      File file = File('${directory.path}/$fullFileName');

      await file.writeAsString(jsonString);

      print('✅ JSON exported to: ${file.path}');
      return file.path;
    } catch (e) {
      print('❌ JSON export failed: $e');
      return null;
    }
  }

  /// Share exported file
  static Future<void> shareFile(String filePath, String fileName) async {
    try {
      XFile file = XFile(filePath);
      await Share.shareXFiles([file], text: 'Exported data: $fileName');
    } catch (e) {
      print('❌ Share failed: $e');
    }
  }

  /// Helper method to format dates consistently
  static String _formatDate(dynamic date) {
    if (date == null) return '';
    try {
      if (date is String) {
        if (date.contains('T')) {
          // Already in ISO format, just return date part
          return date.split('T')[0];
        }
        DateTime parsedDate = DateTime.parse(date);
        return parsedDate.toIso8601String().split('T')[0];
      }
      if (date is DateTime) {
        return date.toIso8601String().split('T')[0];
      }
      return date.toString();
    } catch (e) {
      return date.toString();
    }
  }

  /// Helper method to format double values consistently
  static String _formatDouble(dynamic value) {
    if (value == null) return '0.00';

    double doubleValue;
    if (value is double) {
      doubleValue = value;
    } else if (value is int) {
      doubleValue = value.toDouble();
    } else if (value is String) {
      doubleValue = double.tryParse(value) ?? 0.0;
    } else {
      doubleValue = 0.0;
    }

    return doubleValue.toStringAsFixed(2);
  }

  /// Parse double values safely (helper for data processing)
  static double parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  /// Get properly formatted data for export
  static List<dynamic> prepareDataForExport(List<dynamic> rawData) {
    return rawData.map((item) {
      return {
        'Txn_Source': item['Txn_Source']?.toString() ?? '',
        'Txn_Type': item['Txn_Type']?.toString() ?? '',
        'Txn_RefNo': item['Txn_RefNo']?.toString() ?? '',
        'Txn_Machine': item['Txn_Machine']?.toString() ?? '',
        'Txn_MID': item['Txn_MID']?.toString() ?? '',
        'Txn_Date': item['Txn_Date']?.toString() ?? '',
        'Cloud_Payment': parseDouble(item['Cloud_Payment']),
        'Cloud_Refund': parseDouble(item['Cloud_Refund']),
        'Cloud_MRefund': parseDouble(item['Cloud_MRefund']),
        'Paytm_Payment': parseDouble(item['Paytm_Payment']),
        'Paytm_Refund': parseDouble(item['Paytm_Refund']),
        'Phonepe_Payment': parseDouble(item['Phonepe_Payment']),
        'Phonepe_Refund': parseDouble(item['Phonepe_Refund']),
        'VMSMoney_Payment': parseDouble(item['VMSMoney_Payment']),
        'VMSMoney_Refund': parseDouble(item['VMSMoney_Refund']),
        'Card_Payment': parseDouble(item['Card_Payment']),
        'Card_Refund': parseDouble(item['Card_Refund']),
        'Sodexo_Payment': parseDouble(item['Sodexo_Payment']),
        'Sodexo_Refund': parseDouble(item['Sodexo_Refund']),
        'HDFC_Payment': parseDouble(item['HDFC_Payment']),
        'HDFC_Refund': parseDouble(item['HDFC_Refund']),
        'CASH_Payment': parseDouble(item['CASH_Payment']),
      };
    }).toList();
  }
}
