// =====================================================================
// SAARI GENERAL STORE - COMPLETE MANAGEMENT PORTAL (PART 1 OF 2)
// =====================================================================

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:excel/excel.dart' as xls;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:uuid/uuid.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SaariStoreApp());
}

class SaariStoreApp extends StatelessWidget {
  const SaariStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAARI GENERAL STORE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B2545),
          primary: const Color(0xFF0B2545),
          secondary: const Color(0xFFF25F22),
          surface: const Color(0xFFF8FAFC),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        ),
      ),
      home: const MainStoreScreen(),
    );
  }
}

class CatalogItem {
  String id, name, category, uom, updatedAt;
  bool isReturnableDefault;
  CatalogItem({
    required this.id,
    required this.name,
    required this.category,
    required this.uom,
    this.isReturnableDefault = false,
    required this.updatedAt,
  });
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'uom': uom,
        'isReturnableDefault': isReturnableDefault,
        'updatedAt': updatedAt,
      };
  factory CatalogItem.fromMap(Map<String, dynamic> m) => CatalogItem(
        id: m['id'] ?? '',
        name: m['name'] ?? '',
        category: m['category'] ?? 'General',
        uom: m['uom'] ?? 'Pcs',
        isReturnableDefault: m['isReturnableDefault'] ?? false,
        updatedAt: m['updatedAt'] ?? '',
      );
}

class RequisitionLine {
  String itemId, itemName, uom, itemRemarks;
  double prevStock, reqQty, receivedQty;
  RequisitionLine({
    required this.itemId,
    required this.itemName,
    required this.uom,
    required this.prevStock,
    required this.reqQty,
    this.receivedQty = 0.0,
    this.itemRemarks = '',
  });
  Map<String, dynamic> toMap() => {
        'itemId': itemId,
        'itemName': itemName,
        'uom': uom,
        'prevStock': prevStock,
        'reqQty': reqQty,
        'receivedQty': receivedQty,
        'itemRemarks': itemRemarks,
      };
  factory RequisitionLine.fromMap(Map<String, dynamic> m) => RequisitionLine(
        itemId: m['itemId'] ?? '',
        itemName: m['itemName'] ?? '',
        uom: m['uom'] ?? 'Pcs',
        prevStock: (m['prevStock'] as num?)?.toDouble() ?? 0.0,
        reqQty: (m['reqQty'] as num?)?.toDouble() ?? 0.0,
        receivedQty: (m['receivedQty'] as num?)?.toDouble() ?? 0.0,
        itemRemarks: m['itemRemarks'] ?? '',
      );
}

class SentOutItem {
  String id, itemId, itemName, serialNo, uom, sentDate, purpose, remarks, returnedDate;
  double qty;
  bool isReturned;
  SentOutItem({
    required this.id,
    this.itemId = '',
    required this.itemName,
    this.serialNo = '',
    this.uom = 'Pcs',
    required this.qty,
    required this.sentDate,
    required this.purpose,
    this.remarks = '',
    this.isReturned = false,
    this.returnedDate = '',
  });
  Map<String, dynamic> toMap() => {
        'id': id,
        'itemId': itemId,
        'itemName': itemName,
        'serialNo': serialNo,
        'uom': uom,
        'qty': qty,
        'sentDate': sentDate,
        'purpose': purpose,
        'remarks': remarks,
        'isReturned': isReturned,
        'returnedDate': returnedDate,
      };
  factory SentOutItem.fromMap(Map<String, dynamic> m) => SentOutItem(
        id: m['id'] ?? '',
        itemId: m['itemId'] ?? '',
        itemName: m['itemName'] ?? '',
        serialNo: m['serialNo'] ?? '',
        uom: m['uom'] ?? 'Pcs',
        qty: (m['qty'] as num?)?.toDouble() ?? 1.0,
        sentDate: m['sentDate'] ?? '',
        purpose: m['purpose'] ?? '',
        remarks: m['remarks'] ?? '',
        isReturned: m['isReturned'] ?? false,
        returnedDate: m['returnedDate'] ?? '',
      );
}

class ReturnRequestLine {
  String sentItemId, sourceReqId, sourceReqNo, itemName, serialNo, uom, sentDate, purpose, remarks;
  double qty;
  bool isReturnedBack;
  ReturnRequestLine({
    required this.sentItemId,
    required this.sourceReqId,
    required this.sourceReqNo,
    required this.itemName,
    this.serialNo = '',
    this.uom = 'Pcs',
    required this.qty,
    required this.sentDate,
    required this.purpose,
    this.remarks = '',
    this.isReturnedBack = false,
  });
  Map<String, dynamic> toMap() => {
        'sentItemId': sentItemId,
        'sourceReqId': sourceReqId,
        'sourceReqNo': sourceReqNo,
        'itemName': itemName,
        'serialNo': serialNo,
        'uom': uom,
        'qty': qty,
        'sentDate': sentDate,
        'purpose': purpose,
        'remarks': remarks,
        'isReturnedBack': isReturnedBack,
      };
  factory ReturnRequestLine.fromMap(Map<String, dynamic> m) => ReturnRequestLine(
        sentItemId: m['sentItemId'] ?? '',
        sourceReqId: m['sourceReqId'] ?? '',
        sourceReqNo: m['sourceReqNo'] ?? '',
        itemName: m['itemName'] ?? '',
        serialNo: m['serialNo'] ?? '',
        uom: m['uom'] ?? 'Pcs',
        qty: (m['qty'] as num?)?.toDouble() ?? 1.0,
        sentDate: m['sentDate'] ?? '',
        purpose: m['purpose'] ?? '',
        remarks: m['remarks'] ?? '',
        isReturnedBack: m['isReturnedBack'] ?? false,
      );
}

class MaterialRequisition {
  String id, reqNo, date, targetStore, status, remarks, updatedAt;
  List<RequisitionLine> items;
  List<SentOutItem> sentItems;
  List<ReturnRequestLine> returnRequests;
  MaterialRequisition({
    required this.id,
    required this.reqNo,
    required this.date,
    required this.targetStore,
    this.status = 'Sent',
    this.remarks = '',
    required this.items,
    List<SentOutItem>? sentItems,
    List<ReturnRequestLine>? returnRequests,
    required this.updatedAt,
  })  : sentItems = sentItems ?? [],
        returnRequests = returnRequests ?? [];
  Map<String, dynamic> toMap() => {
        'id': id,
        'reqNo': reqNo,
        'date': date,
        'targetStore': targetStore,
        'status': status,
        'remarks': remarks,
        'items': items.map((i) => i.toMap()).toList(),
        'sentItems': sentItems.map((s) => s.toMap()).toList(),
        'returnRequests': returnRequests.map((r) => r.toMap()).toList(),
        'updatedAt': updatedAt,
      };
  factory MaterialRequisition.fromMap(Map<String, dynamic> m) => MaterialRequisition(
        id: m['id'] ?? '',
        reqNo: m['reqNo'] ?? '',
        date: m['date'] ?? '',
        targetStore: m['targetStore'] ?? '',
        status: m['status'] ?? 'Sent',
        remarks: m['remarks'] ?? '',
        items: (m['items'] as List? ?? []).whereType<Map>().map((i) => RequisitionLine.fromMap(Map<String, dynamic>.from(i))).toList(),
        sentItems: (m['sentItems'] as List? ?? []).whereType<Map>().map((s) => SentOutItem.fromMap(Map<String, dynamic>.from(s))).toList(),
        returnRequests: (m['returnRequests'] as List? ?? []).whereType<Map>().map((r) => ReturnRequestLine.fromMap(Map<String, dynamic>.from(r))).toList(),
        updatedAt: m['updatedAt'] ?? '',
      );
}

class JpReqLine {
  String itemId, itemName, uom, itemRemarks;
  double reqQty, issuedQty;
  JpReqLine({
    required this.itemId,
    required this.itemName,
    required this.uom,
    required this.reqQty,
    this.issuedQty = 0.0,
    this.itemRemarks = '',
  });
  Map<String, dynamic> toMap() => {
        'itemId': itemId,
        'itemName': itemName,
        'uom': uom,
        'reqQty': reqQty,
        'issuedQty': issuedQty,
        'itemRemarks': itemRemarks,
      };
  factory JpReqLine.fromMap(Map<String, dynamic> m) => JpReqLine(
        itemId: m['itemId'] ?? '',
        itemName: m['itemName'] ?? '',
        uom: m['uom'] ?? 'Pcs',
        reqQty: (m['reqQty'] as num?)?.toDouble() ?? 0.0,
        issuedQty: (m['issuedQty'] as num?)?.toDouble() ?? 0.0,
        itemRemarks: m['itemRemarks'] ?? '',
      );
}

class JpRequisition {
  String id, reqNo, jpName, requestDate, requiredByDate, status, remarks, updatedAt;
  bool isEdited;
  String lastEditedAt;
  List<JpReqLine> items;
  JpRequisition({
    required this.id,
    required this.reqNo,
    required this.jpName,
    required this.requestDate,
    required this.requiredByDate,
    this.status = 'Pending',
    this.remarks = '',
    this.isEdited = false,
    this.lastEditedAt = '',
    required this.items,
    required this.updatedAt,
  });
  Map<String, dynamic> toMap() => {
        'id': id,
        'reqNo': reqNo,
        'jpName': jpName,
        'requestDate': requestDate,
        'requiredByDate': requiredByDate,
        'status': status,
        'remarks': remarks,
        'isEdited': isEdited,
        'lastEditedAt': lastEditedAt,
        'items': items.map((i) => i.toMap()).toList(),
        'updatedAt': updatedAt,
      };
  factory JpRequisition.fromMap(Map<String, dynamic> m) => JpRequisition(
        id: m['id'] ?? '',
        reqNo: m['reqNo'] ?? '',
        jpName: m['jpName'] ?? '',
        requestDate: m['requestDate'] ?? '',
        requiredByDate: m['requiredByDate'] ?? '',
        status: m['status'] ?? 'Pending',
        remarks: m['remarks'] ?? '',
        isEdited: m['isEdited'] ?? false,
        lastEditedAt: m['lastEditedAt'] ?? '',
        items: (m['items'] as List? ?? []).whereType<Map>().map((i) => JpReqLine.fromMap(Map<String, dynamic>.from(i))).toList(),
        updatedAt: m['updatedAt'] ?? '',
      );
}

class StoreTx {
  String id, type, itemId, itemName, category, uom, date, jpName, sourceOrPerson, returnDueDate, remarks, requisitionId, serialNo, updatedAt;
  double qty;
  bool isReturnable, isReturned, hasAlarm;
  StoreTx({
    required this.id,
    required this.type,
    required this.itemId,
    required this.itemName,
    required this.category,
    required this.uom,
    required this.qty,
    required this.date,
    this.jpName = '',
    this.sourceOrPerson = '',
    this.isReturnable = false,
    this.returnDueDate = '',
    this.isReturned = false,
    this.hasAlarm = false,
    this.remarks = '',
    this.requisitionId = '',
    this.serialNo = '',
    required this.updatedAt,
  });
  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'itemId': itemId,
        'itemName': itemName,
        'category': category,
        'uom': uom,
        'qty': qty,
        'date': date,
        'jpName': jpName,
        'sourceOrPerson': sourceOrPerson,
        'isReturnable': isReturnable,
        'returnDueDate': returnDueDate,
        'isReturned': isReturned,
        'hasAlarm': hasAlarm,
        'remarks': remarks,
        'requisitionId': requisitionId,
        'serialNo': serialNo,
        'updatedAt': updatedAt,
      };
  factory StoreTx.fromMap(Map<String, dynamic> m) => StoreTx(
        id: m['id'] ?? '',
        type: m['type'] ?? 'RECEIVE',
        itemId: m['itemId'] ?? '',
        itemName: m['itemName'] ?? '',
        category: m['category'] ?? '',
        uom: m['uom'] ?? 'Pcs',
        qty: (m['qty'] as num?)?.toDouble() ?? 0.0,
        date: m['date'] ?? '',
        jpName: m['jpName'] ?? '',
        sourceOrPerson: m['sourceOrPerson'] ?? '',
        isReturnable: m['isReturnable'] ?? false,
        returnDueDate: m['returnDueDate'] ?? '',
        isReturned: m['isReturned'] ?? false,
        hasAlarm: m['hasAlarm'] ?? false,
        remarks: m['remarks'] ?? '',
        requisitionId: m['requisitionId'] ?? '',
        serialNo: m['serialNo'] ?? '',
        updatedAt: m['updatedAt'] ?? '',
      );
}

class JpProfile {
  String id, name, location, username, password, updatedAt;
  JpProfile({
    required this.id,
    required this.name,
    this.location = '',
    this.username = '',
    this.password = '1234',
    required this.updatedAt,
  });
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'location': location,
        'username': username,
        'password': password,
        'updatedAt': updatedAt,
      };
  factory JpProfile.fromMap(Map<String, dynamic> m) => JpProfile(
        id: m['id'] ?? '',
        name: m['name'] ?? '',
        location: m['location'] ?? '',
        username: m['username'] ?? '',
        password: m['password'] ?? '1234',
        updatedAt: m['updatedAt'] ?? '',
      );
}

class PpeEmployee {
  String id, name, designation, updatedAt;
  PpeEmployee({
    required this.id,
    required this.name,
    required this.designation,
    required this.updatedAt,
  });
  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'designation': designation,
        'updatedAt': updatedAt,
      };
  factory PpeEmployee.fromMap(Map<String, dynamic> m) => PpeEmployee(
        id: m['id'] ?? '',
        name: m['name'] ?? '',
        designation: m['designation'] ?? 'LABOUR',
        updatedAt: m['updatedAt'] ?? '',
      );
}

class PpeRequest {
  String id, requestDate, employeeId, employeeName, designation, requestedByRole, requestedByJp;
  double helmetQty, coverallQty, shoesQty, gogglesQty, eebaQty, monitorQty;
  String coverallSize, shoesSize, remarks, status, sentAt, receivingDate, collectedAt, createdAt, updatedAt;
  bool isLongShoes, isSentToHabshan;
  Map<String, String> itemStatuses;
  Map<String, String> itemApprovedDates;
  Map<String, String> itemCollectedDates;

  PpeRequest({
    required this.id,
    required this.requestDate,
    required this.employeeId,
    required this.employeeName,
    required this.designation,
    required this.requestedByRole,
    this.requestedByJp = '',
    this.helmetQty = 0,
    this.coverallQty = 0,
    this.coverallSize = 'L',
    this.shoesQty = 0,
    this.shoesSize = '42',
    this.isLongShoes = false,
    this.gogglesQty = 0,
    this.eebaQty = 0,
    this.monitorQty = 0,
    this.remarks = '',
    this.status = 'Pending',
    this.isSentToHabshan = false,
    this.sentAt = '',
    this.receivingDate = '',
    this.collectedAt = '',
    Map<String, String>? itemStatuses,
    Map<String, String>? itemApprovedDates,
    Map<String, String>? itemCollectedDates,
    required this.createdAt,
    required this.updatedAt,
  })  : itemStatuses = itemStatuses ?? {},
        itemApprovedDates = itemApprovedDates ?? {},
        itemCollectedDates = itemCollectedDates ?? {};

  List<String> requestedItemKeys() {
    final List<String> keys = [];
    if (coverallQty > 0) keys.add('coverall');
    if (shoesQty > 0) keys.add('shoes');
    if (helmetQty > 0) keys.add('helmet');
    if (gogglesQty > 0) keys.add('goggles');
    if (monitorQty > 0) keys.add('monitor');
    if (eebaQty > 0) keys.add('eeba');
    return keys;
  }

  String itemDisplayLabel(String key) {
    switch (key) {
      case 'coverall':
        return 'Coverall (${coverallQty.toStringAsFixed(coverallQty % 1 == 0 ? 0 : 1)} - $coverallSize)';
      case 'shoes':
        return 'Safety Shoes (${shoesQty.toStringAsFixed(shoesQty % 1 == 0 ? 0 : 1)} - $shoesSize${isLongShoes ? " LONG SHOES" : ""})';
      case 'helmet':
        return 'Safety Helmet (${helmetQty.toStringAsFixed(helmetQty % 1 == 0 ? 0 : 1)})';
      case 'goggles':
        return 'Safety Goggles (${gogglesQty.toStringAsFixed(gogglesQty % 1 == 0 ? 0 : 1)})';
      case 'monitor':
        return 'H2S Monitor (${monitorQty.toStringAsFixed(monitorQty % 1 == 0 ? 0 : 1)})';
      case 'eeba':
        return 'EEBA (${eebaQty.toStringAsFixed(eebaQty % 1 == 0 ? 0 : 1)})';
      default:
        return key;
    }
  }

  String statusForKey(String key) => itemStatuses[key] ?? status;

  Map<String, dynamic> toMap() => {
        'id': id,
        'requestDate': requestDate,
        'employeeId': employeeId,
        'employeeName': employeeName,
        'designation': designation,
        'requestedByRole': requestedByRole,
        'requestedByJp': requestedByJp,
        'helmetQty': helmetQty,
        'coverallQty': coverallQty,
        'coverallSize': coverallSize,
        'shoesQty': shoesQty,
        'shoesSize': shoesSize,
        'isLongShoes': isLongShoes,
        'gogglesQty': gogglesQty,
        'eebaQty': eebaQty,
        'monitorQty': monitorQty,
        'remarks': remarks,
        'status': status,
        'isSentToHabshan': isSentToHabshan,
        'sentAt': sentAt,
        'receivingDate': receivingDate,
        'collectedAt': collectedAt,
        'itemStatuses': itemStatuses,
        'itemApprovedDates': itemApprovedDates,
        'itemCollectedDates': itemCollectedDates,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory PpeRequest.fromMap(Map<String, dynamic> m) {
    final req = PpeRequest(
      id: m['id'] ?? '',
      requestDate: m['requestDate'] ?? '',
      employeeId: m['employeeId'] ?? '',
      employeeName: m['employeeName'] ?? '',
      designation: m['designation'] ?? '',
      requestedByRole: m['requestedByRole'] ?? 'STORE',
      requestedByJp: m['requestedByJp'] ?? '',
      helmetQty: (m['helmetQty'] as num?)?.toDouble() ?? 0.0,
      coverallQty: (m['coverallQty'] as num?)?.toDouble() ?? 0.0,
      coverallSize: m['coverallSize'] ?? 'L',
      shoesQty: (m['shoesQty'] as num?)?.toDouble() ?? 0.0,
      shoesSize: m['shoesSize'] ?? '42',
      isLongShoes: m['isLongShoes'] ?? false,
      gogglesQty: (m['gogglesQty'] as num?)?.toDouble() ?? 0.0,
      eebaQty: (m['eebaQty'] as num?)?.toDouble() ?? 0.0,
      monitorQty: (m['monitorQty'] as num?)?.toDouble() ?? 0.0,
      remarks: m['remarks'] ?? '',
      status: m['status'] ?? 'Pending',
      isSentToHabshan: m['isSentToHabshan'] ?? false,
      sentAt: m['sentAt'] ?? '',
      receivingDate: m['receivingDate'] ?? '',
      collectedAt: m['collectedAt'] ?? '',
      itemStatuses: (m['itemStatuses'] is Map) ? Map<String, String>.from((m['itemStatuses'] as Map).map((k, v) => MapEntry(k.toString(), v.toString()))) : {},
      itemApprovedDates: (m['itemApprovedDates'] is Map) ? Map<String, String>.from((m['itemApprovedDates'] as Map).map((k, v) => MapEntry(k.toString(), v.toString()))) : {},
      itemCollectedDates: (m['itemCollectedDates'] is Map) ? Map<String, String>.from((m['itemCollectedDates'] as Map).map((k, v) => MapEntry(k.toString(), v.toString()))) : {},
      createdAt: m['createdAt'] ?? m['updatedAt'] ?? '',
      updatedAt: m['updatedAt'] ?? '',
    );

    // Backward compatibility for legacy records without itemStatuses
    final keys = req.requestedItemKeys();
    for (var k in keys) {
      req.itemStatuses.putIfAbsent(k, () => req.status);
      if (req.itemStatuses[k] == 'Collected' && (req.itemCollectedDates[k] ?? '').isEmpty) {
        final d = req.collectedAt.isNotEmpty ? req.collectedAt : req.receivingDate;
        if (d.isNotEmpty) req.itemCollectedDates[k] = d;
      }
    }
    return req;
  }
}

class TrashItem {
  String id, type, title, subtitle, deletedAt;
  Map<String, dynamic> rawData;
  TrashItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.deletedAt,
    required this.rawData,
  });
  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'title': title,
        'subtitle': subtitle,
        'deletedAt': deletedAt,
        'rawData': rawData,
      };
  factory TrashItem.fromMap(Map<String, dynamic> m) => TrashItem(
        id: m['id'] ?? '',
        type: m['type'] ?? '',
        title: m['title'] ?? '',
        subtitle: m['subtitle'] ?? '',
        deletedAt: m['deletedAt'] ?? '',
        rawData: Map<String, dynamic>.from(m['rawData'] ?? {}),
      );
}

class _ExportSection {
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
  final List<double> colWidths;
  final Set<int> leftAlignCols;
  const _ExportSection({
    required this.title,
    required this.headers,
    required this.rows,
    required this.colWidths,
    this.leftAlignCols = const {},
  });
}

class MainStoreScreen extends StatefulWidget {
  const MainStoreScreen({super.key});
  @override
  State<MainStoreScreen> createState() => _MainStoreScreenState();
}

class _MainStoreScreenState extends State<MainStoreScreen> {
  static const String _defaultFirebaseUrl = 'https://saari-store-default-rtdb.firebaseio.com';
  static const String _defaultCloudStoreId = 'saari_general_store';

  String _activeRole = 'NONE';
  String _loggedJpName = '';
  String _rememberedJpName = '';
  String _rememberedJpUsername = '';
  int _navIndex = 0;
  Timer? _autoSyncTimer;

  List<CatalogItem> catalog = [];
  List<JpProfile> jpList = [];
  List<StoreTx> transactions = [];
  List<MaterialRequisition> requisitions = [];
  List<JpRequisition> jpRequisitions = [];
  List<TrashItem> recycleBin = [];

  List<PpeEmployee> ppeEmployees = [];
  List<PpeRequest> ppeRequests = [];
  List<String> ppeDesignations = [
    'LABOUR',
    'UIG LABOUR',
    'WELDER',
    'GRINDER MAN',
    'JOB PERFORMER',
    'DRIVER',
    'BUS DRIVER',
    'HIUB DRIVER',
    'JCB OPT',
    'QC',
    'STAFF',
    'SUPERVISOR',
    'FOREMAN',
    'ENGINEER',
    'SAFETY OFFICER',
  ];
  List<String> noLongShoesDesignations = ['LABOUR', 'LABOR', 'UIG LABOUR', 'UIG LAOUBER'];
  List<String> deletedPpeEmployeeIds = [];
  List<String> deletedPpeRequestIds = [];
  List<String> deletedPpeDesignations = [];

  final List<String> coverallSizes = ['S', 'M', 'L', 'XL', '2XL', '3XL', '4XL', '5XL'];
  final List<String> shoeSizes = ['39', '40', '41', '42', '43', '44', '45'];

  String _ppeReqSearch = '';
  String _ppeStatusFilter = 'ALL';
  String _ppeEmpSearch = '';
  String _jpPpeSearch = '';

  List<String> deletedItemIds = [], deletedJpIds = [], deletedTxIds = [], deletedReqIds = [], deletedJpReqIds = [];
  String? touchedId;

  String _catalogSearch = '';
  String _stockSearch = '';

  final List<String> commonUoms = ['Pcs', 'Mtr', 'Kg', 'Ltr', 'Box', 'Roll', 'Set', 'Pair', 'Drum', 'Can', 'Pkt', 'Bundle', 'Bag', 'Sheet'];
  final List<String> commonCategories = ['General', 'Tools & Tackles', 'Safety & PPE', 'Electrical', 'Mechanical Spares', 'Welding Consumables', 'Chemical & Paint', 'Civil Material'];

  final List<Color> dateBgPalette = const [Color(0xFFEBF5FF), Color(0xFFFEF3C7), Color(0xFFE8F5E9), Color(0xFFF3E8FF), Color(0xFFFFEDD5), Color(0xFFFCE7F3)];
  final List<Color> dateBorderPalette = const [Color(0xFF3B82F6), Color(0xFFD97706), Color(0xFF10B981), Color(0xFF8B5CF6), Color(0xFFF97316), Color(0xFFEC4899)];

  String _storePassword = '1234';
  String _managementPin = '5555';
  String _recoveryKey = 'SAARI-9999';
  String _securityUpdatedAt = '';
  String _firebaseUrl = _defaultFirebaseUrl;
  String _cloudStoreId = _defaultCloudStoreId;

  String _cloudConnectionState = 'SYNCING';
  String _lastSyncStatus = 'Connecting to Firebase...';
  String _lastSyncTime = '';
  String _lastSyncError = '';
  bool _wasOffline = false;
  bool _isSyncing = false;
  bool _syncQueued = false;
  int _consecutiveFailures = 0;

  late final TextEditingController _settingsUrlCtrl;
  late final TextEditingController _settingsKeyCtrl;

  @override
  void initState() {
    super.initState();
    _settingsUrlCtrl = TextEditingController(text: _firebaseUrl);
    _settingsKeyCtrl = TextEditingController(text: _cloudStoreId);
    _loadData().then((_) {
      _settingsUrlCtrl.text = _firebaseUrl;
      _settingsKeyCtrl.text = _cloudStoreId;
      if (_firebaseUrl.trim().isNotEmpty) {
        _syncWithCloud(silent: true);
      }
      _autoSyncTimer = Timer.periodic(const Duration(seconds: 15), (_) {
        if (_firebaseUrl.trim().isNotEmpty && !_isSyncing) {
          _syncWithCloud(silent: true);
        }
      });
    });
  }

  @override
  void dispose() {
    _autoSyncTimer?.cancel();
    _settingsUrlCtrl.dispose();
    _settingsKeyCtrl.dispose();
    super.dispose();
  }

  void _toggleTouch(String id) {
    setState(() {
      touchedId = (touchedId == id) ? null : id;
    });
  }

  BoxDecoration _cardTouchStyle(String id, {Color? defaultBg, Color? defaultBorder}) {
    final isT = (touchedId == id);
    return BoxDecoration(
      color: isT ? const Color(0xFFFEF3C7) : (defaultBg ?? Colors.white),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: isT ? const Color(0xFFF25F22) : (defaultBorder ?? Colors.black12),
        width: isT ? 2.2 : 1.0,
      ),
    );
  }

  List<CatalogItem> _filterCatalog(String query, {List<CatalogItem>? source}) {
    final base = source ?? catalog;
    if (query.trim().isEmpty) return base;
    final words = query.toLowerCase().trim().split(RegExp(r'\s+'));
    return base.where((item) {
      final haystack = '${item.name} ${item.category} ${item.uom}'.toLowerCase();
      return words.every((w) => haystack.contains(w));
    }).toList();
  }

  Map<String, int> _getRoutineFrequencyMapForJp(String jpName) {
    final Map<String, int> freq = {};
    if (jpName.trim().isEmpty) return freq;
    for (var req in jpRequisitions) {
      if (req.jpName == jpName) {
        for (var line in req.items) {
          freq[line.itemId] = (freq[line.itemId] ?? 0) + 1;
        }
      }
    }
    for (var tx in transactions) {
      if (tx.jpName == jpName && tx.type == 'ISSUE') {
        freq[tx.itemId] = (freq[tx.itemId] ?? 0) + 1;
      }
    }
    return freq;
  }

  List<CatalogItem> _sortCatalogForJp(List<CatalogItem> list, String jpName) {
    final freq = _getRoutineFrequencyMapForJp(jpName);
    if (freq.isEmpty) return list;
    final sorted = List<CatalogItem>.from(list);
    sorted.sort((a, b) {
      final fa = freq[a.id] ?? 0;
      final fb = freq[b.id] ?? 0;
      if (fa != fb) return fb.compareTo(fa);
      return 0;
    });
    return sorted;
  }

  List<Map<String, dynamic>> _parseRemoteList(dynamic raw) {
    if (raw == null) return [];
    final List<Map<String, dynamic>> out = [];
    if (raw is List) {
      for (var item in raw) {
        if (item is Map) out.add(Map<String, dynamic>.from(item));
      }
    } else if (raw is Map) {
      for (var v in raw.values) {
        if (v is Map) out.add(Map<String, dynamic>.from(v));
      }
    }
    return out;
  }

  List<String> _parseRemoteStringList(dynamic raw) {
    if (raw == null) return [];
    if (raw is List) return raw.where((e) => e != null).map((e) => e.toString()).toList();
    if (raw is Map) return raw.values.where((e) => e != null).map((e) => e.toString()).toList();
    return [];
  }

  bool _isRemoteNewer(String remoteUpdatedAt, String localUpdatedAt) {
    final rDt = DateTime.tryParse(remoteUpdatedAt);
    final lDt = DateTime.tryParse(localUpdatedAt);
    if (rDt == null) return false;
    if (lDt == null) return true;
    return rDt.isAfter(lDt);
  }

  Future<File> _getFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/saari_store_data.json');
  }

  Future<void> _loadData() async {
    try {
      final file = await _getFile();
      if (await file.exists()) {
        final data = jsonDecode(await file.readAsString());
        if (!mounted) return;
        setState(() {
          catalog = _parseRemoteList(data['catalog']).map((x) => CatalogItem.fromMap(x)).toList();
          jpList = _parseRemoteList(data['jpList']).map((x) => JpProfile.fromMap(x)).toList();
          transactions = _parseRemoteList(data['transactions']).map((x) => StoreTx.fromMap(x)).toList();
          requisitions = _parseRemoteList(data['requisitions']).map((x) => MaterialRequisition.fromMap(x)).toList();
          jpRequisitions = _parseRemoteList(data['jpRequisitions']).map((x) => JpRequisition.fromMap(x)).toList();
          recycleBin = _parseRemoteList(data['recycleBin']).map((x) => TrashItem.fromMap(x)).toList();
          deletedItemIds = _parseRemoteStringList(data['deletedItemIds']);
          deletedJpIds = _parseRemoteStringList(data['deletedJpIds']);
          deletedTxIds = _parseRemoteStringList(data['deletedTxIds']);
          deletedReqIds = _parseRemoteStringList(data['deletedReqIds']);
          deletedJpReqIds = _parseRemoteStringList(data['deletedJpReqIds']);

          ppeEmployees = _parseRemoteList(data['ppeEmployees']).map((x) => PpeEmployee.fromMap(x)).toList();
          ppeRequests = _parseRemoteList(data['ppeRequests']).map((x) => PpeRequest.fromMap(x)).toList();
          deletedPpeEmployeeIds = _parseRemoteStringList(data['deletedPpeEmployeeIds']);
          deletedPpeRequestIds = _parseRemoteStringList(data['deletedPpeRequestIds']);
          deletedPpeDesignations = _parseRemoteStringList(data['deletedPpeDesignations']);
          final savedDesigs = _parseRemoteStringList(data['ppeDesignations']);
          if (savedDesigs.isNotEmpty) {
            ppeDesignations = savedDesigs.toSet().toList();
          }
          final savedNoLong = _parseRemoteStringList(data['noLongShoesDesignations']);
          if (savedNoLong.isNotEmpty) {
            noLongShoesDesignations = savedNoLong.toSet().toList();
          }
          ppeEmployees.removeWhere((e) => deletedPpeEmployeeIds.contains(e.id));
          ppeRequests.removeWhere((r) => deletedPpeRequestIds.contains(r.id));
          ppeDesignations.removeWhere((d) => deletedPpeDesignations.contains(d));

          if (data['storePassword'] != null) _storePassword = data['storePassword'].toString();
          if (data['managementPin'] != null) _managementPin = data['managementPin'].toString();
          if (data['recoveryKey'] != null && data['recoveryKey'].toString().trim().isNotEmpty) {
            _recoveryKey = data['recoveryKey'].toString();
          }
          _securityUpdatedAt = data['securityUpdatedAt']?.toString() ?? '';
          if (_securityUpdatedAt.isEmpty && (_storePassword != '1234' || _managementPin != '5555' || _recoveryKey != 'SAARI-9999')) {
            _securityUpdatedAt = DateTime.now().toIso8601String();
          }

          final savedUrl = data['firebaseUrl']?.toString().trim() ?? '';
          _firebaseUrl = savedUrl.isNotEmpty ? savedUrl : _defaultFirebaseUrl;

          final savedKey = data['cloudStoreId']?.toString().trim() ?? '';
          _cloudStoreId = savedKey.isNotEmpty ? savedKey : _defaultCloudStoreId;

          catalog.removeWhere((i) => deletedItemIds.contains(i.id));
          jpList.removeWhere((j) => deletedJpIds.contains(j.id));
          transactions.removeWhere((t) => deletedTxIds.contains(t.id));
          requisitions.removeWhere((r) => deletedReqIds.contains(r.id));
          jpRequisitions.removeWhere((q) => deletedJpReqIds.contains(q.id));

          _rememberedJpName = data['rememberedJpName']?.toString() ?? '';
          _rememberedJpUsername = data['rememberedJpUsername']?.toString() ?? '';
          if (_rememberedJpUsername.trim().isNotEmpty) {
            final match = jpList.where((j) => j.username.trim().toLowerCase() == _rememberedJpUsername.trim().toLowerCase());
            if (match.isNotEmpty) {
              _activeRole = 'JP';
              _loggedJpName = match.first.name;
              _rememberedJpName = match.first.name;
            } else if (_rememberedJpName.trim().isNotEmpty) {
              _activeRole = 'JP';
              _loggedJpName = _rememberedJpName;
            }
          }
        });
      } else {
        _loadDefaultSeed();
      }
    } catch (_) {
      _loadDefaultSeed();
    }
  }

  void _loadDefaultSeed() {
    jpList = [
      JpProfile(id: const Uuid().v4(), name: 'JP-Alpha (Site 1)', location: 'Yard 1', username: 'alpha', password: '123', updatedAt: DateTime.now().toIso8601String()),
      JpProfile(id: const Uuid().v4(), name: 'JP-Beta (Workshop)', location: 'Bay 2', username: 'beta', password: '123', updatedAt: DateTime.now().toIso8601String()),
    ];
    catalog = [
      CatalogItem(id: const Uuid().v4(), name: 'Welding Machine 400A', category: 'Tools & Tackles', uom: 'Set', isReturnableDefault: true, updatedAt: DateTime.now().toIso8601String()),
      CatalogItem(id: const Uuid().v4(), name: 'Grinding Wheel 4"', category: 'Tools & Tackles', uom: 'Pcs', updatedAt: DateTime.now().toIso8601String()),
      CatalogItem(id: const Uuid().v4(), name: 'Welding Electrode E7018', category: 'Welding Consumables', uom: 'Pkt', updatedAt: DateTime.now().toIso8601String()),
      CatalogItem(id: const Uuid().v4(), name: 'Safety Helmet', category: 'Safety & PPE', uom: 'Pcs', isReturnableDefault: true, updatedAt: DateTime.now().toIso8601String()),
    ];
    _saveData();
  }

  Future<void> _saveData() async {
    try {
      final file = await _getFile();
      await file.writeAsString(jsonEncode({
        'catalog': catalog.map((x) => x.toMap()).toList(),
        'jpList': jpList.map((x) => x.toMap()).toList(),
        'transactions': transactions.map((x) => x.toMap()).toList(),
        'requisitions': requisitions.map((x) => x.toMap()).toList(),
        'jpRequisitions': jpRequisitions.map((x) => x.toMap()).toList(),
        'recycleBin': recycleBin.map((x) => x.toMap()).toList(),
        'deletedItemIds': deletedItemIds,
        'deletedJpIds': deletedJpIds,
        'deletedTxIds': deletedTxIds,
        'deletedReqIds': deletedReqIds,
        'deletedJpReqIds': deletedJpReqIds,
        'ppeEmployees': ppeEmployees.map((x) => x.toMap()).toList(),
        'ppeRequests': ppeRequests.map((x) => x.toMap()).toList(),
        'ppeDesignations': ppeDesignations,
        'noLongShoesDesignations': noLongShoesDesignations,
        'deletedPpeEmployeeIds': deletedPpeEmployeeIds,
        'deletedPpeRequestIds': deletedPpeRequestIds,
        'deletedPpeDesignations': deletedPpeDesignations,
        'storePassword': _storePassword,
        'managementPin': _managementPin,
        'recoveryKey': _recoveryKey,
        'securityUpdatedAt': _securityUpdatedAt,
        'firebaseUrl': _firebaseUrl,
        'cloudStoreId': _cloudStoreId,
        'rememberedJpName': _rememberedJpName,
        'rememberedJpUsername': _rememberedJpUsername,
      }));
    } catch (_) {}
  }

  double _getItemCurrentStock(String itemId) {
    double stock = 0.0;
    for (var t in transactions) {
      if (t.itemId == itemId) {
        if (t.type == 'RECEIVE' || t.type == 'RETURN' || t.type == 'ADJUST') stock += t.qty;
        if (t.type == 'ISSUE') stock -= t.qty;
      }
    }
    return stock;
  }

  String _fmtPrettyDate(String raw) {
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw;
    return DateFormat('dd-MMM-yyyy').format(dt);
  }

  String _fmtQty(double q) {
    if (q % 1 == 0) return q.toInt().toString();
    return q.toStringAsFixed(1);
  }

  String _calcCentralLineStatus(MaterialRequisition req, RequisitionLine l) {
    if (l.receivedQty >= l.reqQty && l.reqQty > 0) return 'Received';
    if (l.receivedQty > 0) return 'Partial (${_fmtQty(l.receivedQty)}/${_fmtQty(l.reqQty)})';
    final dt = DateTime.tryParse(req.date);
    if (dt != null && DateTime.now().difference(dt).inDays > 10) return 'OVER 10 DAYS';
    return 'Pending';
  }

  String _findReceivingDateForLine(MaterialRequisition req, RequisitionLine l) {
    for (int i = transactions.length - 1; i >= 0; i--) {
      final t = transactions[i];
      if (t.type == 'RECEIVE' && t.requisitionId == req.id && t.itemId == l.itemId) {
        return _fmtPrettyDate(t.date);
      }
    }
    return '';
  }

  bool _isRedStatus(String val) {
    final u = val.toUpperCase();
    return u.contains('OVER 10 DAYS') || u.contains('OUT OF STOCK') || u.contains('PENDING RETURN') || u.contains('OVERDUE') || u == 'NOT ELIGIBLE';
  }

  bool _isGreenStatus(String val) {
    final u = val.toUpperCase();
    return u == 'RECEIVED' || u == 'RETURNED' || u == 'ISSUED' || u == 'IN STOCK' || u.startsWith('RETURNED (');
  }

  Future<File> _generateProfessionalExcel({
    required Directory dir,
    required String fileName,
    required String sheetName,
    required String reportTitle,
    required String reportSubtitle,
    required List<_ExportSection> sections,
  }) async {
    final excel = xls.Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';
    excel.rename(defaultSheet, sheetName);
    final sheet = excel[sheetName];

    int maxCols = 1;
    for (var s in sections) {
      if (s.headers.length > maxCols) maxCols = s.headers.length;
    }

    for (int c = 0; c < maxCols; c++) {
      double w = 18;
      for (var s in sections) {
        if (c < s.colWidths.length && s.colWidths[c] > w) {
          w = s.colWidths[c];
        }
      }
      sheet.setColumnWidth(c, w);
    }

    final navyBg = xls.ExcelColor.fromHexString('#0B2545');
    final subBg = xls.ExcelColor.fromHexString('#EFF6FF');
    final secBg = xls.ExcelColor.fromHexString('#1E3A5F');
    final goldHex = xls.ExcelColor.fromHexString('#D97706');
    final whiteHex = xls.ExcelColor.fromHexString('#FFFFFF');
    final creamHex = xls.ExcelColor.fromHexString('#FAF8F2');
    final borderHex = xls.ExcelColor.fromHexString('#CBD5E1');
    final redHex = xls.ExcelColor.fromHexString('#B91C1C');
    final greenHex = xls.ExcelColor.fromHexString('#15803D');
    final blackHex = xls.ExcelColor.fromHexString('#0F172A');
    final fontFam = xls.getFontFamily(xls.FontFamily.Calibri);

    final bannerStyle = xls.CellStyle(
      backgroundColorHex: navyBg,
      fontColorHex: whiteHex,
      bold: true,
      fontSize: 13,
      fontFamily: fontFam,
      horizontalAlign: xls.HorizontalAlign.Center,
      verticalAlign: xls.VerticalAlign.Center,
      bottomBorder: xls.Border(borderStyle: xls.BorderStyle.Medium, borderColorHex: goldHex),
    );

    final subtitleStyle = xls.CellStyle(
      backgroundColorHex: subBg,
      fontColorHex: navyBg,
      bold: true,
      fontSize: 10,
      fontFamily: fontFam,
      horizontalAlign: xls.HorizontalAlign.Center,
      verticalAlign: xls.VerticalAlign.Center,
      bottomBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: borderHex),
    );

    final sectionTitleStyle = xls.CellStyle(
      backgroundColorHex: secBg,
      fontColorHex: whiteHex,
      bold: true,
      fontSize: 11,
      fontFamily: fontFam,
      horizontalAlign: xls.HorizontalAlign.Left,
      verticalAlign: xls.VerticalAlign.Center,
    );

    final headerStyle = xls.CellStyle(
      backgroundColorHex: navyBg,
      fontColorHex: whiteHex,
      bold: true,
      fontSize: 11,
      fontFamily: fontFam,
      horizontalAlign: xls.HorizontalAlign.Center,
      verticalAlign: xls.VerticalAlign.Center,
      textWrapping: xls.TextWrapping.WrapText,
      topBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: navyBg),
      bottomBorder: xls.Border(borderStyle: xls.BorderStyle.Medium, borderColorHex: goldHex),
      leftBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: secBg),
      rightBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: secBg),
    );

    int r = 0;

    sheet.setRowHeight(r, 28);
    for (int c = 0; c < maxCols; c++) {
      final cell = sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r));
      if (c == 0) cell.value = xls.TextCellValue(reportTitle);
      cell.cellStyle = bannerStyle;
    }
    if (maxCols > 1) {
      sheet.merge(xls.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r), xls.CellIndex.indexByColumnRow(columnIndex: maxCols - 1, rowIndex: r));
    }
    r++;

    sheet.setRowHeight(r, 22);
    for (int c = 0; c < maxCols; c++) {
      final cell = sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r));
      if (c == 0) cell.value = xls.TextCellValue(reportSubtitle);
      cell.cellStyle = subtitleStyle;
    }
    if (maxCols > 1) {
      sheet.merge(xls.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r), xls.CellIndex.indexByColumnRow(columnIndex: maxCols - 1, rowIndex: r));
    }
    r += 2;

    for (var sec in sections) {
      if (sec.title.isNotEmpty) {
        sheet.setRowHeight(r, 22);
        final lastC = sec.headers.length - 1;
        for (int c = 0; c <= lastC; c++) {
          final cell = sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r));
          if (c == 0) cell.value = xls.TextCellValue(sec.title);
          cell.cellStyle = sectionTitleStyle;
        }
        if (lastC > 0) {
          sheet.merge(xls.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r), xls.CellIndex.indexByColumnRow(columnIndex: lastC, rowIndex: r));
        }
        r++;
      }

      sheet.setRowHeight(r, 28);
      for (int c = 0; c < sec.headers.length; c++) {
        final cell = sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r));
        cell.value = xls.TextCellValue(sec.headers[c]);
        cell.cellStyle = headerStyle;
      }
      r++;

      for (int rowIdx = 0; rowIdx < sec.rows.length; rowIdx++) {
        sheet.setRowHeight(r, 22);
        final rowVals = sec.rows[rowIdx];
        final bg = (rowIdx % 2 == 0) ? whiteHex : creamHex;
        for (int c = 0; c < sec.headers.length; c++) {
          final val = c < rowVals.length ? rowVals[c] : '';
          final cell = sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r));
          cell.value = xls.TextCellValue(val);
          final isRed = _isRedStatus(val);
          final isGreen = _isGreenStatus(val);
          cell.cellStyle = xls.CellStyle(
            backgroundColorHex: bg,
            fontColorHex: isRed ? redHex : (isGreen ? greenHex : blackHex),
            bold: isRed || isGreen,
            fontSize: 10,
            fontFamily: fontFam,
            horizontalAlign: sec.leftAlignCols.contains(c) ? xls.HorizontalAlign.Left : xls.HorizontalAlign.Center,
            verticalAlign: xls.VerticalAlign.Center,
            textWrapping: xls.TextWrapping.WrapText,
            topBorder: xls.Border(borderStyle: xls.BorderStyle.Dotted, borderColorHex: borderHex),
            bottomBorder: xls.Border(borderStyle: xls.BorderStyle.Dotted, borderColorHex: borderHex),
            leftBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: borderHex),
            rightBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: borderHex),
          );
        }
        r++;
      }
      r++;
    }

    final bytes = excel.save();
    final file = File('${dir.path}/$fileName');
    if (bytes != null) {
      await file.writeAsBytes(bytes, flush: true);
    }
    return file;
  }

  Future<File> _generateProfessionalPdf({
    required Directory dir,
    required String fileName,
    required String reportTitle,
    required String reportSubtitle,
    required List<_ExportSection> sections,
  }) async {
    final pdf = pw.Document();
    final navy = PdfColor.fromHex('#0B2545');
    final gold = PdfColor.fromHex('#D97706');
    final cream = PdfColor.fromHex('#FAF8F2');
    final subBg = PdfColor.fromHex('#EFF6FF');
    final borderClr = PdfColor.fromHex('#CBD5E1');
    final redClr = PdfColor.fromHex('#B91C1C');
    final greenClr = PdfColor.fromHex('#15803D');
    final generatedAt = DateFormat('dd-MMM-yyyy hh:mm a').format(DateTime.now());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(20),
        header: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: pw.BoxDecoration(color: navy, border: pw.Border(bottom: pw.BorderSide(color: gold, width: 2.2))),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(reportTitle, style: pw.TextStyle(color: PdfColors.white, fontSize: 13, fontWeight: pw.FontWeight.bold)),
                  pw.Text('SAARI GENERAL STORE', style: pw.TextStyle(color: gold, fontSize: 10, fontWeight: pw.FontWeight.bold)),
                ],
              ),
            ),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              color: subBg,
              child: pw.Text(reportSubtitle, style: pw.TextStyle(color: navy, fontSize: 9, fontWeight: pw.FontWeight.bold)),
            ),
            pw.SizedBox(height: 8),
          ],
        ),
        footer: (ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 6),
          decoration: pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: borderClr, width: 0.6))),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('SAARI GENERAL STORE - Material & Logistics Portal | Generated: $generatedAt', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
              pw.Text('Page ${ctx.pageNumber} of ${ctx.pagesCount}', style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: navy)),
            ],
          ),
        ),
        build: (ctx) {
          final List<pw.Widget> widgets = [];
          for (var sec in sections) {
            if (sec.title.isNotEmpty) {
              widgets.add(
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  margin: const pw.EdgeInsets.only(top: 4, bottom: 2),
                  color: PdfColor.fromHex('#1E3A5F'),
                  child: pw.Text(sec.title, style: pw.TextStyle(color: PdfColors.white, fontSize: 9.5, fontWeight: pw.FontWeight.bold)),
                ),
              );
            }

            final Map<int, pw.TableColumnWidth> colWidths = {};
            for (int c = 0; c < sec.headers.length; c++) {
              final w = c < sec.colWidths.length ? sec.colWidths[c] : 14.0;
              colWidths[c] = pw.FlexColumnWidth(w);
            }

            widgets.add(
              pw.Table(
                border: pw.TableBorder.all(color: borderClr, width: 0.6),
                columnWidths: colWidths,
                children: [
                  pw.TableRow(
                    decoration: pw.BoxDecoration(color: navy),
                    children: List.generate(sec.headers.length, (c) {
                      return pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                        alignment: pw.Alignment.center,
                        child: pw.Text(sec.headers[c], textAlign: pw.TextAlign.center, style: pw.TextStyle(color: PdfColors.white, fontSize: 9, fontWeight: pw.FontWeight.bold)),
                      );
                    }),
                  ),
                  ...List.generate(sec.rows.length, (rowIdx) {
                    final rowVals = sec.rows[rowIdx];
                    final rowBg = (rowIdx % 2 == 0) ? PdfColors.white : cream;
                    return pw.TableRow(
                      decoration: pw.BoxDecoration(color: rowBg),
                      children: List.generate(sec.headers.length, (c) {
                        final val = c < rowVals.length ? rowVals[c] : '';
                        final isRed = _isRedStatus(val);
                        final isGreen = _isGreenStatus(val);
                        final isLeft = sec.leftAlignCols.contains(c);
                        return pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4.5),
                          alignment: isLeft ? pw.Alignment.centerLeft : pw.Alignment.center,
                          child: pw.Text(
                            val,
                            textAlign: isLeft ? pw.TextAlign.left : pw.TextAlign.center,
                            style: pw.TextStyle(fontSize: 8.5, color: isRed ? redClr : (isGreen ? greenClr : PdfColors.black), fontWeight: (isRed || isGreen) ? pw.FontWeight.bold : pw.FontWeight.normal),
                          ),
                        );
                      }),
                    );
                  }),
                ],
              ),
            );
            widgets.add(pw.SizedBox(height: 10));
          }
          return widgets;
        },
      ),
    );

    final bytes = await pdf.save();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  void _showExportSuccessDialog(String title, String path) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Saved at:', style: TextStyle(fontSize: 11, color: Colors.black54)),
            const SizedBox(height: 4),
            SelectableText(path, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );
  }

  Future<Directory?> _promptFolderSelection() async {
    final docsDir = await getApplicationDocumentsDirectory();
    Directory? dlDir;
    try {
      dlDir = await getDownloadsDirectory();
    } catch (_) {}
    if (dlDir == null && Platform.isAndroid) {
      final androidDl = Directory('/storage/emulated/0/Download');
      if (await androidDl.exists()) dlDir = androidDl;
    }
    String selectedPath = (dlDir ?? docsDir).path;
    final pathCtrl = TextEditingController(text: selectedPath);
    if (!mounted) return dlDir ?? docsDir;
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save File Location', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dlDir != null)
              ListTile(leading: const Icon(Icons.download, color: Colors.blue), title: const Text('Downloads Folder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), subtitle: Text(dlDir.path, style: const TextStyle(fontSize: 10)), onTap: () => Navigator.pop(ctx, dlDir!.path)),
            ListTile(leading: const Icon(Icons.folder, color: Colors.amber), title: const Text('Documents Folder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), subtitle: Text(docsDir.path, style: const TextStyle(fontSize: 10)), onTap: () => Navigator.pop(ctx, docsDir.path)),
            const Divider(),
            TextField(controller: pathCtrl, style: const TextStyle(fontSize: 11), decoration: const InputDecoration(labelText: 'Custom Folder Path', hintText: 'Enter folder path'), textInputAction: TextInputAction.done, onSubmitted: (_) => Navigator.pop(ctx, pathCtrl.text.trim())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, null), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, pathCtrl.text.trim()), child: const Text('Save Here')),
        ],
      ),
    );
    if (chosen != null && chosen.isNotEmpty) {
      final d = Directory(chosen);
      if (!await d.exists()) await d.create(recursive: true);
      return d;
    }
    return null;
  }

  // Ultra-fast lightweight security check ONLY at Login (max 2.5s timeout, never blocks offline)
  Future<void> _quickSyncSecurityOnLogin() async {
    if (_firebaseUrl.trim().isEmpty) return;
    try {
      String baseUrl = _firebaseUrl.trim();
      if (!baseUrl.startsWith('http')) baseUrl = 'https://$baseUrl';
      while (baseUrl.endsWith('/')) {
        baseUrl = baseUrl.substring(0, baseUrl.length - 1);
      }
      final branch = _cloudStoreId.trim().isEmpty ? _defaultCloudStoreId : _cloudStoreId.trim();

      final tsRes = await http
          .get(Uri.parse('$baseUrl/$branch/securityUpdatedAt.json'))
          .timeout(const Duration(milliseconds: 2200));

      if (tsRes.statusCode == 200 && tsRes.body != 'null' && tsRes.body.isNotEmpty) {
        final remoteSecTime = jsonDecode(tsRes.body)?.toString() ?? '';
        if (remoteSecTime.isNotEmpty && _isRemoteNewer(remoteSecTime, _securityUpdatedAt)) {
          final results = await Future.wait([
            http.get(Uri.parse('$baseUrl/$branch/storePassword.json')).timeout(const Duration(milliseconds: 2200)),
            http.get(Uri.parse('$baseUrl/$branch/managementPin.json')).timeout(const Duration(milliseconds: 2200)),
            http.get(Uri.parse('$baseUrl/$branch/recoveryKey.json')).timeout(const Duration(milliseconds: 2200)),
          ]);
          if (mounted) {
            setState(() {
              if (results[0].statusCode == 200 && results[0].body != 'null') {
                final v = jsonDecode(results[0].body)?.toString().trim() ?? '';
                if (v.isNotEmpty) _storePassword = v;
              }
              if (results[1].statusCode == 200 && results[1].body != 'null') {
                final v = jsonDecode(results[1].body)?.toString().trim() ?? '';
                if (v.isNotEmpty) _managementPin = v;
              }
              if (results[2].statusCode == 200 && results[2].body != 'null') {
                final v = jsonDecode(results[2].body)?.toString().trim() ?? '';
                if (v.isNotEmpty) _recoveryKey = v;
              }
              _securityUpdatedAt = remoteSecTime;
            });
            _saveData();
          }
        }
      }
    } catch (_) {
      // Offline or timeout: silently fall back to local saved password immediately
    }
  }

  Future<void> _syncWithCloud({bool silent = false}) async {
    if (_firebaseUrl.trim().isEmpty) {
      if (mounted) {
        setState(() {
          _cloudConnectionState = 'NOT_CONFIGURED';
          _lastSyncStatus = 'Cloud URL Not Configured';
        });
      }
      return;
    }
    if (_isSyncing) {
      if (!silent) _syncQueued = true;
      return;
    }

    _isSyncing = true;
    if (!silent || (_cloudConnectionState != 'ONLINE' && _cloudConnectionState != 'RECONNECTED')) {
      if (mounted) {
        setState(() {
          _cloudConnectionState = 'SYNCING';
          _lastSyncStatus = 'Syncing with Firebase...';
        });
      }
    }

    try {
      String baseUrl = _firebaseUrl.trim();
      if (!baseUrl.startsWith('http')) baseUrl = 'https://$baseUrl';
      while (baseUrl.endsWith('/')) {
        baseUrl = baseUrl.substring(0, baseUrl.length - 1);
      }
      final branch = _cloudStoreId.trim().isEmpty ? _defaultCloudStoreId : _cloudStoreId.trim();
      final syncUri = Uri.parse('$baseUrl/$branch.json');
      final res = await http.get(syncUri).timeout(const Duration(seconds: 20));

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception('HTTP ${res.statusCode}');
      }

      if (res.body != 'null' && res.body.isNotEmpty) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map) {
          deletedItemIds = {...deletedItemIds, ..._parseRemoteStringList(decoded['deletedItemIds'])}.toList();
          deletedJpIds = {...deletedJpIds, ..._parseRemoteStringList(decoded['deletedJpIds'])}.toList();
          deletedTxIds = {...deletedTxIds, ..._parseRemoteStringList(decoded['deletedTxIds'])}.toList();
          deletedReqIds = {...deletedReqIds, ..._parseRemoteStringList(decoded['deletedReqIds'])}.toList();
          deletedJpReqIds = {...deletedJpReqIds, ..._parseRemoteStringList(decoded['deletedJpReqIds'])}.toList();

          final remoteDelPpeEmp = _parseRemoteStringList(decoded['deletedPpeEmployeeIds']);
          final localActivePpeEmp = ppeEmployees.map((e) => e.id).toSet();
          deletedPpeEmployeeIds = {...deletedPpeEmployeeIds, ...remoteDelPpeEmp}.where((id) => !localActivePpeEmp.contains(id)).toList();

          final remoteDelPpeReq = _parseRemoteStringList(decoded['deletedPpeRequestIds']);
          final localActivePpeReq = ppeRequests.map((r) => r.id).toSet();
          deletedPpeRequestIds = {...deletedPpeRequestIds, ...remoteDelPpeReq}.where((id) => !localActivePpeReq.contains(id)).toList();

          final remoteDelDesig = _parseRemoteStringList(decoded['deletedPpeDesignations']);
          deletedPpeDesignations = {...deletedPpeDesignations, ...remoteDelDesig}.where((d) => !ppeDesignations.contains(d)).toList();

          final localCat = {for (var i in catalog) i.id: i}..removeWhere((id, _) => deletedItemIds.contains(id));
          for (var r in _parseRemoteList(decoded['catalog'])) {
            final item = CatalogItem.fromMap(r);
            if (!deletedItemIds.contains(item.id)) {
              if (!localCat.containsKey(item.id) || _isRemoteNewer(item.updatedAt, localCat[item.id]!.updatedAt)) {
                localCat[item.id] = item;
              }
            }
          }

          final localJp = {for (var j in jpList) j.id: j}..removeWhere((id, _) => deletedJpIds.contains(id));
          for (var r in _parseRemoteList(decoded['jpList'])) {
            final jp = JpProfile.fromMap(r);
            if (!deletedJpIds.contains(jp.id)) {
              if (!localJp.containsKey(jp.id) || _isRemoteNewer(jp.updatedAt, localJp[jp.id]!.updatedAt)) {
                localJp[jp.id] = jp;
              }
            }
          }

          final localTx = {for (var t in transactions) t.id: t}..removeWhere((id, _) => deletedTxIds.contains(id));
          for (var r in _parseRemoteList(decoded['transactions'])) {
            final tx = StoreTx.fromMap(r);
            if (!deletedTxIds.contains(tx.id)) {
              if (!localTx.containsKey(tx.id) || _isRemoteNewer(tx.updatedAt, localTx[tx.id]!.updatedAt)) {
                localTx[tx.id] = tx;
              }
            }
          }

          final localReq = {for (var q in requisitions) q.id: q}..removeWhere((id, _) => deletedReqIds.contains(id));
          for (var r in _parseRemoteList(decoded['requisitions'])) {
            final req = MaterialRequisition.fromMap(r);
            if (!deletedReqIds.contains(req.id)) {
              if (!localReq.containsKey(req.id) || _isRemoteNewer(req.updatedAt, localReq[req.id]!.updatedAt)) {
                localReq[req.id] = req;
              }
            }
          }

          final localJpReq = {for (var q in jpRequisitions) q.id: q}..removeWhere((id, _) => deletedJpReqIds.contains(id));
          bool hasEditedOrNew = false;
          for (var r in _parseRemoteList(decoded['jpRequisitions'])) {
            final jReq = JpRequisition.fromMap(r);
            if (!deletedJpReqIds.contains(jReq.id)) {
              if (!localJpReq.containsKey(jReq.id)) {
                hasEditedOrNew = true;
                localJpReq[jReq.id] = jReq;
              } else if (_isRemoteNewer(jReq.updatedAt, localJpReq[jReq.id]!.updatedAt)) {
                if (jReq.isEdited && jReq.lastEditedAt != localJpReq[jReq.id]!.lastEditedAt) {
                  hasEditedOrNew = true;
                }
                localJpReq[jReq.id] = jReq;
              }
            }
          }

          final localPpeEmp = {for (var e in ppeEmployees) e.id: e}..removeWhere((id, _) => deletedPpeEmployeeIds.contains(id));
          for (var r in _parseRemoteList(decoded['ppeEmployees'])) {
            final emp = PpeEmployee.fromMap(r);
            if (!deletedPpeEmployeeIds.contains(emp.id)) {
              if (!localPpeEmp.containsKey(emp.id) || _isRemoteNewer(emp.updatedAt, localPpeEmp[emp.id]!.updatedAt)) {
                localPpeEmp[emp.id] = emp;
              }
            }
          }

          final localPpeReq = {for (var p in ppeRequests) p.id: p}..removeWhere((id, _) => deletedPpeRequestIds.contains(id));
          bool hasNewPpe = false;
          for (var r in _parseRemoteList(decoded['ppeRequests'])) {
            final pr = PpeRequest.fromMap(r);
            if (!deletedPpeRequestIds.contains(pr.id)) {
              if (!localPpeReq.containsKey(pr.id)) {
                if (pr.requestedByRole == 'JP') hasNewPpe = true;
                localPpeReq[pr.id] = pr;
              } else if (_isRemoteNewer(pr.updatedAt, localPpeReq[pr.id]!.updatedAt)) {
                localPpeReq[pr.id] = pr;
              }
            }
          }

          final combinedDesigs = {...ppeDesignations, ..._parseRemoteStringList(decoded['ppeDesignations'])}.toList();
          combinedDesigs.removeWhere((d) => deletedPpeDesignations.contains(d));
          final combinedNoLong = {...noLongShoesDesignations, ..._parseRemoteStringList(decoded['noLongShoesDesignations'])}.toList();

          if ((hasEditedOrNew || hasNewPpe) && _activeRole == 'STORE' && mounted) {
            SystemSound.play(SystemSoundType.alert);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: const Color(0xFFF25F22),
                content: Text(hasNewPpe ? 'Alert: New PPE / Coverall Request received from JP!' : 'Alert: A JP Requisition has been submitted or updated!'),
              ),
            );
          }

          if (mounted) {
            setState(() {
              catalog = localCat.values.toList();
              jpList = localJp.values.toList();
              transactions = localTx.values.toList();
              requisitions = localReq.values.toList();
              jpRequisitions = localJpReq.values.toList();
              ppeEmployees = localPpeEmp.values.toList();
              ppeRequests = localPpeReq.values.toList();
              ppeDesignations = combinedDesigs;
              noLongShoesDesignations = combinedNoLong;

              final remoteSecTime = decoded['securityUpdatedAt']?.toString() ?? '';
              if (remoteSecTime.isNotEmpty && _isRemoteNewer(remoteSecTime, _securityUpdatedAt)) {
                if (decoded['storePassword'] != null && decoded['storePassword'].toString().trim().isNotEmpty) {
                  _storePassword = decoded['storePassword'].toString().trim();
                }
                if (decoded['managementPin'] != null && decoded['managementPin'].toString().trim().isNotEmpty) {
                  _managementPin = decoded['managementPin'].toString().trim();
                }
                if (decoded['recoveryKey'] != null && decoded['recoveryKey'].toString().trim().isNotEmpty) {
                  _recoveryKey = decoded['recoveryKey'].toString().trim();
                }
                _securityUpdatedAt = remoteSecTime;
              }

              if (_activeRole == 'JP' && _rememberedJpUsername.trim().isNotEmpty) {
                final match = jpList.where((j) => j.username.trim().toLowerCase() == _rememberedJpUsername.trim().toLowerCase());
                if (match.isNotEmpty) {
                  _loggedJpName = match.first.name;
                  _rememberedJpName = match.first.name;
                } else if (jpList.isNotEmpty) {
                  _activeRole = 'NONE';
                  _loggedJpName = '';
                  _rememberedJpName = '';
                  _rememberedJpUsername = '';
                }
              }
            });
          }
        }
      }

      final putRes = await http
          .put(
            syncUri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'updatedAt': DateTime.now().toIso8601String(),
              'catalog': catalog.map((x) => x.toMap()).toList(),
              'jpList': jpList.map((x) => x.toMap()).toList(),
              'transactions': transactions.map((x) => x.toMap()).toList(),
              'requisitions': requisitions.map((x) => x.toMap()).toList(),
              'jpRequisitions': jpRequisitions.map((x) => x.toMap()).toList(),
              'deletedItemIds': deletedItemIds,
              'deletedJpIds': deletedJpIds,
              'deletedTxIds': deletedTxIds,
              'deletedReqIds': deletedReqIds,
              'deletedJpReqIds': deletedJpReqIds,
              'ppeEmployees': ppeEmployees.map((x) => x.toMap()).toList(),
              'ppeRequests': ppeRequests.map((x) => x.toMap()).toList(),
              'ppeDesignations': ppeDesignations,
              'noLongShoesDesignations': noLongShoesDesignations,
              'deletedPpeEmployeeIds': deletedPpeEmployeeIds,
              'deletedPpeRequestIds': deletedPpeRequestIds,
              'deletedPpeDesignations': deletedPpeDesignations,
              if (_securityUpdatedAt.isNotEmpty) 'storePassword': _storePassword,
              if (_securityUpdatedAt.isNotEmpty) 'managementPin': _managementPin,
              if (_securityUpdatedAt.isNotEmpty) 'recoveryKey': _recoveryKey,
              if (_securityUpdatedAt.isNotEmpty) 'securityUpdatedAt': _securityUpdatedAt,
            }),
          )
          .timeout(const Duration(seconds: 20));

      if (putRes.statusCode < 200 || putRes.statusCode >= 300) {
        throw Exception('Upload failed (HTTP ${putRes.statusCode})');
      }

      await _saveData();
      _consecutiveFailures = 0;
      final nowFmt = DateFormat('hh:mm a').format(DateTime.now());
      final wasDown = _wasOffline;
      _wasOffline = false;
      if (mounted) {
        setState(() {
          _lastSyncError = '';
          _lastSyncTime = nowFmt;
          _cloudConnectionState = wasDown ? 'RECONNECTED' : 'ONLINE';
          _lastSyncStatus = wasDown ? 'Reconnected • Ready ($nowFmt)' : 'Online • Connected ($nowFmt)';
        });
        if (!silent || wasDown) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green.shade700,
              duration: const Duration(seconds: 2),
              content: Text(wasDown ? 'Reconnected to Firebase! App is Online & Ready.' : 'Firebase Online! Synced at $nowFmt.'),
            ),
          );
        }
      }
    } catch (e) {
      _consecutiveFailures++;
      if (!silent || _consecutiveFailures >= 2 || _cloudConnectionState == 'SYNCING') {
        _wasOffline = true;
        if (mounted) {
          setState(() {
            _cloudConnectionState = 'OFFLINE';
            _lastSyncError = e.toString();
            _lastSyncStatus = 'Offline / No Internet';
          });
          if (!silent) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(backgroundColor: Colors.red.shade700, content: const Text('Offline: Cannot reach Firebase. Check internet connection.')),
            );
          }
        }
      }
    } finally {
      _isSyncing = false;
      if (_syncQueued) {
        _syncQueued = false;
        _syncWithCloud(silent: true);
      }
      if (mounted) setState(() {});
    }
  }

  Widget _buildCloudStatusBadge({bool darkBg = true}) {
    Color dotColor;
    String label;
    if (_cloudConnectionState == 'ONLINE') {
      dotColor = Colors.greenAccent.shade400;
      label = _lastSyncTime.isNotEmpty ? 'Online ($_lastSyncTime)' : 'Online';
    } else if (_cloudConnectionState == 'RECONNECTED') {
      dotColor = Colors.lightGreenAccent;
      label = 'Reconnected ($_lastSyncTime)';
    } else if (_cloudConnectionState == 'SYNCING') {
      dotColor = Colors.amber;
      label = 'Connecting...';
    } else if (_cloudConnectionState == 'OFFLINE') {
      dotColor = Colors.redAccent;
      label = 'Offline';
    } else {
      dotColor = Colors.grey.shade400;
      label = 'Local Only';
    }

    return InkWell(
      onTap: () {
        if (_firebaseUrl.trim().isEmpty) {
          _openCloudSetupDialog();
        } else {
          _syncWithCloud(silent: false);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: darkBg ? Colors.white.withOpacity(0.14) : Colors.black.withOpacity(0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: dotColor.withOpacity(0.8), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: darkBg ? Colors.white : Colors.black87, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildGatewayScreen() {
    return Scaffold(
      backgroundColor: const Color(0xFF0B2545),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)]),
                child: const Icon(Icons.storefront, size: 48, color: Color(0xFF0B2545)),
              ),
              const SizedBox(height: 16),
              const Text('SAARI GENERAL STORE', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
              const Text('MATERIAL & LOGISTICS PORTAL', style: TextStyle(color: Color(0xFFF25F22), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 12),
              _buildCloudStatusBadge(darkBg: true),
              const SizedBox(height: 24),
              _buildRoleCard(
                title: 'Store Keeper Admin',
                subtitle: 'Full store inventory, dispatch, PPE & accounts',
                icon: Icons.admin_panel_settings,
                color: Colors.blueAccent,
                onTap: () async {
                  if (await _authenticateStoreKeeper(isLogin: true)) {
                    setState(() {
                      _activeRole = 'STORE';
                      _navIndex = 0;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              _buildRoleCard(
                title: 'JP / Site Operator',
                subtitle: 'Create site & PPE requisitions & view issued material',
                icon: Icons.engineering,
                color: const Color(0xFFF25F22),
                onTap: _openJpLoginDialog,
              ),
              const SizedBox(height: 12),
              _buildRoleCard(
                title: 'Management Audit',
                subtitle: 'View requisitions vs issued material report',
                icon: Icons.assessment,
                color: Colors.teal,
                onTap: _openManagementLoginDialog,
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white70, side: const BorderSide(color: Colors.white24)),
                icon: const Icon(Icons.cloud_sync, size: 16),
                label: const Text('Cloud Server Setup', style: TextStyle(fontSize: 12)),
                onPressed: _openCloudSetupDialog,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Container(
      width: 420,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 6, offset: const Offset(0, 3))]),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(backgroundColor: color.withOpacity(0.12), radius: 24, child: Icon(icon, color: color, size: 26)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0B2545))),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.black38),
      ),
    );
  }

  // Instant inside app; fast 2s max security check ONLY on Login
  Future<bool> _authenticateStoreKeeper({bool isLogin = false}) async {
    if (isLogin) {
      unawaited(_quickSyncSecurityOnLogin());
    }
    if (!mounted) return false;
    final pinCtrl = TextEditingController();
    String err = '';
    final res = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          void submit() {
            if (pinCtrl.text.trim() == _storePassword.trim()) {
              Navigator.pop(ctx, true);
            } else {
              setDState(() => err = 'Incorrect Password!');
            }
          }

          return AlertDialog(
            title: const Text('Store Keeper Password', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                TextField(
                  controller: pinCtrl,
                  autofocus: true,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => submit(),
                  decoration: InputDecoration(labelText: 'Password', hintText: 'Enter password and press Enter', errorText: err.isNotEmpty ? err : null),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () async {
                    final resetOk = await _openResetStorePasswordDialog();
                    if (resetOk && ctx.mounted) Navigator.pop(ctx, true);
                  },
                  child: const Text('Forgot Password?', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              ElevatedButton(onPressed: submit, child: const Text('Login')),
            ],
          );
        },
      ),
    );
    return res ?? false;
  }

  Future<bool> _openResetStorePasswordDialog() async {
    final verifyCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    String err = '';
    final res = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          void submitReset() {
            final v = verifyCtrl.text.trim();
            final np = newPassCtrl.text.trim();
            if (v != _managementPin.trim() && v != _recoveryKey.trim()) {
              setDState(() => err = 'Invalid Management PIN or Recovery Key!');
              return;
            }
            if (np.isEmpty) {
              setDState(() => err = 'Please enter a new password.');
              return;
            }
            setState(() {
              _storePassword = np;
              _securityUpdatedAt = DateTime.now().toIso8601String();
            });
            _saveData();
            _syncWithCloud(silent: true);
            Navigator.pop(ctx, true);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.green, content: Text('Store Keeper Password reset & synced to Cloud!')));
          }

          return AlertDialog(
            title: const Text('Reset Store Keeper Password', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Verify using your Management PIN or Master Recovery Key to set a new Store Keeper password.', style: TextStyle(fontSize: 11, color: Colors.black54)),
                const SizedBox(height: 10),
                TextField(controller: verifyCtrl, autofocus: true, obscureText: true, textInputAction: TextInputAction.next, onSubmitted: (_) => FocusScope.of(context).nextFocus(), decoration: const InputDecoration(labelText: 'Management PIN or Master Recovery Key', hintText: 'Enter Management PIN or Recovery Key')),
                const SizedBox(height: 8),
                TextField(controller: newPassCtrl, obscureText: true, textInputAction: TextInputAction.done, onSubmitted: (_) => submitReset(), decoration: InputDecoration(labelText: 'New Store Keeper Password', hintText: 'Enter new password', errorText: err.isNotEmpty ? err : null)),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              ElevatedButton(onPressed: submitReset, child: const Text('Reset & Login')),
            ],
          );
        },
      ),
    );
    return res ?? false;
  }

  void _openJpLoginDialog() {
    if (_firebaseUrl.trim().isNotEmpty && !_isSyncing) _syncWithCloud(silent: true);
    final userCtrl = TextEditingController(), passCtrl = TextEditingController();
    String err = '';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          void submit() {
            final u = userCtrl.text.trim().toLowerCase();
            final p = passCtrl.text.trim();
            if (u.isEmpty || p.isEmpty) {
              setDState(() => err = 'Please enter both Username and Password.');
              return;
            }
            final match = jpList.where((j) => j.username.trim().toLowerCase() == u && j.password.trim() == p);
            if (match.isNotEmpty) {
              setState(() {
                _activeRole = 'JP';
                _loggedJpName = match.first.name;
                _rememberedJpName = match.first.name;
                _rememberedJpUsername = match.first.username;
                _navIndex = 0;
              });
              _saveData();
              Navigator.pop(ctx);
            } else {
              setDState(() => err = 'Invalid Username or Password!');
            }
          }

          return AlertDialog(
            title: const Text('JP Site Operator Login', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: userCtrl, autofocus: true, textInputAction: TextInputAction.next, onSubmitted: (_) => FocusScope.of(context).nextFocus(), decoration: const InputDecoration(labelText: 'Username', hintText: 'Enter JP username')),
                const SizedBox(height: 8),
                TextField(controller: passCtrl, obscureText: true, textInputAction: TextInputAction.done, onSubmitted: (_) => submit(), decoration: InputDecoration(labelText: 'Password', hintText: 'Enter password and press Enter', errorText: err.isNotEmpty ? err : null)),
                const SizedBox(height: 6),
                const Text('Note: Login will stay remembered on this device until you tap Logout.', style: TextStyle(fontSize: 10, color: Colors.black54)),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(onPressed: submit, child: const Text('Login')),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openManagementLoginDialog() async {
    unawaited(_quickSyncSecurityOnLogin());
    if (!mounted) return;
    final pinCtrl = TextEditingController();
    String err = '';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          void submit() {
            if (pinCtrl.text.trim() == _managementPin.trim()) {
              setState(() {
                _activeRole = 'MANAGEMENT';
                _navIndex = 0;
              });
              Navigator.pop(ctx);
            } else {
              setDState(() => err = 'Incorrect Management PIN!');
            }
          }

          return AlertDialog(
            title: const Text('Management PIN Access', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            content: TextField(
              controller: pinCtrl,
              autofocus: true,
              obscureText: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => submit(),
              decoration: InputDecoration(labelText: 'Management PIN', hintText: 'Enter PIN and press Enter', errorText: err.isNotEmpty ? err : null),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(onPressed: submit, child: const Text('Authorize')),
            ],
          );
        },
      ),
    );
  }

  void _openCloudSetupDialog() {
    final urlCtrl = TextEditingController(text: _firebaseUrl);
    final keyCtrl = TextEditingController(text: _cloudStoreId);
    showDialog(
      context: context,
      builder: (ctx) {
        void submit() {
          setState(() {
            _firebaseUrl = urlCtrl.text.trim();
            _cloudStoreId = keyCtrl.text.trim().isEmpty ? _defaultCloudStoreId : keyCtrl.text.trim();
            _settingsUrlCtrl.text = _firebaseUrl;
            _settingsKeyCtrl.text = _cloudStoreId;
          });
          _saveData();
          _syncWithCloud(silent: false);
          Navigator.pop(ctx);
        }

        return AlertDialog(
          title: const Text('Firebase Cloud Configuration', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [const Text('Status: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), _buildCloudStatusBadge(darkBg: false)]),
              const SizedBox(height: 10),
              TextField(controller: urlCtrl, autofocus: true, textInputAction: TextInputAction.next, onSubmitted: (_) => FocusScope.of(ctx).nextFocus(), decoration: const InputDecoration(labelText: 'Firebase Database URL', hintText: 'https://saari-store-default-rtdb.firebaseio.com')),
              const SizedBox(height: 8),
              TextField(controller: keyCtrl, textInputAction: TextInputAction.done, onSubmitted: (_) => submit(), decoration: const InputDecoration(labelText: 'Store Branch Key', hintText: 'saari_general_store')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(onPressed: submit, child: const Text('Connect & Sync')),
          ],
        );
      },
    );
  }

// =====================================================================
// PPE / COVERALL & SHOES HELPER ENGINE (FUZZY SEARCH, ITEM TIMER, EXCEL)
// =====================================================================

  bool _isLabourDesignation(String desig) {
    final u = desig.trim().toUpperCase();
    if (noLongShoesDesignations.any((d) => d.trim().toUpperCase() == u)) return true;
    return u.contains('LABOUR') || u.contains('LABOR') || u.contains('LAOUBER');
  }

  int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    List<int> prev = List.generate(b.length + 1, (i) => i);
    for (int i = 0; i < a.length; i++) {
      List<int> curr = List.filled(b.length + 1, 0);
      curr[0] = i + 1;
      for (int j = 0; j < b.length; j++) {
        int cost = a[i] == b[j] ? 0 : 1;
        curr[j + 1] = math.min(math.min(curr[j] + 1, prev[j + 1] + 1), prev[j] + cost);
      }
      prev = curr;
    }
    return prev[b.length];
  }

  String _phoneticNorm(String s) {
    return s
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .replaceAll(RegExp(r'(.)\1+'), r'$1')
        .replaceAll('ph', 'f')
        .replaceAll('ee', 'i')
        .replaceAll('oo', 'u')
        .trim();
  }

  List<PpeEmployee> _searchPpeEmployees(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      final list = List<PpeEmployee>.from(ppeEmployees);
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    }

    final qWords = q.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final qPhon = _phoneticNorm(q);
    final List<MapEntry<PpeEmployee, double>> scored = [];

    for (var emp in ppeEmployees) {
      final nameLower = emp.name.toLowerCase();
      final desigLower = emp.designation.toLowerCase();
      final namePhon = _phoneticNorm(emp.name);
      final nameWords = nameLower.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

      double score = 0.0;
      if (nameLower == q) {
        score = 100.0;
      } else if (nameLower.startsWith(q)) {
        score = 92.0;
      } else if (nameLower.contains(q)) {
        score = 84.0;
      } else if (qPhon.isNotEmpty && namePhon.contains(qPhon)) {
        score = 78.0;
      } else if (qWords.isNotEmpty && qWords.every((qw) => nameLower.contains(qw) || desigLower.contains(qw))) {
        score = 75.0;
      } else {
        double bestWordMatch = 0.0;
        for (var qw in qWords) {
          final qwPhon = _phoneticNorm(qw);
          for (var nw in nameWords) {
            if (nw.startsWith(qw)) {
              bestWordMatch = math.max(bestWordMatch, 70.0);
            } else {
              final dist = _levenshtein(qw, nw);
              final distPhon = _levenshtein(qwPhon, _phoneticNorm(nw));
              final minD = math.min(dist, distPhon);
              final maxLen = math.max(qw.length, nw.length);
              if (maxLen > 0) {
                final sim = 1.0 - (minD / maxLen);
                if (sim >= 0.45 || minD <= 2) {
                  bestWordMatch = math.max(bestWordMatch, sim * 68.0);
                }
              }
            }
          }
        }
        final fullDist = _levenshtein(qPhon, namePhon);
        final fullMax = math.max(qPhon.length, namePhon.length);
        if (fullMax > 0) {
          final fullSim = 1.0 - (fullDist / fullMax);
          if (fullSim >= 0.45) {
            bestWordMatch = math.max(bestWordMatch, fullSim * 65.0);
          }
        }
        score = bestWordMatch;
      }

      if (score > 25.0) {
        scored.add(MapEntry(emp, score));
      }
    }

    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.map((e) => e.key).toList();
  }

  String _formatDurationSince(String dateStr) {
    final dt = DateTime.tryParse(dateStr.trim());
    if (dt == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(dt.year, dt.month, dt.day);
    if (start.isAfter(today)) return '0 Days';

    int months = (today.year - start.year) * 12 + (today.month - start.month);
    DateTime shifted = DateTime(start.year, start.month + months, start.day);
    if (shifted.isAfter(today)) {
      months--;
      shifted = DateTime(start.year, start.month + months, start.day);
    }
    int days = today.difference(shifted).inDays;

    if (months <= 0 && days <= 0) return 'Today';
    final List<String> parts = [];
    if (months > 0) parts.add('$months ${months == 1 ? "Month" : "Months"}');
    if (days > 0) parts.add('$days ${days == 1 ? "Day" : "Days"}');
    return '${parts.join(" ")} ago';
  }

  // Strictly counts ONLY items whose individual status is 'Collected'
  List<String> _getEmployeeLastCollectionHistory(String employeeId, {String? excludeRequestId}) {
    final list = ppeRequests.where((r) {
      if (r.employeeId != employeeId) return false;
      if (excludeRequestId != null && r.id == excludeRequestId) return false;
      return r.requestedItemKeys().any((k) => r.statusForKey(k) == 'Collected');
    }).toList();

    if (list.isEmpty) return [];

    list.sort((a, b) {
      final da = a.collectedAt.isNotEmpty ? a.collectedAt : a.receivingDate;
      final db = b.collectedAt.isNotEmpty ? b.collectedAt : b.receivingDate;
      return db.compareTo(da);
    });

    final Map<String, String> itemLatest = {};
    final Map<String, String> itemLatestDate = {};

    for (var r in list) {
      for (var k in r.requestedItemKeys()) {
        if (r.statusForKey(k) != 'Collected') continue;
        final cDate = (r.itemCollectedDates[k]?.isNotEmpty == true)
            ? r.itemCollectedDates[k]!
            : (r.collectedAt.isNotEmpty ? r.collectedAt : r.receivingDate);
        if (cDate.isEmpty) continue;

        String label;
        switch (k) {
          case 'coverall':
            label = 'Coverall (${r.coverallSize})';
            break;
          case 'shoes':
            label = 'Shoes (${r.shoesSize}${r.isLongShoes ? " Long" : ""})';
            break;
          case 'helmet':
            label = 'Safety Helmet';
            break;
          case 'goggles':
            label = 'Safety Goggles';
            break;
          case 'monitor':
            label = 'H2S Monitor';
            break;
          case 'eeba':
            label = 'EEBA';
            break;
          default:
            label = k;
        }

        final groupKey = k;
        if (!itemLatestDate.containsKey(groupKey) || cDate.compareTo(itemLatestDate[groupKey]!) > 0) {
          itemLatestDate[groupKey] = cDate;
          itemLatest[groupKey] = '$label: ${_fmtPrettyDate(cDate)} (${_formatDurationSince(cDate)})';
        }
      }
    }

    return itemLatest.values.toList();
  }

  void _recomputePpeRequestOverallStatus(PpeRequest req) {
    final keys = req.requestedItemKeys();
    if (keys.isEmpty) return;

    final statuses = keys.map((k) => req.statusForKey(k)).toList();
    final allNotEligible = statuses.every((s) => s == 'Not Eligible');
    final anyCollected = statuses.any((s) => s == 'Collected');
    final anyApproved = statuses.any((s) => s == 'Approved');
    final anyPending = statuses.any((s) => s == 'Pending');

    if (allNotEligible) {
      req.status = 'Not Eligible';
      req.receivingDate = '';
      req.collectedAt = '';
    } else if (anyCollected && !anyPending && !anyApproved) {
      req.status = 'Collected';
      String latestDate = '';
      for (var k in keys) {
        if (req.statusForKey(k) == 'Collected') {
          final d = req.itemCollectedDates[k] ?? '';
          if (d.compareTo(latestDate) > 0) latestDate = d;
        }
      }
      if (latestDate.isNotEmpty) {
        req.collectedAt = latestDate;
        req.receivingDate = latestDate;
      }
    } else if (anyCollected && (anyPending || anyApproved)) {
      req.status = 'Partial';
      String latestDate = '';
      for (var k in keys) {
        if (req.statusForKey(k) == 'Collected') {
          final d = req.itemCollectedDates[k] ?? '';
          if (d.compareTo(latestDate) > 0) latestDate = d;
        }
      }
      if (latestDate.isNotEmpty) {
        req.collectedAt = latestDate;
        req.receivingDate = latestDate;
      }
    } else if (anyApproved) {
      req.status = 'Approved';
      req.collectedAt = '';
    } else {
      req.status = 'Pending';
      req.receivingDate = '';
      req.collectedAt = '';
    }
  }

  String _formatPpeItemsLine(PpeRequest r) {
    final List<String> items = [];
    if (r.helmetQty > 0) items.add('Helmet: ${_fmtQty(r.helmetQty)}');
    if (r.coverallQty > 0) items.add('Coverall: ${_fmtQty(r.coverallQty)} (${r.coverallSize})');
    if (r.shoesQty > 0) items.add('Shoes: ${_fmtQty(r.shoesQty)} (${r.shoesSize}${r.isLongShoes ? " LONG" : ""})');
    if (r.gogglesQty > 0) items.add('Goggles: ${_fmtQty(r.gogglesQty)}');
    if (r.eebaQty > 0) items.add('EEBA: ${_fmtQty(r.eebaQty)}');
    if (r.monitorQty > 0) items.add('Monitor: ${_fmtQty(r.monitorQty)}');
    return items.join('  |  ');
  }

  Color _ppeStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.blue.shade700;
      case 'Not Eligible':
        return Colors.red.shade700;
      case 'Collected':
        return Colors.green.shade700;
      case 'Partial':
        return Colors.purple.shade700;
      default:
        return Colors.orange.shade800;
    }
  }

  Future<void> _exportPpeExcelSheet(List<PpeRequest> list) async {
    if (list.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No PPE requests found in selected date range!')));
      return;
    }
    final dir = await _promptFolderSelection();
    if (dir == null) return;

    final excel = xls.Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';
    excel.rename(defaultSheet, 'PPE Request');
    final sheet = excel['PPE Request'];

    final bool hasGoggles = list.any((r) => r.gogglesQty > 0);
    final List<String> partialNotes = [];
    for (var r in list) {
      final notEligItems = r.requestedItemKeys().where((k) => r.statusForKey(k) == 'Not Eligible').toList();
      if (notEligItems.isNotEmpty && r.status != 'Not Eligible') {
        partialNotes.add(r.id);
      }
    }
    final bool hasRemarks = list.any((r) => r.remarks.trim().isNotEmpty) || partialNotes.isNotEmpty;

    final List<String> headers = [
      'SRL. NO.',
      'REQUESTING DATE',
      'EMPLOYEE NAME',
      'DESIGNATION',
      'SAFETY HELMET',
      'COVERALL',
      'COVERALL SIZE',
      'SAFETY SHOES',
      'SHOES SIZE',
      if (hasGoggles) 'SAFETY GOGGLES',
      'EEBA',
      'MONITOR',
      'RECEIVING DATE',
      'SIGNATURE',
      if (hasRemarks) 'REMARKS',
    ];

    final List<double> colWidths = [
      9,
      16,
      36,
      20,
      15,
      11,
      15,
      14,
      18,
      if (hasGoggles) 15,
      10,
      11,
      16,
      18,
      if (hasRemarks) 30,
    ];

    for (int c = 0; c < colWidths.length; c++) {
      sheet.setColumnWidth(c, colWidths[c]);
    }

    final fontFam = xls.getFontFamily(xls.FontFamily.Calibri);
    final darkHeaderBg = xls.ExcelColor.fromHexString('#1F2937');
    final goldText = xls.ExcelColor.fromHexString('#FDE047');
    final recHeaderBg = xls.ExcelColor.fromHexString('#1E3A8A');
    final recHeaderText = xls.ExcelColor.fromHexString('#DBEAFE');
    final creamBg = xls.ExcelColor.fromHexString('#FFF2CC');
    final borderHex = xls.ExcelColor.fromHexString('#475569');
    final blackText = xls.ExcelColor.fromHexString('#000000');
    final redBg = xls.ExcelColor.fromHexString('#DC2626');
    final softRedBg = xls.ExcelColor.fromHexString('#FCA5A5');
    final whiteText = xls.ExcelColor.fromHexString('#FFFFFF');
    final collectedBg = xls.ExcelColor.fromHexString('#DCE6F1');
    final approvedBg = xls.ExcelColor.fromHexString('#E2EFDA');
    final greenText = xls.ExcelColor.fromHexString('#15803D');

    final int recColIdx = headers.indexOf('RECEIVING DATE');
    final int helmetColIdx = headers.indexOf('SAFETY HELMET');
    final int coverallColIdx = headers.indexOf('COVERALL');
    final int coverallSizeColIdx = headers.indexOf('COVERALL SIZE');
    final int shoesColIdx = headers.indexOf('SAFETY SHOES');
    final int shoesSizeColIdx = headers.indexOf('SHOES SIZE');
    final int gogglesColIdx = hasGoggles ? headers.indexOf('SAFETY GOGGLES') : -1;
    final int eebaColIdx = headers.indexOf('EEBA');
    final int monitorColIdx = headers.indexOf('MONITOR');

    sheet.setRowHeight(0, 30);
    for (int c = 0; c < headers.length; c++) {
      final cell = sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0));
      cell.value = xls.TextCellValue(headers[c]);
      final isRecCol = (c == recColIdx);
      cell.cellStyle = xls.CellStyle(
        backgroundColorHex: isRecCol ? recHeaderBg : darkHeaderBg,
        fontColorHex: isRecCol ? recHeaderText : goldText,
        bold: true,
        fontSize: 10,
        fontFamily: fontFam,
        horizontalAlign: xls.HorizontalAlign.Center,
        verticalAlign: xls.VerticalAlign.Center,
        textWrapping: xls.TextWrapping.WrapText,
        topBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: borderHex),
        bottomBorder: xls.Border(borderStyle: xls.BorderStyle.Medium, borderColorHex: borderHex),
        leftBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: borderHex),
        rightBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: borderHex),
      );
    }

    final exportRows = List<PpeRequest>.from(list);
    for (int i = 0; i < exportRows.length; i++) {
      final req = exportRows[i];
      final rIdx = i + 1;
      sheet.setRowHeight(rIdx, 22);

      final String shoesSizeStr = req.shoesQty > 0
          ? '${req.shoesSize}${req.isLongShoes ? " LONG SHOES" : ""}'
          : '';

      String recCellVal = '';
      if (req.status == 'Not Eligible') {
        recCellVal = 'NOT ELIGIBLE';
      } else if (req.status == 'Collected' || req.status == 'Partial') {
        final d = req.receivingDate.isNotEmpty ? req.receivingDate : req.collectedAt;
        recCellVal = d.isNotEmpty ? _fmtPrettyDate(d) : 'COLLECTED';
      } else if (req.status == 'Approved') {
        recCellVal = req.receivingDate.isNotEmpty ? _fmtPrettyDate(req.receivingDate) : 'APPROVED';
      }

      final List<String> rowRemarkParts = [];
      if (req.remarks.trim().isNotEmpty) rowRemarkParts.add(req.remarks.trim().toUpperCase());
      if (req.status != 'Not Eligible') {
        final notEligList = req.requestedItemKeys().where((k) => req.statusForKey(k) == 'Not Eligible').map((k) => k.toUpperCase()).toList();
        if (notEligList.isNotEmpty) {
          rowRemarkParts.add('${notEligList.join(", ")}: NOT ELIGIBLE');
        }
      }

      final List<String> vals = [
        '${i + 1}',
        _fmtPrettyDate(req.requestDate),
        req.employeeName.toUpperCase(),
        req.designation.toUpperCase(),
        req.helmetQty > 0 ? _fmtQty(req.helmetQty) : '',
        req.coverallQty > 0 ? _fmtQty(req.coverallQty) : '',
        req.coverallQty > 0 ? req.coverallSize : '',
        req.shoesQty > 0 ? _fmtQty(req.shoesQty) : '',
        shoesSizeStr,
        if (hasGoggles) (req.gogglesQty > 0 ? _fmtQty(req.gogglesQty) : ''),
        req.eebaQty > 0 ? _fmtQty(req.eebaQty) : '',
        req.monitorQty > 0 ? _fmtQty(req.monitorQty) : '',
        recCellVal,
        '',
        if (hasRemarks) rowRemarkParts.join(' | '),
      ];

      for (int c = 0; c < headers.length; c++) {
        final cell = sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: rIdx));
        cell.value = xls.TextCellValue(vals[c]);

        xls.ExcelColor cellBg = creamBg;
        xls.ExcelColor cellFg = blackText;
        bool isBold = false;

        if (c == recColIdx) {
          if (req.status == 'Not Eligible') {
            cellBg = redBg;
            cellFg = whiteText;
            isBold = true;
          } else if (req.status == 'Collected' || req.status == 'Partial') {
            cellBg = collectedBg;
            cellFg = blackText;
          } else if (req.status == 'Approved') {
            cellBg = approvedBg;
            cellFg = greenText;
            isBold = true;
          }
        } else {
          // Highlight individual item cells red if that item was specifically marked Not Eligible
          if ((c == helmetColIdx && req.helmetQty > 0 && req.statusForKey('helmet') == 'Not Eligible') ||
              ((c == coverallColIdx || c == coverallSizeColIdx) && req.coverallQty > 0 && req.statusForKey('coverall') == 'Not Eligible') ||
              ((c == shoesColIdx || c == shoesSizeColIdx) && req.shoesQty > 0 && req.statusForKey('shoes') == 'Not Eligible') ||
              (gogglesColIdx != -1 && c == gogglesColIdx && req.gogglesQty > 0 && req.statusForKey('goggles') == 'Not Eligible') ||
              (c == eebaColIdx && req.eebaQty > 0 && req.statusForKey('eeba') == 'Not Eligible') ||
              (c == monitorColIdx && req.monitorQty > 0 && req.statusForKey('monitor') == 'Not Eligible')) {
            cellBg = softRedBg;
            isBold = true;
          }
        }

        cell.cellStyle = xls.CellStyle(
          backgroundColorHex: cellBg,
          fontColorHex: cellFg,
          bold: isBold,
          fontSize: 10,
          fontFamily: fontFam,
          horizontalAlign: (c == 2 || (hasRemarks && c == headers.length - 1)) ? xls.HorizontalAlign.Left : xls.HorizontalAlign.Center,
          verticalAlign: xls.VerticalAlign.Center,
          textWrapping: xls.TextWrapping.WrapText,
          topBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: borderHex),
          bottomBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: borderHex),
          leftBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: borderHex),
          rightBorder: xls.Border(borderStyle: xls.BorderStyle.Thin, borderColorHex: borderHex),
        );
      }
    }

    final nowStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final bytes = excel.save();
    final file = File('${dir.path}/Habshan_PPE_Request_$nowStr.xlsx');
    if (bytes != null) {
      await file.writeAsBytes(bytes, flush: true);
    }
    _showExportSuccessDialog('Habshan PPE Excel (.xlsx) Ready', file.path);
  }

// ======== PART 1 END (REPLY "PART 2" FOR REMAINING CODE) ========
  // =====================================================================
// SAARI GENERAL STORE - COMPLETE CODE (PART 2 OF 2)
// =====================================================================

  Future<void> _openPpeRequestDialog({required bool isStorePortal, PpeRequest? existingReq}) async {
    final bool isEdit = existingReq != null;

    if (!isStorePortal && isEdit && existingReq.isSentToHabshan) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.lock, color: Colors.red),
              SizedBox(width: 8),
              Expanded(child: Text('Request Locked', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
            ],
          ),
          content: const Text(
            'This request has already been sent to Habshan PPE Store and cannot be modified. Please create a new request for this employee.',
            style: TextStyle(fontSize: 13),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF25F22), foregroundColor: Colors.white),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Create New Request'),
              onPressed: () {
                Navigator.pop(ctx);
                _openPpeRequestDialog(isStorePortal: false);
              },
            ),
          ],
        ),
      );
      return;
    }

    if (ppeEmployees.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isStorePortal
                ? 'Please add staff/workers in the "Staff & Workers" tab first!'
                : 'No staff/workers have been added by Store Admin yet.',
          ),
        ),
      );
      return;
    }

    PpeEmployee? selectedEmp = isEdit
        ? (ppeEmployees.where((e) => e.id == existingReq.employeeId).firstOrNull ??
            PpeEmployee(id: existingReq.employeeId, name: existingReq.employeeName, designation: existingReq.designation, updatedAt: ''))
        : null;

    final nameSearchCtrl = TextEditingController(text: isEdit ? existingReq.employeeName : '');
    String reqDate = isEdit ? existingReq.requestDate : DateFormat('yyyy-MM-dd').format(DateTime.now());

    double helmetQty = isEdit ? existingReq.helmetQty : 0;
    double coverallQty = isEdit ? existingReq.coverallQty : 0;
    String coverallSize = isEdit && coverallSizes.contains(existingReq.coverallSize) ? existingReq.coverallSize : 'L';
    double shoesQty = isEdit ? existingReq.shoesQty : 0;
    String shoesSize = isEdit && shoeSizes.contains(existingReq.shoesSize) ? existingReq.shoesSize : '42';
    bool isLongShoes = isEdit ? existingReq.isLongShoes : false;
    double gogglesQty = isEdit ? existingReq.gogglesQty : 0;
    double eebaQty = isEdit ? existingReq.eebaQty : 0;
    double monitorQty = isEdit ? existingReq.monitorQty : 0;
    final remarksCtrl = TextEditingController(text: isEdit ? existingReq.remarks : '');

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setDState) {
            final suggestions = selectedEmp == null ? _searchPpeEmployees(nameSearchCtrl.text) : <PpeEmployee>[];
            final bool showLongShoesOption = selectedEmp != null && !_isLabourDesignation(selectedEmp!.designation);
            if (!showLongShoesOption) isLongShoes = false;
            final lastHistory = selectedEmp != null
                ? _getEmployeeLastCollectionHistory(selectedEmp!.id, excludeRequestId: isEdit ? existingReq.id : null)
                : <String>[];

            Widget qtyRow(String title, double val, ValueChanged<double> onChanged, {Widget? extra}) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: val > 0 ? const Color(0xFFFFF7ED) : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: val > 0 ? const Color(0xFFF25F22) : Colors.black12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: val > 0 ? const Color(0xFF0B2545) : Colors.black87),
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.remove_circle, color: Colors.red, size: 22),
                              onPressed: () {
                                if (val > 0) onChanged(val - 1);
                              },
                            ),
                            Container(
                              width: 42,
                              alignment: Alignment.center,
                              child: Text(_fmtQty(val), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            ),
                            IconButton(
                              constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.add_circle, color: Colors.green, size: 22),
                              onPressed: () => onChanged(val + 1),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (extra != null && val > 0) ...[
                      const Divider(height: 10),
                      extra,
                    ],
                  ],
                ),
              );
            }

            return Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B2545),
                foregroundColor: Colors.white,
                title: Text(isEdit ? 'Edit PPE Request' : 'New PPE / Coverall Request', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              body: SafeArea(
                child: ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Requesting Date: ${_fmtPrettyDate(reqDate)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0B2545))),
                          TextButton.icon(
                            icon: const Icon(Icons.calendar_today, size: 15),
                            label: const Text('Change'),
                            onPressed: () async {
                              final d = await showDatePicker(context: ctx, initialDate: DateTime.tryParse(reqDate) ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035));
                              if (d != null) setDState(() => reqDate = DateFormat('yyyy-MM-dd').format(d));
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (selectedEmp == null) ...[
                      TextField(
                        controller: nameSearchCtrl,
                        autofocus: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.person_search),
                          labelText: 'Search Employee / Worker Name *',
                          hintText: 'Type partial or approximate name to see matching staff...',
                        ),
                        onChanged: (_) => setDState(() {}),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 240),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.black12)),
                        child: suggestions.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text('No matching employee found. Please check spelling or Staff & Workers list.', style: TextStyle(color: Colors.red, fontSize: 12)),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                itemCount: suggestions.length,
                                separatorBuilder: (_, __) => const Divider(height: 1),
                                itemBuilder: (_, i) {
                                  final emp = suggestions[i];
                                  final empHist = _getEmployeeLastCollectionHistory(emp.id);
                                  return ListTile(
                                    dense: true,
                                    leading: const CircleAvatar(radius: 16, backgroundColor: Color(0xFF0B2545), child: Icon(Icons.person, size: 16, color: Colors.white)),
                                    title: Text(emp.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    subtitle: Text(
                                      'Designation: ${emp.designation}${empHist.isNotEmpty ? "\nLast Collected: ${empHist.first}" : ""}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    trailing: const Icon(Icons.check_circle_outline, color: Colors.green),
                                    onTap: () => setDState(() {
                                      selectedEmp = emp;
                                      nameSearchCtrl.text = emp.name;
                                    }),
                                  );
                                },
                              ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green.shade600)),
                        child: Row(
                          children: [
                            const Icon(Icons.verified_user, color: Colors.green, size: 24),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(selectedEmp!.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0B2545))),
                                  Text('Designation: ${selectedEmp!.designation}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.teal)),
                                ],
                              ),
                            ),
                            if (!isEdit)
                              TextButton(
                                onPressed: () => setDState(() {
                                  selectedEmp = null;
                                  nameSearchCtrl.clear();
                                  isLongShoes = false;
                                }),
                                child: const Text('Change'),
                              ),
                          ],
                        ),
                      ),
                      if (lastHistory.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.amber.shade700)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.history, size: 16, color: Color(0xFFB45309)),
                                  SizedBox(width: 6),
                                  Text('Previous Collected History (App Only):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Color(0xFFB45309))),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ...lastHistory.map((h) => Text('• $h', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.black87))),
                            ],
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 12),
                    const Text('Select PPE Items & Sizes:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0B2545))),
                    const SizedBox(height: 8),
                    qtyRow(
                      'Coverall',
                      coverallQty,
                      (v) => setDState(() => coverallQty = v),
                      extra: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Coverall Size:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: coverallSizes.map((sz) {
                              final sel = (coverallSize == sz);
                              return ChoiceChip(
                                label: Text(sz, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: sel ? Colors.white : Colors.black87)),
                                selected: sel,
                                selectedColor: const Color(0xFF0B2545),
                                onSelected: (_) => setDState(() => coverallSize = sz),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    qtyRow(
                      'Safety Shoes',
                      shoesQty,
                      (v) => setDState(() => shoesQty = v),
                      extra: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Shoes Size (39 - 45):', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: shoeSizes.map((sz) {
                              final sel = (shoesSize == sz);
                              return ChoiceChip(
                                label: Text(sz, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: sel ? Colors.white : Colors.black87)),
                                selected: sel,
                                selectedColor: const Color(0xFF0B2545),
                                onSelected: (_) => setDState(() => shoesSize = sz),
                              );
                            }).toList(),
                          ),
                          if (showLongShoesOption) ...[
                            const SizedBox(height: 6),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              activeColor: const Color(0xFFF25F22),
                              title: const Text('Long Shoes Required?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0B2545))),
                              subtitle: Text('Available for ${selectedEmp!.designation}', style: const TextStyle(fontSize: 10)),
                              value: isLongShoes,
                              onChanged: (v) => setDState(() => isLongShoes = v),
                            ),
                          ] else if (selectedEmp != null) ...[
                            const SizedBox(height: 6),
                            Text('Note: Long Shoes option is not available for Labour designation.', style: TextStyle(fontSize: 10.5, color: Colors.grey.shade700, fontStyle: FontStyle.italic)),
                          ],
                        ],
                      ),
                    ),
                    qtyRow('Safety Helmet', helmetQty, (v) => setDState(() => helmetQty = v)),
                    qtyRow('Safety Goggles', gogglesQty, (v) => setDState(() => gogglesQty = v)),
                    qtyRow('H2S Monitor', monitorQty, (v) => setDState(() => monitorQty = v)),
                    qtyRow('EEBA', eebaQty, (v) => setDState(() => eebaQty = v)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: remarksCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Remarks / Reason (Optional)',
                        hintText: 'e.g. Coverall got torn / Supervisor instruction',
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF25F22),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.save),
                      label: Text(isEdit ? 'UPDATE PPE REQUEST' : 'SUBMIT PPE REQUEST', style: const TextStyle(fontWeight: FontWeight.bold)),
                      onPressed: () {
                        if (selectedEmp == null) {
                          ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Please search and select a verified Employee Name first!')));
                          return;
                        }
                        if (helmetQty <= 0 && coverallQty <= 0 && shoesQty <= 0 && gogglesQty <= 0 && eebaQty <= 0 && monitorQty <= 0) {
                          ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Please select at least 1 PPE item!')));
                          return;
                        }

                        final nowIso = DateTime.now().toIso8601String();
                        setState(() {
                          if (isEdit) {
                            existingReq.requestDate = reqDate;
                            existingReq.employeeId = selectedEmp!.id;
                            existingReq.employeeName = selectedEmp!.name;
                            existingReq.designation = selectedEmp!.designation;
                            existingReq.helmetQty = helmetQty;
                            existingReq.coverallQty = coverallQty;
                            existingReq.coverallSize = coverallQty > 0 ? coverallSize : '';
                            existingReq.shoesQty = shoesQty;
                            existingReq.shoesSize = shoesQty > 0 ? shoesSize : '';
                            existingReq.isLongShoes = (shoesQty > 0 && showLongShoesOption) ? isLongShoes : false;
                            existingReq.gogglesQty = gogglesQty;
                            existingReq.eebaQty = eebaQty;
                            existingReq.monitorQty = monitorQty;
                            existingReq.remarks = remarksCtrl.text.trim();
                            for (var k in existingReq.requestedItemKeys()) {
                              existingReq.itemStatuses.putIfAbsent(k, () => 'Pending');
                            }
                            existingReq.itemStatuses.removeWhere((k, _) => !existingReq.requestedItemKeys().contains(k));
                            _recomputePpeRequestOverallStatus(existingReq);
                            existingReq.updatedAt = nowIso;
                          } else {
                            final newReq = PpeRequest(
                              id: const Uuid().v4(),
                              requestDate: reqDate,
                              employeeId: selectedEmp!.id,
                              employeeName: selectedEmp!.name,
                              designation: selectedEmp!.designation,
                              requestedByRole: isStorePortal ? 'STORE' : 'JP',
                              requestedByJp: isStorePortal ? '' : _loggedJpName,
                              helmetQty: helmetQty,
                              coverallQty: coverallQty,
                              coverallSize: coverallQty > 0 ? coverallSize : '',
                              shoesQty: shoesQty,
                              shoesSize: shoesQty > 0 ? shoesSize : '',
                              isLongShoes: (shoesQty > 0 && showLongShoesOption) ? isLongShoes : false,
                              gogglesQty: gogglesQty,
                              eebaQty: eebaQty,
                              monitorQty: monitorQty,
                              remarks: remarksCtrl.text.trim(),
                              status: 'Pending',
                              createdAt: nowIso,
                              updatedAt: nowIso,
                            );
                            for (var k in newReq.requestedItemKeys()) {
                              newReq.itemStatuses[k] = 'Pending';
                            }
                            ppeRequests.add(newReq);
                          }
                        });
                        _saveData();
                        _syncWithCloud(silent: true);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEdit ? 'PPE Request Updated!' : 'PPE Request Submitted!')));
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Item-by-item PPE Approval, Not Eligible & Collection Dialog
  void _openPpeItemStatusDialog(PpeRequest req) {
    final keys = req.requestedItemKeys();
    final Map<String, String> tempStatuses = {for (var k in keys) k: req.statusForKey(k)};
    final Map<String, String> tempAppDates = {for (var k in keys) k: req.itemApprovedDates[k] ?? ''};
    final Map<String, String> tempColDates = {for (var k in keys) k: req.itemCollectedDates[k] ?? ''};
    String actionDate = req.receivingDate.isNotEmpty
        ? req.receivingDate
        : DateFormat('yyyy-MM-dd').format(DateTime.now());

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Update Item-by-Item Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              Text('${req.employeeName} (${req.designation})', style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
            ],
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(6)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Action / Collection Date: ${_fmtPrettyDate(actionDate)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
                        TextButton.icon(
                          icon: const Icon(Icons.calendar_today, size: 14),
                          label: const Text('Change', style: TextStyle(fontSize: 11)),
                          onPressed: () async {
                            final d = await showDatePicker(context: ctx, initialDate: DateTime.tryParse(actionDate) ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035));
                            if (d != null) setDState(() => actionDate = DateFormat('yyyy-MM-dd').format(d));
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.thumb_up_alt_outlined, size: 14, color: Colors.blue),
                        label: const Text('Approve All Pending', style: TextStyle(fontSize: 11)),
                        onPressed: () {
                          setDState(() {
                            for (var k in keys) {
                              if (tempStatuses[k] == 'Pending') {
                                tempStatuses[k] = 'Approved';
                                tempAppDates[k] = actionDate;
                              }
                            }
                          });
                        },
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white),
                        icon: const Icon(Icons.check_circle, size: 14),
                        label: const Text('Collect Approved Only', style: TextStyle(fontSize: 11)),
                        onPressed: () {
                          setDState(() {
                            for (var k in keys) {
                              if (tempStatuses[k] == 'Approved') {
                                tempStatuses[k] = 'Collected';
                                tempColDates[k] = actionDate;
                              }
                            }
                          });
                        },
                      ),
                    ],
                  ),
                  const Divider(height: 14),
                  ...keys.map((k) {
                    final st = tempStatuses[k] ?? 'Pending';
                    final appD = tempAppDates[k] ?? '';
                    final colD = tempColDates[k] ?? '';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _ppeStatusColor(st).withOpacity(0.5)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(req.itemDisplayLabel(k), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Color(0xFF0B2545))),
                          if (appD.isNotEmpty || colD.isNotEmpty)
                            Text(
                              [
                                if (appD.isNotEmpty) 'Approved: ${_fmtPrettyDate(appD)}',
                                if (colD.isNotEmpty && st == 'Collected') 'Collected: ${_fmtPrettyDate(colD)}',
                              ].join(' | '),
                              style: const TextStyle(fontSize: 10, color: Colors.black54),
                            ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: ['Pending', 'Approved', 'Not Eligible', 'Collected'].map((opt) {
                              final active = (st == opt);
                              final c = _ppeStatusColor(opt);
                              return ChoiceChip(
                                visualDensity: VisualDensity.compact,
                                label: Text(opt, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: active ? Colors.white : c)),
                                selected: active,
                                selectedColor: c,
                                backgroundColor: c.withOpacity(0.08),
                                onSelected: (_) {
                                  setDState(() {
                                    tempStatuses[k] = opt;
                                    if (opt == 'Approved') {
                                      tempAppDates[k] = actionDate;
                                      tempColDates[k] = '';
                                    } else if (opt == 'Collected') {
                                      if ((tempAppDates[k] ?? '').isEmpty) tempAppDates[k] = actionDate;
                                      tempColDates[k] = actionDate;
                                    } else {
                                      tempColDates[k] = '';
                                      if (opt == 'Pending') tempAppDates[k] = '';
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    );
                  }),
                  const Text(
                    'Note: Collection duration timer starts ONLY for items marked "Collected". "Not Eligible" items remain recorded in employee history without starting a timer.',
                    style: TextStyle(fontSize: 10.5, color: Colors.black54, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545), foregroundColor: Colors.white),
              onPressed: () {
                setState(() {
                  req.itemStatuses = tempStatuses;
                  req.itemApprovedDates = tempAppDates;
                  req.itemCollectedDates = tempColDates;
                  _recomputePpeRequestOverallStatus(req);
                  req.updatedAt = DateTime.now().toIso8601String();
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Item statuses updated!')));
              },
              child: const Text('Save Status'),
            ),
          ],
        ),
      ),
    );
  }

  // Complete Employee Line-by-Line PPE Timeline Screen
  void _openEmployeePpeTimelineScreen(PpeEmployee emp) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (ctx, setTState) {
            final empReqs = ppeRequests.where((r) => r.employeeId == emp.id).toList()
              ..sort((a, b) => b.requestDate.compareTo(a.requestDate));
            final activeTimers = _getEmployeeLastCollectionHistory(emp.id);

            return Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B2545),
                foregroundColor: Colors.white,
                title: Text('${emp.name} — PPE History', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              body: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Card(
                    color: const Color(0xFF0B2545),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(emp.name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text('Designation: ${emp.designation}  |  Total Requests: ${empReqs.length}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          const Divider(color: Colors.white24, height: 18),
                          const Text('Current Active Collection Timers:', style: TextStyle(color: Color(0xFFFDE047), fontWeight: FontWeight.bold, fontSize: 12)),
                          const SizedBox(height: 4),
                          if (activeTimers.isEmpty)
                            const Text('No collected PPE items recorded yet.', style: TextStyle(color: Colors.white70, fontSize: 11.5))
                          else
                            ...activeTimers.map((t) => Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text('• $t', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                )),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text('Complete Line-by-Line Request Timeline:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0B2545))),
                  const SizedBox(height: 6),
                  if (empReqs.isEmpty)
                    const Card(child: Padding(padding: EdgeInsets.all(20), child: Center(child: Text('No PPE requests recorded for this employee yet.'))))
                  else
                    ...empReqs.map((r) {
                      final stColor = _ppeStatusColor(r.status);
                      final keys = r.requestedItemKeys();
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Requested: ${_fmtPrettyDate(r.requestDate)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0B2545))),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: stColor.withOpacity(0.14), borderRadius: BorderRadius.circular(4), border: Border.all(color: stColor)),
                                    child: Text(r.status.toUpperCase(), style: TextStyle(color: stColor, fontSize: 10, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              Text('Requested By: ${r.requestedByRole == 'JP' ? r.requestedByJp : 'Store Admin'}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                              if (r.remarks.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Text('Remarks: ${r.remarks}', style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                                ),
                              const Divider(height: 14),
                              ...keys.map((k) {
                                final itemSt = r.statusForKey(k);
                                final c = _ppeStatusColor(itemSt);
                                final appDate = r.itemApprovedDates[k] ?? '';
                                final colDate = r.itemCollectedDates[k] ?? '';
                                final dur = (itemSt == 'Collected' && colDate.isNotEmpty) ? _formatDurationSince(colDate) : '';

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: itemSt == 'Not Eligible' ? Colors.red.shade50 : (itemSt == 'Collected' ? Colors.green.shade50 : Colors.grey.shade50),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: c.withOpacity(0.5)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(child: Text(r.itemDisplayLabel(k), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                                          Text(itemSt.toUpperCase(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10.5, color: c)),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text('• Requested Date: ${_fmtPrettyDate(r.requestDate)}', style: const TextStyle(fontSize: 11)),
                                      if (appDate.isNotEmpty)
                                        Text('• Approved Date: ${_fmtPrettyDate(appDate)}', style: const TextStyle(fontSize: 11, color: Colors.blue)),
                                      if (itemSt == 'Collected' && colDate.isNotEmpty)
                                        Text('• Collected Date: ${_fmtPrettyDate(colDate)} ($dur)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                                      if (itemSt == 'Not Eligible')
                                        Text('• NOT ELIGIBLE — Item was not issued in this request', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.red.shade800)),
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Date Range Picker Dialog for PPE Excel Sheet
  void _openPpeExcelDateRangeDialog() {
    if (ppeRequests.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No PPE requests available to export!')));
      return;
    }

    String earliest = DateFormat('yyyy-MM-dd').format(DateTime.now());
    for (var r in ppeRequests) {
      if (r.requestDate.isNotEmpty && r.requestDate.compareTo(earliest) < 0) {
        earliest = r.requestDate;
      }
    }
    String fromDate = earliest;
    String toDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
    bool allDates = false;
    bool applyCurrentStatusFilter = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          final matching = ppeRequests.where((r) {
            if (!allDates) {
              if (r.requestDate.compareTo(fromDate) < 0) return false;
              if (r.requestDate.compareTo(toDate) > 0) return false;
            }
            if (applyCurrentStatusFilter) {
              if (_ppeStatusFilter == 'UNSENT' && r.isSentToHabshan) return false;
              if (_ppeStatusFilter == 'SENT' && !r.isSentToHabshan) return false;
              if (_ppeStatusFilter != 'ALL' && _ppeStatusFilter != 'UNSENT' && _ppeStatusFilter != 'SENT' && r.status != _ppeStatusFilter) return false;
            }
            return true;
          }).toList();

          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.table_chart, color: Colors.green),
                SizedBox(width: 8),
                Expanded(child: Text('Export PPE Excel — Select Dates', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: allDates,
                  title: const Text('Export All Dates', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                  onChanged: (v) => setDState(() => allDates = v ?? false),
                ),
                if (!allDates) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('From Date: ${_fmtPrettyDate(fromDate)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      TextButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 15),
                        label: const Text('Select'),
                        onPressed: () async {
                          final d = await showDatePicker(context: ctx, initialDate: DateTime.tryParse(fromDate) ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035));
                          if (d != null) setDState(() => fromDate = DateFormat('yyyy-MM-dd').format(d));
                        },
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('To Date: ${_fmtPrettyDate(toDate)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      TextButton.icon(
                        icon: const Icon(Icons.calendar_today, size: 15),
                        label: const Text('Select'),
                        onPressed: () async {
                          final d = await showDatePicker(context: ctx, initialDate: DateTime.tryParse(toDate) ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035));
                          if (d != null) setDState(() => toDate = DateFormat('yyyy-MM-dd').format(d));
                        },
                      ),
                    ],
                  ),
                ],
                if (_ppeStatusFilter != 'ALL')
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: applyCurrentStatusFilter,
                    title: Text('Apply active filter ($_ppeStatusFilter) only', style: const TextStyle(fontSize: 12)),
                    onChanged: (v) => setDState(() => applyCurrentStatusFilter = v ?? false),
                  ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.green.shade300)),
                  child: Text('Matching Requests Found: ${matching.length}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green.shade900)),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade800, foregroundColor: Colors.white),
                icon: const Icon(Icons.download, size: 16),
                label: Text('Export Excel (${matching.length})'),
                onPressed: matching.isEmpty
                    ? null
                    : () {
                        Navigator.pop(ctx);
                        _exportPpeExcelSheet(matching);
                      },
              ),
            ],
          );
        },
      ),
    );
  }

  void _openManageDesignationsDialog() {
    final addCtrl = TextEditingController();
    bool isLabourType = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('Manage Designations', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          content: SizedBox(
            width: 380,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: addCtrl,
                          decoration: const InputDecoration(labelText: 'New Designation', hintText: 'e.g. RIGGER / FITTER'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: Color(0xFF0B2545), size: 30),
                        onPressed: () {
                          final d = addCtrl.text.trim().toUpperCase();
                          if (d.isEmpty) return;
                          if (ppeDesignations.any((x) => x.toUpperCase() == d)) return;
                          setState(() {
                            ppeDesignations.add(d);
                            deletedPpeDesignations.remove(d);
                            if (isLabourType || d.contains('LABOUR') || d.contains('LABOR')) {
                              if (!noLongShoesDesignations.contains(d)) noLongShoesDesignations.add(d);
                            }
                          });
                          setDState(() {
                            addCtrl.clear();
                            isLabourType = false;
                          });
                          _saveData();
                          _syncWithCloud(silent: true);
                        },
                      ),
                    ],
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    value: isLabourType,
                    title: const Text('Labour Category? (Hide Long Shoes option)', style: TextStyle(fontSize: 11)),
                    onChanged: (v) => setDState(() => isLabourType = v ?? false),
                  ),
                  const Divider(),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: ppeDesignations.map((d) {
                      final noLong = _isLabourDesignation(d);
                      return Chip(
                        label: Text('$d${noLong ? " (No Long)" : ""}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                        deleteIcon: const Icon(Icons.close, size: 15, color: Colors.red),
                        onDeleted: () {
                          setState(() {
                            ppeDesignations.remove(d);
                            noLongShoesDesignations.remove(d);
                            if (!deletedPpeDesignations.contains(d)) deletedPpeDesignations.add(d);
                          });
                          setDState(() {});
                          _saveData();
                          _syncWithCloud(silent: true);
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done'))],
        ),
      ),
    );
  }

  void _openAddEditPpeEmployeeDialog({PpeEmployee? existingEmp}) async {
    final bool isEdit = existingEmp != null;
    if (isEdit && !await _authenticateStoreKeeper()) return;

    final nameCtrl = TextEditingController(text: isEdit ? existingEmp.name : '');
    String selDesig = isEdit
        ? existingEmp.designation
        : (ppeDesignations.isNotEmpty ? ppeDesignations.first : 'LABOUR');
    if (!ppeDesignations.contains(selDesig)) {
      ppeDesignations.add(selDesig);
    }

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text(isEdit ? 'Edit Staff / Worker' : 'Add Staff / Worker', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Correct Full Name *', hintText: 'e.g. AFROJ AKHTAR'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: selDesig,
                items: ppeDesignations.map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 12)))).toList(),
                onChanged: (v) => setDState(() => selDesig = v!),
                decoration: const InputDecoration(labelText: 'Designation *'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545), foregroundColor: Colors.white),
              onPressed: () {
                final n = nameCtrl.text.trim().toUpperCase();
                if (n.isEmpty) return;
                final nowIso = DateTime.now().toIso8601String();
                setState(() {
                  if (isEdit) {
                    existingEmp.name = n;
                    existingEmp.designation = selDesig;
                    existingEmp.updatedAt = nowIso;
                    for (var pr in ppeRequests) {
                      if (pr.employeeId == existingEmp.id) {
                        pr.employeeName = n;
                        pr.designation = selDesig;
                        pr.updatedAt = nowIso;
                      }
                    }
                  } else {
                    ppeEmployees.add(PpeEmployee(id: const Uuid().v4(), name: n, designation: selDesig, updatedAt: nowIso));
                  }
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEdit ? 'Worker Updated!' : 'Worker Added: $n')));
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _openBulkAddPpeEmployeesDialog() {
    final bulkCtrl = TextEditingController();
    String defaultDesig = ppeDesignations.isNotEmpty ? ppeDesignations.first : 'LABOUR';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('Bulk Add Staff / Workers', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enter or paste one employee per line (optional format: "Name - Designation", otherwise default designation below is used):',
                  style: TextStyle(fontSize: 11, color: Colors.black54),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: defaultDesig,
                  items: ppeDesignations.map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 12)))).toList(),
                  onChanged: (v) => setDState(() => defaultDesig = v!),
                  decoration: const InputDecoration(labelText: 'Default Designation'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: bulkCtrl,
                  maxLines: 7,
                  decoration: const InputDecoration(
                    hintText: 'AFROJ AKHTAR - JOB PERFORMER\nPALWINDER SINGH - DRIVER\nABDU SEID MAHMUD',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545), foregroundColor: Colors.white),
              onPressed: () {
                final lines = bulkCtrl.text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
                if (lines.isEmpty) return;
                int added = 0;
                final nowIso = DateTime.now().toIso8601String();
                setState(() {
                  for (var line in lines) {
                    String name = line;
                    String desig = defaultDesig;
                    if (line.contains(' - ')) {
                      final parts = line.split(' - ');
                      name = parts[0].trim();
                      final dPart = parts.sublist(1).join(' - ').trim().toUpperCase();
                      if (dPart.isNotEmpty) {
                        desig = dPart;
                        if (!ppeDesignations.contains(desig)) ppeDesignations.add(desig);
                      }
                    } else if (line.contains(',')) {
                      final parts = line.split(',');
                      name = parts[0].trim();
                      final dPart = parts.sublist(1).join(',').trim().toUpperCase();
                      if (dPart.isNotEmpty) {
                        desig = dPart;
                        if (!ppeDesignations.contains(desig)) ppeDesignations.add(desig);
                      }
                    }
                    name = name.toUpperCase();
                    if (name.isNotEmpty && !ppeEmployees.any((e) => e.name.toUpperCase() == name)) {
                      ppeEmployees.add(PpeEmployee(id: const Uuid().v4(), name: name, designation: desig, updatedAt: nowIso));
                      added++;
                    }
                  }
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$added Staff/Workers Added!')));
              },
              child: const Text('Add All'),
            ),
          ],
        ),
      ),
    );
  }

  void _deletePpeEmployee(PpeEmployee emp) async {
    if (!await _authenticateStoreKeeper()) return;
    setState(() {
      ppeEmployees.removeWhere((e) => e.id == emp.id);
      if (!deletedPpeEmployeeIds.contains(emp.id)) deletedPpeEmployeeIds.add(emp.id);
      recycleBin.insert(
        0,
        TrashItem(
          id: emp.id,
          type: 'PPE_EMP',
          title: 'Worker: ${emp.name}',
          subtitle: 'Designation: ${emp.designation}',
          deletedAt: DateTime.now().toIso8601String(),
          rawData: emp.toMap(),
        ),
      );
    });
    _saveData();
    _syncWithCloud(silent: true);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Worker moved to Recycle Bin.')));
  }

  void _deletePpeRequest(PpeRequest req) async {
    if (!await _authenticateStoreKeeper()) return;
    setState(() {
      ppeRequests.removeWhere((r) => r.id == req.id);
      if (!deletedPpeRequestIds.contains(req.id)) deletedPpeRequestIds.add(req.id);
      recycleBin.insert(
        0,
        TrashItem(
          id: req.id,
          type: 'PPE_REQ',
          title: 'PPE Req: ${req.employeeName} (${req.designation})',
          subtitle: 'Date: ${req.requestDate} | ${_formatPpeItemsLine(req)}',
          deletedAt: DateTime.now().toIso8601String(),
          rawData: req.toMap(),
        ),
      );
    });
    _saveData();
    _syncWithCloud(silent: true);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PPE Request moved to Recycle Bin.')));
  }

  void _deleteJpOwnPpeRequest(PpeRequest req) async {
    if (req.isSentToHabshan) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Request Locked', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
          content: const Text('This request has already been sent to Habshan PPE Store and cannot be modified. Please create a new request for this employee.'),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
        ),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete PPE Request?'),
        content: Text('Delete PPE request for ${req.employeeName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() {
      ppeRequests.removeWhere((r) => r.id == req.id);
      if (!deletedPpeRequestIds.contains(req.id)) deletedPpeRequestIds.add(req.id);
    });
    _saveData();
    _syncWithCloud(silent: true);
  }
Widget _buildStorePpeScreen() {
    final filteredReqs = ppeRequests.reversed.where((r) {
      if (_ppeStatusFilter == 'UNSENT' && r.isSentToHabshan) return false;
      if (_ppeStatusFilter == 'SENT' && !r.isSentToHabshan) return false;
      if (_ppeStatusFilter != 'ALL' && _ppeStatusFilter != 'UNSENT' && _ppeStatusFilter != 'SENT' && r.status != _ppeStatusFilter) return false;
      if (_ppeReqSearch.trim().isNotEmpty) {
        final q = _ppeReqSearch.toLowerCase().trim();
        final hay = '${r.employeeName} ${r.designation} ${r.requestedByJp} ${r.status} ${_formatPpeItemsLine(r)}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    final empQuery = _ppeEmpSearch.trim();
    final filteredEmps = _searchPpeEmployees(empQuery);
    final bool hasExactEmpMatch = empQuery.isEmpty ||
        ppeEmployees.any((e) => e.name.toLowerCase().contains(empQuery.toLowerCase()) || e.designation.toLowerCase().contains(empQuery.toLowerCase()));

    final Map<String, List<PpeEmployee>> groupedByTrade = {};
    for (var emp in filteredEmps) {
      final trade = emp.designation.trim().isEmpty ? 'UNASSIGNED' : emp.designation.trim().toUpperCase();
      groupedByTrade.putIfAbsent(trade, () => []).add(emp);
    }
    final tradeKeys = groupedByTrade.keys.toList()..sort();
    if (empQuery.isEmpty) {
      for (var k in tradeKeys) {
        groupedByTrade[k]!.sort((a, b) => a.name.compareTo(b.name));
      }
    }

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const Material(
            color: Colors.white,
            elevation: 1,
            child: TabBar(
              labelColor: Color(0xFF0B2545),
              indicatorColor: Color(0xFFF25F22),
              tabs: [
                Tab(icon: Icon(Icons.list_alt, size: 18), text: 'PPE Requests List'),
                Tab(icon: Icon(Icons.badge, size: 18), text: 'Staff & Workers'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                Scaffold(
                  floatingActionButton: FloatingActionButton.extended(
                    backgroundColor: const Color(0xFFF25F22),
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text('New PPE Request', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onPressed: () => _openPpeRequestDialog(isStorePortal: true),
                  ),
                  body: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 18), hintText: 'Search name, designation, JP...'),
                                onChanged: (v) => setState(() => _ppeReqSearch = v),
                              ),
                            ),
                            const SizedBox(width: 6),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade800, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                              icon: const Icon(Icons.table_chart, size: 16),
                              label: const Text('Excel', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              onPressed: _openPpeExcelDateRangeDialog,
                            ),
                            const SizedBox(width: 6),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                              icon: const Icon(Icons.lock_open, size: 16),
                              label: const Text('Lock / Unlock', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                              onPressed: () {
                                final unsent = filteredReqs.where((r) => !r.isSentToHabshan).toList();
                                final sentList = filteredReqs.where((r) => r.isSentToHabshan).toList();
                                if (filteredReqs.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No requests available in the current list.')));
                                  return;
                                }
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Lock / Unlock Requests for JPs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                    content: Text(
                                      'Current list summary:\n• Unlocked (Open): ${unsent.length}\n• Locked (Sent to Habshan): ${sentList.length}\n\nLocking prevents JPs from editing or deleting requests. Unlocking allows JPs to edit again.',
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                      if (sentList.isNotEmpty)
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white),
                                          icon: const Icon(Icons.lock_open, size: 15),
                                          label: Text('Unlock All (${sentList.length})'),
                                          onPressed: () {
                                            final nowIso = DateTime.now().toIso8601String();
                                            setState(() {
                                              for (var r in sentList) {
                                                r.isSentToHabshan = false;
                                                r.sentAt = '';
                                                r.updatedAt = nowIso;
                                              }
                                            });
                                            _saveData();
                                            _syncWithCloud(silent: true);
                                            Navigator.pop(ctx);
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${sentList.length} requests Unlocked — JPs can edit again!')));
                                          },
                                        ),
                                      if (unsent.isNotEmpty)
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545), foregroundColor: Colors.white),
                                          icon: const Icon(Icons.lock, size: 15),
                                          label: Text('Send & Lock (${unsent.length})'),
                                          onPressed: () {
                                            final nowIso = DateTime.now().toIso8601String();
                                            setState(() {
                                              for (var r in unsent) {
                                                r.isSentToHabshan = true;
                                                r.sentAt = nowIso;
                                                r.updatedAt = nowIso;
                                              }
                                            });
                                            _saveData();
                                            _syncWithCloud(silent: true);
                                            Navigator.pop(ctx);
                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${unsent.length} requests Locked & marked Sent!')));
                                          },
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Row(
                          children: [
                            for (var entry in const [
                              ['ALL', 'All'],
                              ['UNSENT', 'Unlocked'],
                              ['SENT', 'Locked (Sent)'],
                              ['Pending', 'Pending'],
                              ['Approved', 'Approved'],
                              ['Partial', 'Partial'],
                              ['Not Eligible', 'Not Eligible'],
                              ['Collected', 'Collected'],
                            ])
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: FilterChip(
                                  label: Text(entry[1], style: const TextStyle(fontSize: 11)),
                                  selected: _ppeStatusFilter == entry[0],
                                  onSelected: (_) => setState(() => _ppeStatusFilter = entry[0]),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: filteredReqs.isEmpty
                            ? const Center(child: Text('No PPE / Coverall requests found.'))
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(10, 6, 10, 80),
                                itemCount: filteredReqs.length,
                                itemBuilder: (ctx, idx) {
                                  final r = filteredReqs[idx];
                                  final stColor = _ppeStatusColor(r.status);
                                  final prevHist = _getEmployeeLastCollectionHistory(r.employeeId, excludeRequestId: r.id);
                                  final keys = r.requestedItemKeys();

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: _cardTouchStyle(r.id),
                                    child: InkWell(
                                      onTap: () => _toggleTouch(r.id),
                                      child: Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text('${r.employeeName} (${r.designation})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0B2545))),
                                                ),
                                                Container(
                                                  margin: const EdgeInsets.only(right: 6),
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: r.isSentToHabshan ? const Color(0xFF0B2545) : Colors.teal.shade50,
                                                    borderRadius: BorderRadius.circular(4),
                                                    border: Border.all(color: r.isSentToHabshan ? const Color(0xFF0B2545) : Colors.teal),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(r.isSentToHabshan ? Icons.lock : Icons.lock_open, size: 10, color: r.isSentToHabshan ? Colors.white : Colors.teal.shade800),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        r.isSentToHabshan ? 'LOCKED' : 'OPEN',
                                                        style: TextStyle(color: r.isSentToHabshan ? Colors.white : Colors.teal.shade800, fontSize: 9, fontWeight: FontWeight.bold),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                  decoration: BoxDecoration(color: stColor.withOpacity(0.14), borderRadius: BorderRadius.circular(4), border: Border.all(color: stColor)),
                                                  child: Text(r.status.toUpperCase(), style: TextStyle(color: stColor, fontSize: 10, fontWeight: FontWeight.bold)),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              'Req Date: ${_fmtPrettyDate(r.requestDate)}  |  By: ${r.requestedByRole == 'JP' ? r.requestedByJp : 'Store Admin'}${r.receivingDate.isNotEmpty ? '  |  Rec Date: ${_fmtPrettyDate(r.receivingDate)}' : ''}',
                                              style: const TextStyle(fontSize: 11, color: Colors.black54),
                                            ),
                                            const SizedBox(height: 6),
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              children: keys.map((k) {
                                                final itemSt = r.statusForKey(k);
                                                final c = _ppeStatusColor(itemSt);
                                                return Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                                  decoration: BoxDecoration(
                                                    color: c.withOpacity(0.08),
                                                    borderRadius: BorderRadius.circular(5),
                                                    border: Border.all(color: c.withOpacity(0.5)),
                                                  ),
                                                  child: Text(
                                                    '${r.itemDisplayLabel(k)}: ${itemSt.toUpperCase()}',
                                                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: c),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                            if (r.remarks.isNotEmpty)
                                              Padding(
                                                padding: const EdgeInsets.only(top: 4),
                                                child: Text('Remarks: ${r.remarks}', style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                                              ),
                                            if (prevHist.isNotEmpty)
                                              Container(
                                                width: double.infinity,
                                                margin: const EdgeInsets.only(top: 6),
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                                decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.amber.shade300)),
                                                child: Text(
                                                  'Previous Collected (App Only): ${prevHist.join("  |  ")}',
                                                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFFB45309)),
                                                ),
                                              ),
                                            const Divider(height: 12),
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 6,
                                              alignment: WrapAlignment.spaceBetween,
                                              crossAxisAlignment: WrapCrossAlignment.center,
                                              children: [
                                                ElevatedButton.icon(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: const Color(0xFF0B2545),
                                                    foregroundColor: Colors.white,
                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                    visualDensity: VisualDensity.compact,
                                                  ),
                                                  icon: const Icon(Icons.fact_check, size: 14),
                                                  label: const Text('Update Item Status', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                                  onPressed: () => _openPpeItemStatusDialog(r),
                                                ),
                                                OutlinedButton.icon(
                                                  style: OutlinedButton.styleFrom(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    visualDensity: VisualDensity.compact,
                                                  ),
                                                  icon: const Icon(Icons.history, size: 14),
                                                  label: const Text('Timeline', style: TextStyle(fontSize: 11)),
                                                  onPressed: () {
                                                    final emp = ppeEmployees.where((e) => e.id == r.employeeId).firstOrNull ??
                                                        PpeEmployee(id: r.employeeId, name: r.employeeName, designation: r.designation, updatedAt: '');
                                                    _openEmployeePpeTimelineScreen(emp);
                                                  },
                                                ),
                                                OutlinedButton.icon(
                                                  style: OutlinedButton.styleFrom(
                                                    foregroundColor: r.isSentToHabshan ? Colors.green.shade800 : const Color(0xFF0B2545),
                                                    side: BorderSide(color: r.isSentToHabshan ? Colors.green.shade700 : const Color(0xFF0B2545)),
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    visualDensity: VisualDensity.compact,
                                                  ),
                                                  icon: Icon(r.isSentToHabshan ? Icons.lock_open : Icons.lock, size: 14),
                                                  label: Text(r.isSentToHabshan ? 'Unlock' : 'Lock', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                                  onPressed: () {
                                                    final nowIso = DateTime.now().toIso8601String();
                                                    final willLock = !r.isSentToHabshan;
                                                    setState(() {
                                                      r.isSentToHabshan = willLock;
                                                      r.sentAt = willLock ? nowIso : '';
                                                      r.updatedAt = nowIso;
                                                    });
                                                    _saveData();
                                                    _syncWithCloud(silent: true);
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      SnackBar(
                                                        duration: const Duration(seconds: 2),
                                                        content: Text(willLock
                                                            ? '${r.employeeName} request Locked for JP!'
                                                            : '${r.employeeName} request Unlocked — JP can edit again!'),
                                                      ),
                                                    );
                                                  },
                                                ),
                                                IconButton(
                                                  icon: const Icon(Icons.edit, size: 19, color: Colors.blue),
                                                  tooltip: 'Edit Request',
                                                  onPressed: () => _openPpeRequestDialog(isStorePortal: true, existingReq: r),
                                                ),
                                                IconButton(
                                                  icon: const Icon(Icons.delete, size: 19, color: Colors.red),
                                                  tooltip: 'Delete Request',
                                                  onPressed: () => _deletePpeRequest(r),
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
                      ),
                    ],
                  ),
                ),
                Scaffold(
                  floatingActionButton: FloatingActionButton.extended(
                    backgroundColor: const Color(0xFF0B2545),
                    icon: const Icon(Icons.person_add, color: Colors.white),
                    label: const Text('Add Worker', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onPressed: () => _openAddEditPpeEmployeeDialog(),
                  ),
                  body: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 18), hintText: 'Search any worker across all trades...'),
                                onChanged: (v) => setState(() => _ppeEmpSearch = v),
                              ),
                            ),
                            const SizedBox(width: 6),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.playlist_add, size: 16),
                              label: const Text('Bulk Add', style: TextStyle(fontSize: 11)),
                              onPressed: _openBulkAddPpeEmployeesDialog,
                            ),
                            const SizedBox(width: 4),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.work_outline, size: 16),
                              label: const Text('Designations', style: TextStyle(fontSize: 11)),
                              onPressed: _openManageDesignationsDialog,
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Trades: ${tradeKeys.length}  |  Total Employees: ${filteredEmps.length}',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0B2545)),
                            ),
                            if (empQuery.isEmpty && tradeKeys.isNotEmpty)
                              const Text('Tap any trade to open its workers', style: TextStyle(fontSize: 10.5, color: Colors.black54)),
                          ],
                        ),
                      ),
                      if (!hasExactEmpMatch && filteredEmps.isNotEmpty)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.blue.shade300)),
                          child: Text(
                            'No exact match for "$empQuery". Did you mean one of these employees? (Tap any name to view full PPE timeline)',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue.shade900),
                          ),
                        ),
                      Expanded(
                        child: tradeKeys.isEmpty
                            ? const Center(child: Text('No matching Staff/Workers found.'))
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(10, 4, 10, 80),
                                itemCount: tradeKeys.length,
                                itemBuilder: (ctx, tIdx) {
                                  final trade = tradeKeys[tIdx];
                                  final tradeEmps = groupedByTrade[trade]!;
                                  final isLabour = _isLabourDesignation(trade);

                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    elevation: 1.5,
                                    child: ExpansionTile(
                                      key: ValueKey('ppe_trade_${trade}_${empQuery.isNotEmpty}'),
                                      initiallyExpanded: empQuery.isNotEmpty,
                                      leading: CircleAvatar(
                                        backgroundColor: isLabour ? Colors.orange.shade800 : const Color(0xFF0B2545),
                                        radius: 18,
                                        child: Text(
                                          '${tradeEmps.length}',
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                        ),
                                      ),
                                      title: Text(trade, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF0B2545))),
                                      subtitle: Text(
                                        '${tradeEmps.length} ${tradeEmps.length == 1 ? "Employee" : "Employees"}${isLabour ? " • Normal Shoes Only" : ""}',
                                        style: const TextStyle(fontSize: 11, color: Colors.black54),
                                      ),
                                      children: tradeEmps.map((emp) {
                                        final hist = _getEmployeeLastCollectionHistory(emp.id);
                                        final reqCount = ppeRequests.where((r) => r.employeeId == emp.id).length;
                                        return Container(
                                          margin: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                                          decoration: _cardTouchStyle(emp.id),
                                          child: ListTile(
                                            dense: true,
                                            onTap: () {
                                              _toggleTouch(emp.id);
                                              _openEmployeePpeTimelineScreen(emp);
                                            },
                                            leading: CircleAvatar(
                                              radius: 15,
                                              backgroundColor: isLabour ? Colors.orange.shade100 : Colors.blue.shade50,
                                              child: Icon(Icons.person, size: 17, color: isLabour ? Colors.orange.shade900 : const Color(0xFF0B2545)),
                                            ),
                                            title: Text(emp.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                                            subtitle: Text(
                                              'Requests: $reqCount${hist.isNotEmpty ? "\nLast Collected: ${hist.join(" | ")}" : "  |  Tap to view PPE timeline"}',
                                              style: const TextStyle(fontSize: 10.5),
                                            ),
                                            trailing: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                IconButton(icon: const Icon(Icons.history, size: 18, color: Colors.teal), tooltip: 'View Timeline', onPressed: () => _openEmployeePpeTimelineScreen(emp)),
                                                IconButton(icon: const Icon(Icons.edit, size: 18, color: Colors.blue), onPressed: () => _openAddEditPpeEmployeeDialog(existingEmp: emp)),
                                                IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), onPressed: () => _deletePpeEmployee(emp)),
                                              ],
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildJpPpeTab() {
    final myPpeReqs = ppeRequests.reversed.where((r) {
      if (r.requestedByRole != 'JP' || r.requestedByJp != _loggedJpName) return false;
      if (_jpPpeSearch.trim().isNotEmpty) {
        final q = _jpPpeSearch.toLowerCase().trim();
        return '${r.employeeName} ${r.designation} ${r.status}'.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFF25F22),
        icon: const Icon(Icons.checkroom, color: Colors.white),
        label: const Text('Request PPE / Coverall', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _openPpeRequestDialog(isStorePortal: false),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
            child: TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 18), hintText: 'Search my PPE requests by name or status...'),
              onChanged: (v) => setState(() => _jpPpeSearch = v),
            ),
          ),
          Expanded(
            child: myPpeReqs.isEmpty
                ? Center(child: Text('No PPE / Coverall requests created yet for $_loggedJpName.'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(10, 4, 10, 80),
                    itemCount: myPpeReqs.length,
                    itemBuilder: (ctx, idx) {
                      final r = myPpeReqs[idx];
                      final stColor = _ppeStatusColor(r.status);
                      final prevHist = _getEmployeeLastCollectionHistory(r.employeeId, excludeRequestId: r.id);
                      final keys = r.requestedItemKeys();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: _cardTouchStyle(r.id),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text('${r.employeeName} (${r.designation})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                                  if (r.isSentToHabshan)
                                    Container(
                                      margin: const EdgeInsets.only(right: 6),
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(4)),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.lock, size: 10, color: Colors.white),
                                          SizedBox(width: 3),
                                          Text('SENT', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(color: stColor.withOpacity(0.14), borderRadius: BorderRadius.circular(4), border: Border.all(color: stColor)),
                                    child: Text(r.status.toUpperCase(), style: TextStyle(color: stColor, fontSize: 10, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text('Date: ${_fmtPrettyDate(r.requestDate)}${r.receivingDate.isNotEmpty ? "  |  Receiving Date: ${_fmtPrettyDate(r.receivingDate)}" : ""}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: keys.map((k) {
                                  final itemSt = r.statusForKey(k);
                                  final c = _ppeStatusColor(itemSt);
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                    decoration: BoxDecoration(color: c.withOpacity(0.08), borderRadius: BorderRadius.circular(5), border: Border.all(color: c.withOpacity(0.5))),
                                    child: Text('${r.itemDisplayLabel(k)}: ${itemSt.toUpperCase()}', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: c)),
                                  );
                                }).toList(),
                              ),
                              if (r.remarks.isNotEmpty) Text('Remarks: ${r.remarks}', style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                              if (prevHist.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text('Last Collected: ${prevHist.join(" | ")}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                                ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton.icon(
                                    icon: Icon(r.isSentToHabshan ? Icons.lock : Icons.edit, size: 14),
                                    label: Text(r.isSentToHabshan ? 'Locked (Sent)' : 'Edit / Add Item', style: const TextStyle(fontSize: 11)),
                                    onPressed: () => _openPpeRequestDialog(isStorePortal: false, existingReq: r),
                                  ),
                                  const SizedBox(width: 8),
                                  if (!r.isSentToHabshan)
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                      icon: const Icon(Icons.delete, size: 14),
                                      label: const Text('Delete', style: TextStyle(fontSize: 11)),
                                      onPressed: () => _deleteJpOwnPpeRequest(r),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

// =====================================================================
// CENTRAL STORE REQUISITIONS, CATALOG, STOCK & JP LEDGERS
// =====================================================================

  Map<String, Map<String, dynamic>> _getPreviousPendingCentralItems() {
    final Map<String, Map<String, dynamic>> pendingMap = {};
    for (var req in requisitions) {
      for (var line in req.items) {
        final shortQty = line.reqQty - line.receivedQty;
        if (shortQty > 0) {
          pendingMap.putIfAbsent(
            line.itemId,
            () => {'itemId': line.itemId, 'itemName': line.itemName, 'uom': line.uom, 'reqQty': 0.0, 'receivedQty': 0.0, 'pendingQty': 0.0, 'lastReqNo': req.reqNo},
          );
          pendingMap[line.itemId]!['reqQty'] = (pendingMap[line.itemId]!['reqQty'] as double) + line.reqQty;
          pendingMap[line.itemId]!['receivedQty'] = (pendingMap[line.itemId]!['receivedQty'] as double) + line.receivedQty;
          pendingMap[line.itemId]!['pendingQty'] = (pendingMap[line.itemId]!['pendingQty'] as double) + shortQty;
          pendingMap[line.itemId]!['lastReqNo'] = req.reqNo;
        }
      }
    }
    return pendingMap;
  }

  List<Map<String, dynamic>> _getPendingSentOutItems({String? excludeReqId}) {
    final List<Map<String, dynamic>> list = [];
    for (var req in requisitions) {
      if (excludeReqId != null && req.id == excludeReqId) continue;
      for (var s in req.sentItems) {
        if (!s.isReturned) list.add({'req': req, 'sent': s});
      }
    }
    return list;
  }

  void _markSentOutItemReturned(MaterialRequisition sourceReq, SentOutItem sentItem) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    setState(() {
      sentItem.isReturned = true;
      sentItem.returnedDate = today;
      sourceReq.updatedAt = DateTime.now().toIso8601String();
      for (var r in requisitions) {
        bool touched = false;
        for (var rl in r.returnRequests) {
          if (rl.sentItemId == sentItem.id && !rl.isReturnedBack) {
            rl.isReturnedBack = true;
            touched = true;
          }
        }
        if (touched) r.updatedAt = DateTime.now().toIso8601String();
      }
    });
    _saveData();
    _syncWithCloud(silent: true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${sentItem.itemName} marked as Returned!')));
    }
  }

  Widget _buildRequisitionsScreen() {
    final isDesktop = MediaQuery.of(context).size.width > 700;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFF25F22),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Central Requisition', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _openRequisitionDialog(isDesktop: isDesktop),
      ),
      body: requisitions.isEmpty
          ? const Center(child: Text('No Central Store Requisition Found.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 80),
              itemCount: requisitions.length,
              itemBuilder: (ctx, idx) {
                final req = requisitions[requisitions.length - 1 - idx];
                double totalReq = req.items.fold(0.0, (sum, i) => sum + i.reqQty);
                double totalRec = req.items.fold(0.0, (sum, i) => sum + i.receivedQty);
                Color stColor = req.status == 'Received' ? Colors.green : (req.status == 'Partial' ? Colors.blue : Colors.orange);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: _cardTouchStyle(req.id),
                  child: ExpansionTile(
                    onExpansionChanged: (_) => _toggleTouch(req.id),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Req #: ${req.reqNo}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Chip(label: Text(req.status, style: TextStyle(color: stColor, fontSize: 10, fontWeight: FontWeight.bold)), backgroundColor: stColor.withOpacity(0.12)),
                      ],
                    ),
                    subtitle: Text(
                      'Date: ${_fmtPrettyDate(req.date)} | Target: ${req.targetStore}\n'
                      'Items: ${req.items.length} (Req: ${_fmtQty(totalReq)} / Rec: ${_fmtQty(totalRec)})'
                      '${req.sentItems.isNotEmpty ? " | Sent Out: ${req.sentItems.length}" : ""}'
                      '${req.returnRequests.isNotEmpty ? " | Return Req: ${req.returnRequests.length}" : ""}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    children: [
                      const Divider(height: 1),
                      ...req.items.map((line) {
                        final shortQty = (line.reqQty - line.receivedQty).clamp(0.0, double.infinity);
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(line.itemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  Text('Previous Balance: ${line.prevStock} ${line.uom}${shortQty > 0 ? " | Short/Pending: ${_fmtQty(shortQty)} ${line.uom}" : ""}', style: TextStyle(fontSize: 10, color: shortQty > 0 ? Colors.red.shade700 : Colors.blueGrey)),
                                  if (line.itemRemarks.isNotEmpty)
                                    Text('Details: ${line.itemRemarks}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Color(0xFF0B2545))),
                                ]),
                              ),
                              Text('Req: ${_fmtQty(line.reqQty)} ${line.uom}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF0B2545))),
                              const SizedBox(width: 8),
                              Text('Rec: ${_fmtQty(line.receivedQty)} ${line.uom}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: line.receivedQty >= line.reqQty ? Colors.green : Colors.orange.shade800)),
                            ],
                          ),
                        );
                      }),
                      if (req.sentItems.isNotEmpty) ...[
                        const Divider(height: 1),
                        Container(
                          width: double.infinity,
                          color: const Color(0xFFEFF6FF),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Items / Machines Sent Out With This Request:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF0B2545))),
                              const SizedBox(height: 4),
                              ...req.sentItems.map((s) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                            Text('• ${s.itemName} (${_fmtQty(s.qty)} ${s.uom})${s.serialNo.isNotEmpty ? " [Sr: ${s.serialNo}]" : ""}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                            Text('Sent: ${_fmtPrettyDate(s.sentDate)} | Work/Purpose: ${s.purpose}${s.remarks.isNotEmpty ? " | Note: ${s.remarks}" : ""}', style: const TextStyle(fontSize: 10, color: Colors.black54)),
                                          ]),
                                        ),
                                        s.isReturned
                                            ? Chip(label: Text('Returned (${_fmtPrettyDate(s.returnedDate)})', style: const TextStyle(fontSize: 9, color: Colors.green, fontWeight: FontWeight.bold)), backgroundColor: Colors.green.withOpacity(0.12))
                                            : OutlinedButton.icon(icon: const Icon(Icons.assignment_return, size: 13, color: Colors.teal), label: const Text('Mark Returned', style: TextStyle(fontSize: 10, color: Colors.teal)), onPressed: () => _markSentOutItemReturned(req, s)),
                                      ],
                                    ),
                                  )),
                            ],
                          ),
                        ),
                      ],
                      if (req.returnRequests.isNotEmpty) ...[
                        const Divider(height: 1),
                        Container(
                          width: double.infinity,
                          color: const Color(0xFFFFF7ED),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Return Requested (Previously Sent Items):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFFB45309))),
                              const SizedBox(height: 4),
                              ...req.returnRequests.map((rl) => Padding(
                                    padding: const EdgeInsets.only(bottom: 3),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(child: Text('• ${rl.itemName} (${_fmtQty(rl.qty)} ${rl.uom})${rl.serialNo.isNotEmpty ? " [Sr: ${rl.serialNo}]" : ""}\n  Sent on ${_fmtPrettyDate(rl.sentDate)} for ${rl.purpose} (Ref: ${rl.sourceReqNo})', style: const TextStyle(fontSize: 10))),
                                        Text(rl.isReturnedBack ? 'Returned' : 'Return Pending', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: rl.isReturnedBack ? Colors.green : Colors.deepOrange)),
                                      ],
                                    ),
                                  )),
                            ],
                          ),
                        ),
                      ],
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Wrap(
                          spacing: 6,
                          alignment: WrapAlignment.end,
                          children: [
                            OutlinedButton.icon(icon: const Icon(Icons.table_chart, size: 14, color: Colors.green), label: const Text('Excel (.xlsx)', style: TextStyle(fontSize: 11, color: Colors.green)), onPressed: () => _exportRequisitionDoc(req, isPdf: false)),
                            OutlinedButton.icon(icon: const Icon(Icons.picture_as_pdf, size: 14, color: Colors.red), label: const Text('PDF', style: TextStyle(fontSize: 11, color: Colors.red)), onPressed: () => _exportRequisitionDoc(req, isPdf: true)),
                            ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545)), icon: const Icon(Icons.check, size: 14, color: Colors.white), label: const Text('Receive Goods', style: TextStyle(fontSize: 11, color: Colors.white)), onPressed: () => _openRequisitionReceiveDialog(req)),
                            IconButton(icon: const Icon(Icons.edit, size: 16, color: Colors.blue), tooltip: 'Edit Requisition', onPressed: () => _openRequisitionDialog(existingReq: req, isDesktop: isDesktop)),
                            IconButton(icon: const Icon(Icons.delete, size: 16, color: Colors.red), tooltip: 'Delete Requisition', onPressed: () => _deleteRequisition(req)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Future<SentOutItem?> _openAddSentOutItemDialog(BuildContext parentCtx, String defaultDate) async {
    final nameCtrl = TextEditingController();
    final serialCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final purposeCtrl = TextEditingController(text: 'Repair');
    final remarksCtrl = TextEditingController();
    String selectedUom = 'Pcs';
    String selectedItemId = '';
    String sentDate = defaultDate;
    String err = '';
    final purposes = ['Repair', 'Calibration', 'Servicing', 'Replacement', 'Return to Store'];

    return showDialog<SentOutItem>(
      context: parentCtx,
      builder: (sCtx) => StatefulBuilder(
        builder: (context, setSState) => AlertDialog(
          title: const Text('Send Machine / Tool / Item Out', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: TextField(controller: nameCtrl, autofocus: true, decoration: InputDecoration(labelText: 'Machine / Tool / Item Name *', hintText: 'e.g. Welding Machine 400A', errorText: err.isNotEmpty ? err : null))),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Pick from Catalog',
                      icon: const Icon(Icons.list_alt, color: Color(0xFF0B2545)),
                      onPressed: () async {
                        String catSearch = '';
                        final picked = await showDialog<CatalogItem>(
                          context: sCtx,
                          builder: (pCtx) => StatefulBuilder(
                            builder: (_, setPState) {
                              final list = _filterCatalog(catSearch);
                              return AlertDialog(
                                title: const Text('Select From Catalog', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                                content: SizedBox(
                                  width: 340,
                                  height: 320,
                                  child: Column(
                                    children: [
                                      TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 16), hintText: 'Search catalog...'), onChanged: (v) => setPState(() => catSearch = v)),
                                      const SizedBox(height: 6),
                                      Expanded(
                                        child: ListView.builder(
                                          itemCount: list.length,
                                          itemBuilder: (_, idx) {
                                            final c = list[idx];
                                            return ListTile(dense: true, title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), subtitle: Text('${c.category} | ${c.uom}', style: const TextStyle(fontSize: 10)), onTap: () => Navigator.pop(pCtx, c));
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                actions: [TextButton(onPressed: () => Navigator.pop(pCtx, null), child: const Text('Cancel'))],
                              );
                            },
                          ),
                        );
                        if (picked != null) {
                          setSState(() {
                            nameCtrl.text = picked.name;
                            selectedItemId = picked.id;
                            selectedUom = picked.uom;
                            err = '';
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    SizedBox(width: 85, child: TextField(controller: qtyCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), textAlign: TextAlign.center, decoration: const InputDecoration(labelText: 'Qty *'))),
                    const SizedBox(width: 8),
                    Expanded(child: DropdownButtonFormField<String>(value: commonUoms.contains(selectedUom) ? selectedUom : commonUoms.first, decoration: const InputDecoration(labelText: 'UOM'), items: commonUoms.map((u) => DropdownMenuItem(value: u, child: Text(u, style: const TextStyle(fontSize: 12)))).toList(), onChanged: (v) => setSState(() => selectedUom = v!))),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(controller: serialCtrl, decoration: const InputDecoration(labelText: 'Serial / Tag No (Optional)', hintText: 'e.g. SN-4021')),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sent Date: ${_fmtPrettyDate(sentDate)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    TextButton.icon(icon: const Icon(Icons.calendar_today, size: 14), label: const Text('Change Date', style: TextStyle(fontSize: 11)), onPressed: () async { final d = await showDatePicker(context: sCtx, initialDate: DateTime.tryParse(sentDate) ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035)); if (d != null) setSState(() => sentDate = DateFormat('yyyy-MM-dd').format(d)); }),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('Quick Purpose / Work:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                const SizedBox(height: 4),
                Wrap(spacing: 5, runSpacing: 4, children: purposes.map((p) => ActionChip(label: Text(p, style: const TextStyle(fontSize: 10)), onPressed: () => setSState(() => purposeCtrl.text = p))).toList()),
                const SizedBox(height: 6),
                TextField(controller: purposeCtrl, decoration: const InputDecoration(labelText: 'Purpose / Work Description *', hintText: 'e.g. Motor Repair / Calibration')),
                const SizedBox(height: 8),
                TextField(controller: remarksCtrl, decoration: const InputDecoration(labelText: 'Extra Remarks (Optional)', hintText: 'Any condition or driver note')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(sCtx, null), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545), foregroundColor: Colors.white),
              onPressed: () {
                final n = nameCtrl.text.trim();
                final p = purposeCtrl.text.trim();
                final q = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                if (n.isEmpty || p.isEmpty || q <= 0) {
                  setSState(() => err = n.isEmpty ? 'Item/Machine name is required.' : 'Enter valid qty & purpose.');
                  return;
                }
                Navigator.pop(sCtx, SentOutItem(id: const Uuid().v4(), itemId: selectedItemId, itemName: n, serialNo: serialCtrl.text.trim(), uom: selectedUom, qty: q, sentDate: sentDate, purpose: p, remarks: remarksCtrl.text.trim()));
              },
              child: const Text('Add to Request'),
            ),
          ],
        ),
      ),
    );
  }

  void _openRequisitionDialog({MaterialRequisition? existingReq, required bool isDesktop}) async {
    final bool isEdit = existingReq != null;
    if (isEdit && !await _authenticateStoreKeeper()) return;

    final targetCtrl = TextEditingController(text: isEdit ? existingReq.targetStore : 'Habshan Central Warehouse');
    final remarksCtrl = TextEditingController(text: isEdit ? existingReq.remarks : '');
    String reqDate = isEdit ? existingReq.date : DateFormat('yyyy-MM-dd').format(DateTime.now());

    final Map<String, bool> checkedMap = {};
    final Map<String, TextEditingController> reqQtyCtrls = {};
    final Map<String, TextEditingController> prevStockCtrls = {};
    final Map<String, TextEditingController> itemRemCtrls = {};
    final Map<String, String> uomMap = {};

    for (var catItem in catalog) {
      checkedMap[catItem.id] = false;
      reqQtyCtrls[catItem.id] = TextEditingController(text: '1');
      prevStockCtrls[catItem.id] = TextEditingController(text: _getItemCurrentStock(catItem.id).toString());
      itemRemCtrls[catItem.id] = TextEditingController();
      uomMap[catItem.id] = catItem.uom;
    }

    final List<SentOutItem> currentSentItems = isEdit ? existingReq.sentItems.map((s) => SentOutItem.fromMap(s.toMap())).toList() : [];
    final List<ReturnRequestLine> currentReturnRequests = isEdit ? existingReq.returnRequests.map((r) => ReturnRequestLine.fromMap(r.toMap())).toList() : [];

    if (isEdit) {
      for (var line in existingReq.items) {
        checkedMap[line.itemId] = true;
        reqQtyCtrls.putIfAbsent(line.itemId, () => TextEditingController()).text = line.reqQty.toString();
        prevStockCtrls.putIfAbsent(line.itemId, () => TextEditingController()).text = line.prevStock.toString();
        itemRemCtrls.putIfAbsent(line.itemId, () => TextEditingController()).text = line.itemRemarks;
        uomMap[line.itemId] = line.uom;
      }
    }

    final pendingPrevMap = isEdit ? <String, Map<String, dynamic>>{} : _getPreviousPendingCentralItems();
    final pendingPrevList = pendingPrevMap.values.toList();
    final pendingSentList = _getPendingSentOutItems(excludeReqId: isEdit ? existingReq.id : null);

    String qSearch = '';
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setDState) {
            final displayList = _filterCatalog(qSearch);
            final selectedCount = checkedMap.values.where((v) => v).length;
            final totalActionCount = selectedCount + currentSentItems.length + currentReturnRequests.length;
            return Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B2545),
                foregroundColor: Colors.white,
                title: Text(isEdit ? 'Edit Central Requisition' : 'New Central Requisition', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                actions: [Center(child: Container(margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFF25F22), borderRadius: BorderRadius.circular(16)), child: Text('Req: $selectedCount | Out: ${currentSentItems.length} | Ret: ${currentReturnRequests.length}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))))],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                      child: Column(
                        children: [
                          TextField(controller: targetCtrl, decoration: const InputDecoration(labelText: 'Target Central Store *', hintText: 'Enter target warehouse name')),
                          const SizedBox(height: 6),
                          if (pendingSentList.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              decoration: BoxDecoration(color: const Color(0xFFECFDF5), border: Border.all(color: Colors.teal), borderRadius: BorderRadius.circular(8)),
                              child: ExpansionTile(
                                initiallyExpanded: true,
                                tilePadding: const EdgeInsets.symmetric(horizontal: 10),
                                title: Text('Previously Sent Items - Pending Return (${pendingSentList.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.teal)),
                                subtitle: const Text('Tap "+ Request Return" to ask for these sent machines/tools back', style: TextStyle(fontSize: 10, color: Colors.black54)),
                                trailing: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                                  icon: const Icon(Icons.assignment_return, size: 14),
                                  label: const Text('Request All', style: TextStyle(fontSize: 10)),
                                  onPressed: () {
                                    setDState(() {
                                      for (var entry in pendingSentList) {
                                        final srcReq = entry['req'] as MaterialRequisition;
                                        final sent = entry['sent'] as SentOutItem;
                                        if (!currentReturnRequests.any((r) => r.sentItemId == sent.id)) {
                                          currentReturnRequests.add(ReturnRequestLine(sentItemId: sent.id, sourceReqId: srcReq.id, sourceReqNo: srcReq.reqNo, itemName: sent.itemName, serialNo: sent.serialNo, uom: sent.uom, qty: sent.qty, sentDate: sent.sentDate, purpose: sent.purpose, remarks: sent.remarks));
                                        }
                                      }
                                    });
                                  },
                                ),
                                children: [
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxHeight: 115),
                                    child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: pendingSentList.length,
                                      itemBuilder: (_, idx) {
                                        final srcReq = pendingSentList[idx]['req'] as MaterialRequisition;
                                        final sent = pendingSentList[idx]['sent'] as SentOutItem;
                                        final isAdded = currentReturnRequests.any((r) => r.sentItemId == sent.id);
                                        return ListTile(
                                          dense: true,
                                          visualDensity: VisualDensity.compact,
                                          title: Text('${sent.itemName} (${_fmtQty(sent.qty)} ${sent.uom})${sent.serialNo.isNotEmpty ? " [Sr: ${sent.serialNo}]" : ""}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                          subtitle: Text('Sent: ${_fmtPrettyDate(sent.sentDate)} | For: ${sent.purpose} | Ref: ${srcReq.reqNo}', style: const TextStyle(fontSize: 10)),
                                          trailing: OutlinedButton(
                                            onPressed: () {
                                              setDState(() {
                                                if (isAdded) {
                                                  currentReturnRequests.removeWhere((r) => r.sentItemId == sent.id);
                                                } else {
                                                  currentReturnRequests.add(ReturnRequestLine(sentItemId: sent.id, sourceReqId: srcReq.id, sourceReqNo: srcReq.reqNo, itemName: sent.itemName, serialNo: sent.serialNo, uom: sent.uom, qty: sent.qty, sentDate: sent.sentDate, purpose: sent.purpose, remarks: sent.remarks));
                                                }
                                              });
                                            },
                                            child: Text(isAdded ? 'Added (Remove)' : '+ Request Return', style: TextStyle(fontSize: 10, color: isAdded ? Colors.green : Colors.teal, fontWeight: FontWeight.bold)),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: const Color(0xFFEFF6FF), border: Border.all(color: Colors.blueAccent), borderRadius: BorderRadius.circular(8)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text('Sending Out (Machines / Tools): ${currentSentItems.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0B2545)))),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4)),
                                      icon: const Icon(Icons.send, size: 13),
                                      label: const Text('+ Send Tool / Machine', style: TextStyle(fontSize: 11)),
                                      onPressed: () async {
                                        final newSent = await _openAddSentOutItemDialog(ctx, reqDate);
                                        if (newSent != null) setDState(() => currentSentItems.add(newSent));
                                      },
                                    ),
                                  ],
                                ),
                                if (currentSentItems.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxHeight: 90),
                                    child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: currentSentItems.length,
                                      itemBuilder: (_, idx) {
                                        final s = currentSentItems[idx];
                                        return Row(
                                          children: [
                                            Expanded(child: Text('• ${s.itemName} (${_fmtQty(s.qty)} ${s.uom})${s.serialNo.isNotEmpty ? " [Sr: ${s.serialNo}]" : ""} — ${_fmtPrettyDate(s.sentDate)} (${s.purpose})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                                            IconButton(constraints: const BoxConstraints(minWidth: 28, minHeight: 28), padding: EdgeInsets.zero, icon: const Icon(Icons.close, size: 16, color: Colors.red), onPressed: () => setDState(() => currentSentItems.removeAt(idx))),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (!isEdit && pendingPrevList.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              decoration: BoxDecoration(color: const Color(0xFFFFF7ED), border: Border.all(color: const Color(0xFFF25F22)), borderRadius: BorderRadius.circular(8)),
                              child: ExpansionTile(
                                initiallyExpanded: false,
                                tilePadding: const EdgeInsets.symmetric(horizontal: 10),
                                title: Text('Previous Short / Pending Items (${pendingPrevList.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFB45309))),
                                subtitle: const Text('Items not received or received short in earlier requisitions', style: TextStyle(fontSize: 10, color: Colors.black54)),
                                trailing: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF25F22), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                                  icon: const Icon(Icons.playlist_add, size: 14),
                                  label: const Text('Add All Pending', style: TextStyle(fontSize: 10)),
                                  onPressed: () {
                                    setDState(() {
                                      for (var p in pendingPrevList) {
                                        final id = p['itemId'] as String;
                                        final pend = (p['pendingQty'] as double);
                                        checkedMap[id] = true;
                                        reqQtyCtrls.putIfAbsent(id, () => TextEditingController()).text = pend.toStringAsFixed(pend % 1 == 0 ? 0 : 1);
                                      }
                                    });
                                  },
                                ),
                                children: [
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxHeight: 110),
                                    child: ListView.builder(
                                      shrinkWrap: true,
                                      itemCount: pendingPrevList.length,
                                      itemBuilder: (_, idx) {
                                        final p = pendingPrevList[idx];
                                        final id = p['itemId'] as String;
                                        final pend = p['pendingQty'] as double;
                                        final isAdded = checkedMap[id] == true;
                                        return ListTile(
                                          dense: true,
                                          visualDensity: VisualDensity.compact,
                                          title: Text('${p['itemName']} (Pending: ${_fmtQty(pend)} ${p['uom']})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                          subtitle: Text('Req: ${p['reqQty']} | Rec: ${p['receivedQty']} | Ref: ${p['lastReqNo']}', style: const TextStyle(fontSize: 10)),
                                          trailing: OutlinedButton(onPressed: () { setDState(() { checkedMap[id] = true; reqQtyCtrls.putIfAbsent(id, () => TextEditingController()).text = pend.toStringAsFixed(pend % 1 == 0 ? 0 : 1); }); }, child: Text(isAdded ? 'Added' : '+ Add', style: TextStyle(fontSize: 10, color: isAdded ? Colors.green : const Color(0xFF0B2545)))),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 18), hintText: 'Search material to request by name or category...'), onChanged: (v) => setDState(() => qSearch = v)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: displayList.isEmpty
                          ? const Center(child: Text('No matching material found.'))
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              itemCount: displayList.length,
                              separatorBuilder: (_, __) => const Divider(height: 1),
                              itemBuilder: (ctx, idx) {
                                final item = displayList[idx];
                                final isChecked = checkedMap[item.id] ?? false;
                                final reqCtrl = reqQtyCtrls[item.id]!;
                                final prevCtrl = prevStockCtrls[item.id]!;
                                final itemRemCtrl = itemRemCtrls[item.id]!;
                                final selectedUom = uomMap[item.id] ?? item.uom;
                                final prevPend = pendingPrevMap[item.id];

                                return Container(
                                  margin: const EdgeInsets.symmetric(vertical: 2),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  decoration: BoxDecoration(color: isChecked ? const Color(0xFFFFF7ED) : Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: isChecked ? const Color(0xFFF25F22) : Colors.black12)),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      InkWell(
                                        onTap: () => setDState(() => checkedMap[item.id] = !isChecked),
                                        child: Row(
                                          children: [
                                            Checkbox(value: isChecked, onChanged: (v) => setDState(() => checkedMap[item.id] = v ?? false)),
                                            Expanded(
                                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                                Text(item.name, style: TextStyle(fontWeight: isChecked ? FontWeight.bold : FontWeight.w500, fontSize: 13)),
                                                Text('${item.category} | UOM: ${item.uom}', style: const TextStyle(fontSize: 10, color: Colors.black54)),
                                                if (prevPend != null) Text('Previous Short/Pending: ${prevPend['pendingQty']} ${prevPend['uom']} (${prevPend['lastReqNo']})', style: const TextStyle(fontSize: 10, color: Colors.red, fontWeight: FontWeight.bold)),
                                              ]),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isChecked) ...[
                                        const SizedBox(height: 4),
                                        Padding(
                                          padding: const EdgeInsets.only(left: 12),
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Row(
                                              children: [
                                                const Text('Req Qty: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B2545))),
                                                IconButton(constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero, icon: const Icon(Icons.remove_circle, size: 22, color: Colors.red), onPressed: () { double q = double.tryParse(reqCtrl.text) ?? 1; if (q > 1) { reqCtrl.text = (q - 1).toStringAsFixed(0); setDState(() {}); } }),
                                                SizedBox(width: 78, child: TextField(controller: reqCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8)))),
                                                IconButton(constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero, icon: const Icon(Icons.add_circle, size: 22, color: Colors.green), onPressed: () { double q = double.tryParse(reqCtrl.text) ?? 0; reqCtrl.text = (q + 1).toStringAsFixed(0); setDState(() {}); }),
                                                const SizedBox(width: 8),
                                                DropdownButton<String>(value: commonUoms.contains(selectedUom) ? selectedUom : commonUoms.first, items: commonUoms.map((u) => DropdownMenuItem(value: u, child: Text(u, style: const TextStyle(fontSize: 12)))).toList(), onChanged: (v) => setDState(() => uomMap[item.id] = v!)),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Padding(
                                          padding: const EdgeInsets.only(left: 12, bottom: 4),
                                          child: Row(children: [const Text('Previous Store Balance: ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), SizedBox(width: 82, child: TextField(controller: prevCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.blue), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 7)))), const SizedBox(width: 6), Text(selectedUom, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))]),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(left: 12, right: 4, bottom: 2),
                                          child: TextField(
                                            controller: itemRemCtrl,
                                            style: const TextStyle(fontSize: 11.5),
                                            decoration: const InputDecoration(
                                              isDense: true,
                                              labelText: 'Item Details / Remarks (Optional)',
                                              hintText: 'Enter specification, size, brand, or urgent note',
                                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white, border: const Border(top: BorderSide(color: Colors.black12)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, -2))]),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(controller: remarksCtrl, decoration: const InputDecoration(labelText: 'General Remarks', hintText: 'Optional notes')),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text('Req: $selectedCount | Out: ${currentSentItems.length} | Ret: ${currentReturnRequests.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF0B2545)))),
                              Row(
                                children: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                  const SizedBox(width: 6),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF25F22), foregroundColor: Colors.white),
                                    onPressed: () {
                                      final List<RequisitionLine> lines = [];
                                      for (var item in catalog) {
                                        if (checkedMap[item.id] == true) {
                                          double q = double.tryParse(reqQtyCtrls[item.id]?.text ?? '0') ?? 0;
                                          double pStock = double.tryParse(prevStockCtrls[item.id]?.text ?? '0') ?? 0;
                                          if (q > 0) {
                                            double existingRec = isEdit ? (existingReq.items.where((x) => x.itemId == item.id).firstOrNull?.receivedQty ?? 0.0) : 0.0;
                                            lines.add(RequisitionLine(
                                              itemId: item.id,
                                              itemName: item.name,
                                              uom: uomMap[item.id] ?? item.uom,
                                              prevStock: pStock,
                                              reqQty: q,
                                              receivedQty: existingRec,
                                              itemRemarks: itemRemCtrls[item.id]?.text.trim() ?? '',
                                            ));
                                          }
                                        }
                                      }
                                      if (lines.isEmpty && currentSentItems.isEmpty && currentReturnRequests.isEmpty) {
                                        ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Please select/add at least 1 item, sent machine, or return request.')));
                                        return;
                                      }
                                      setState(() {
                                        if (isEdit) {
                                          existingReq.targetStore = targetCtrl.text.trim();
                                          existingReq.remarks = remarksCtrl.text.trim();
                                          existingReq.items = lines;
                                          existingReq.sentItems = currentSentItems;
                                          existingReq.returnRequests = currentReturnRequests;
                                          existingReq.updatedAt = DateTime.now().toIso8601String();
                                        } else {
                                          requisitions.add(MaterialRequisition(id: const Uuid().v4(), reqNo: 'REQ-${DateFormat('yyMMdd').format(DateTime.now())}-${requisitions.length + 1}', date: reqDate, targetStore: targetCtrl.text.trim(), remarks: remarksCtrl.text.trim(), items: lines, sentItems: currentSentItems, returnRequests: currentReturnRequests, updatedAt: DateTime.now().toIso8601String()));
                                        }
                                      });
                                      _saveData();
                                      _syncWithCloud(silent: true);
                                      Navigator.pop(ctx);
                                    },
                                    child: Text(isEdit ? 'Update ($totalActionCount)' : 'Submit ($totalActionCount)'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openRequisitionReceiveDialog(MaterialRequisition req) {
    final Map<String, TextEditingController> recCtrls = {for (var l in req.items) l.itemId: TextEditingController(text: l.receivedQty > 0 ? l.receivedQty.toString() : l.reqQty.toString())};
    final Map<String, bool> retBackMap = {for (var r in req.returnRequests) r.sentItemId: r.isReturnedBack};
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setDState) => Scaffold(
            appBar: AppBar(
              backgroundColor: const Color(0xFF0B2545),
              foregroundColor: Colors.white,
              title: Text('Receive Goods - ${req.reqNo}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              actions: [Center(child: Container(margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFF25F22), borderRadius: BorderRadius.circular(16)), child: Text('Items: ${req.items.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))))],
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(10),
                      children: [
                        if (req.items.isEmpty && req.returnRequests.isEmpty)
                          const Padding(padding: EdgeInsets.all(16), child: Text('No items requested to receive here. Use "Mark Returned" on sent items when they come back.')),
                        ...req.items.map((line) {
                          final ctrl = recCtrls[line.itemId]!;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.black12)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(line.itemName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                Text('Requested: ${line.reqQty} ${line.uom}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                                if (line.itemRemarks.isNotEmpty)
                                  Text('Details: ${line.itemRemarks}', style: const TextStyle(fontSize: 11, color: Color(0xFF0B2545))),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Text('Received Qty: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                    IconButton(constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero, icon: const Icon(Icons.remove_circle, size: 22, color: Colors.red), onPressed: () { double cur = double.tryParse(ctrl.text) ?? 0; if (cur > 0) { ctrl.text = (cur - 1).toStringAsFixed(0); setDState(() {}); } }),
                                    SizedBox(width: 78, child: TextField(controller: ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8)))),
                                    IconButton(constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero, icon: const Icon(Icons.add_circle, size: 22, color: Colors.green), onPressed: () { double cur = double.tryParse(ctrl.text) ?? 0; ctrl.text = (cur + 1).toStringAsFixed(0); setDState(() {}); }),
                                    const SizedBox(width: 6),
                                    Text(line.uom, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                        if (req.returnRequests.isNotEmpty) ...[
                          const Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('Previously Sent Items Requested Back:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.teal))),
                          ...req.returnRequests.map((rl) => Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.teal)),
                                child: CheckboxListTile(value: retBackMap[rl.sentItemId] ?? false, onChanged: (v) => setDState(() => retBackMap[rl.sentItemId] = v ?? false), title: Text('${rl.itemName} (${_fmtQty(rl.qty)} ${rl.uom})${rl.serialNo.isNotEmpty ? " [Sr: ${rl.serialNo}]" : ""}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), subtitle: Text('Sent on ${_fmtPrettyDate(rl.sentDate)} for ${rl.purpose} (${rl.sourceReqNo})', style: const TextStyle(fontSize: 11))),
                              )),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white, border: const Border(top: BorderSide(color: Colors.black12)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, -2))]),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545), foregroundColor: Colors.white),
                          onPressed: () {
                            bool allFull = req.items.isNotEmpty || req.returnRequests.isNotEmpty;
                            bool anyRec = false;
                            final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
                            setState(() {
                              for (var line in req.items) {
                                double rec = double.tryParse(recCtrls[line.itemId]?.text ?? '0') ?? 0.0;
                                double delta = rec - line.receivedQty;
                                if (delta > 0) {
                                  transactions.add(StoreTx(id: const Uuid().v4(), type: 'RECEIVE', itemId: line.itemId, itemName: line.itemName, category: '', uom: line.uom, qty: delta, date: today, sourceOrPerson: req.targetStore, remarks: 'Received ${req.reqNo}', requisitionId: req.id, updatedAt: DateTime.now().toIso8601String()));
                                }
                                line.receivedQty = rec;
                                if (rec < line.reqQty) allFull = false;
                                if (rec > 0) anyRec = true;
                              }
                              for (var rl in req.returnRequests) {
                                if (retBackMap[rl.sentItemId] == true) {
                                  anyRec = true;
                                  if (!rl.isReturnedBack) {
                                    rl.isReturnedBack = true;
                                    for (var srcReq in requisitions) {
                                      for (var s in srcReq.sentItems) {
                                        if (s.id == rl.sentItemId) {
                                          s.isReturned = true;
                                          s.returnedDate = today;
                                          srcReq.updatedAt = DateTime.now().toIso8601String();
                                        }
                                      }
                                    }
                                  }
                                } else {
                                  allFull = false;
                                }
                              }
                              req.status = allFull ? 'Received' : (anyRec ? 'Partial' : 'Sent');
                              req.updatedAt = DateTime.now().toIso8601String();
                            });
                            _saveData();
                            _syncWithCloud(silent: true);
                            Navigator.pop(ctx);
                          },
                          child: const Text('Confirm Receipt'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _deleteRequisition(MaterialRequisition req) async {
    if (!await _authenticateStoreKeeper()) return;
    setState(() {
      requisitions.removeWhere((r) => r.id == req.id);
      deletedReqIds.add(req.id);
      recycleBin.insert(0, TrashItem(id: req.id, type: 'REQUISITION', title: 'Central Requisition: ${req.reqNo}', subtitle: 'Target: ${req.targetStore} | Date: ${req.date}', deletedAt: DateTime.now().toIso8601String(), rawData: req.toMap()));
    });
    _saveData();
    _syncWithCloud(silent: true);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Requisition moved to Recycle Bin.')));
  }

  Future<void> _exportRequisitionDoc(MaterialRequisition req, {required bool isPdf}) async {
    final dir = await _promptFolderSelection();
    if (dir == null) return;
    final nowStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final reqDatePretty = _fmtPrettyDate(req.date);

    final List<_ExportSection> sections = [];
    if (req.items.isNotEmpty) {
      final List<List<String>> rows = [];
      for (int i = 0; i < req.items.length; i++) {
        final l = req.items[i];
        final recDate = l.receivedQty > 0 ? _findReceivingDateForLine(req, l) : '';
        final statusStr = _calcCentralLineStatus(req, l);
        rows.add(['${i + 1}', reqDatePretty, l.itemName.toUpperCase(), '${_fmtQty(l.reqQty)} ${l.uom}', l.receivedQty > 0 ? '${_fmtQty(l.receivedQty)} ${l.uom}' : '', recDate, l.itemRemarks, statusStr]);
      }
      sections.add(_ExportSection(
        title: req.sentItems.isEmpty && req.returnRequests.isEmpty ? '' : 'MATERIAL REQUISITION ITEMS',
        headers: const ['Sr. No.', 'Requesting Date', 'Item Name', 'Required Qty', 'Receiving Qty', 'Receiving Date', 'Details / Remarks', 'Status'],
        rows: rows,
        colWidths: const [8, 15, 36, 14, 14, 15, 24, 16],
        leftAlignCols: const {2, 6},
      ));
    }

    if (req.sentItems.isNotEmpty) {
      final List<List<String>> sentRows = [];
      for (int i = 0; i < req.sentItems.length; i++) {
        final s = req.sentItems[i];
        sentRows.add(['${i + 1}', _fmtPrettyDate(s.sentDate), '${s.itemName.toUpperCase()}${s.serialNo.isNotEmpty ? " (SR: ${s.serialNo})" : ""}', '${_fmtQty(s.qty)} ${s.uom}', s.purpose, s.remarks, s.isReturned ? 'Returned (${_fmtPrettyDate(s.returnedDate)})' : 'Pending Return']);
      }
      sections.add(_ExportSection(title: 'ITEMS / MACHINES SENT OUT WITH THIS REQUEST', headers: const ['Sr. No.', 'Sent Date', 'Item / Machine Name', 'Sent Qty', 'Purpose / Work', 'Remarks', 'Status'], rows: sentRows, colWidths: const [9, 16, 42, 14, 22, 18, 18], leftAlignCols: const {2, 4, 5}));
    }

    if (req.returnRequests.isNotEmpty) {
      final List<List<String>> retRows = [];
      for (int i = 0; i < req.returnRequests.length; i++) {
        final rl = req.returnRequests[i];
        retRows.add(['${i + 1}', _fmtPrettyDate(rl.sentDate), '${rl.itemName.toUpperCase()}${rl.serialNo.isNotEmpty ? " (SR: ${rl.serialNo})" : ""}', '${_fmtQty(rl.qty)} ${rl.uom}', rl.purpose, rl.sourceReqNo, rl.isReturnedBack ? 'Returned' : 'Please Return']);
      }
      sections.add(_ExportSection(title: 'RETURN REQUESTED (PREVIOUSLY SENT ITEMS)', headers: const ['Sr. No.', 'Sent Date', 'Item / Machine Name', 'Qty', 'Purpose / Work', 'Ref Req #', 'Status'], rows: retRows, colWidths: const [9, 16, 42, 14, 22, 18, 18], leftAlignCols: const {2, 4}));
    }

    final title = 'SAARI GENERAL STORE - MATERIAL REQUISITION (${req.reqNo})';
    final sub = 'Req No: ${req.reqNo}   |   Request Date: $reqDatePretty   |   Target Store: ${req.targetStore}   |   Status: ${req.status}';

    if (!isPdf) {
      final file = await _generateProfessionalExcel(dir: dir, fileName: 'Req_${req.reqNo}_$nowStr.xlsx', sheetName: 'Requisition', reportTitle: title, reportSubtitle: sub, sections: sections);
      _showExportSuccessDialog('Excel (.xlsx) Exported Successfully', file.path);
    } else {
      final file = await _generateProfessionalPdf(dir: dir, fileName: 'Req_${req.reqNo}_$nowStr.pdf', reportTitle: title, reportSubtitle: sub, sections: sections);
      _showExportSuccessDialog('PDF (.pdf) Exported Successfully', file.path);
    }
  }

  Widget _buildCatalogScreen() {
    final filteredCatalog = _filterCatalog(_catalogSearch);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(backgroundColor: const Color(0xFF0B2545), icon: const Icon(Icons.add, color: Colors.white), label: const Text('Add Catalog Item', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), onPressed: () => _openCatalogItemDialog()),
      body: Column(
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(10, 10, 10, 4), child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 18), hintText: 'Search catalog items by name or category...'), onChanged: (v) => setState(() => _catalogSearch = v))),
          Expanded(
            child: filteredCatalog.isEmpty
                ? const Center(child: Text('No catalog items found.'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 80),
                    itemCount: filteredCatalog.length,
                    itemBuilder: (ctx, idx) {
                      final item = filteredCatalog[idx];
                      final stock = _getItemCurrentStock(item.id);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: _cardTouchStyle(item.id),
                        child: ListTile(
                          onTap: () => _toggleTouch(item.id),
                          title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text('${item.category} | In-Stock: ${_fmtQty(stock)} ${item.uom}'),
                          trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.edit, size: 18, color: Colors.blue), onPressed: () => _openCatalogItemDialog(existingItem: item)), IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), onPressed: () => _deleteCatalogItem(item))]),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _openCatalogItemDialog({CatalogItem? existingItem}) async {
    final bool isEdit = existingItem != null;
    if (isEdit && !await _authenticateStoreKeeper()) return;
    final nameCtrl = TextEditingController(text: isEdit ? existingItem.name : '');
    String cat = isEdit ? existingItem.category : commonCategories.first;
    String uom = isEdit ? existingItem.uom : 'Pcs';
    bool ret = isEdit ? existingItem.isReturnableDefault : false;

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text(isEdit ? 'Edit Item' : 'New Catalog Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, autofocus: true, textInputAction: TextInputAction.done, decoration: const InputDecoration(labelText: 'Item Name *', hintText: 'Enter item name')),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(value: commonCategories.contains(cat) ? cat : commonCategories.first, decoration: const InputDecoration(labelText: 'Category'), items: commonCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => setDState(() => cat = v!)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(value: commonUoms.contains(uom) ? uom : commonUoms.first, decoration: const InputDecoration(labelText: 'Unit of Measure (UOM)'), items: commonUoms.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(), onChanged: (v) => setDState(() => uom = v!)),
              CheckboxListTile(title: const Text('Returnable by Default', style: TextStyle(fontSize: 12)), value: ret, onChanged: (v) => setDState(() => ret = v ?? false)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final n = nameCtrl.text.trim();
                if (n.isEmpty) return;
                setState(() {
                  if (isEdit) {
                    existingItem.name = n;
                    existingItem.category = cat;
                    existingItem.uom = uom;
                    existingItem.isReturnableDefault = ret;
                    existingItem.updatedAt = DateTime.now().toIso8601String();
                  } else {
                    catalog.add(CatalogItem(id: const Uuid().v4(), name: n, category: cat, uom: uom, isReturnableDefault: ret, updatedAt: DateTime.now().toIso8601String()));
                  }
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteCatalogItem(CatalogItem item) async {
    if (!await _authenticateStoreKeeper()) return;
    setState(() {
      catalog.removeWhere((i) => i.id == item.id);
      deletedItemIds.add(item.id);
      recycleBin.insert(0, TrashItem(id: item.id, type: 'ITEM', title: item.name, subtitle: 'Category: ${item.category} | UOM: ${item.uom}', deletedAt: DateTime.now().toIso8601String(), rawData: item.toMap()));
    });
    _saveData();
    _syncWithCloud(silent: true);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Item moved to Recycle Bin.')));
  }

  void _openStockAdjustDialog(CatalogItem item) async {
    if (!await _authenticateStoreKeeper()) return;
    double curStock = _getItemCurrentStock(item.id);
    final qtyCtrl = TextEditingController(text: '1');
    bool isAdd = true;

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text('Adjust Stock: ${item.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Current Physical Balance: ${_fmtQty(curStock)} ${item.uom}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(children: [ChoiceChip(label: const Text('+ Add'), selected: isAdd, onSelected: (_) => setDState(() => isAdd = true)), const SizedBox(width: 8), ChoiceChip(label: const Text('- Deduct'), selected: !isAdd, onSelected: (_) => setDState(() => isAdd = false))]),
              const SizedBox(height: 8),
              TextField(controller: qtyCtrl, autofocus: true, keyboardType: TextInputType.number, textAlign: TextAlign.center, decoration: InputDecoration(labelText: 'Quantity (${item.uom})', hintText: 'Enter quantity')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                double q = double.tryParse(qtyCtrl.text) ?? 0;
                if (q <= 0) return;
                setState(() {
                  transactions.add(StoreTx(id: const Uuid().v4(), type: 'ADJUST', itemId: item.id, itemName: item.name, category: item.category, uom: item.uom, qty: isAdd ? q : -q, date: DateFormat('yyyy-MM-dd').format(DateTime.now()), remarks: 'Manual Stock Adjust', updatedAt: DateTime.now().toIso8601String()));
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockBalanceScreen() {
    final filteredStock = _filterCatalog(_stockSearch);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Physical Stock Balance', style: TextStyle(fontWeight: FontWeight.bold)),
              Row(children: [ElevatedButton.icon(icon: const Icon(Icons.table_chart, size: 14), label: const Text('Excel'), onPressed: () => _exportStockDoc(isPdf: false)), const SizedBox(width: 6), ElevatedButton.icon(icon: const Icon(Icons.picture_as_pdf, size: 14), label: const Text('PDF'), onPressed: () => _exportStockDoc(isPdf: true))]),
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 8.0), child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 18), hintText: 'Search stock items...'), onChanged: (v) => setState(() => _stockSearch = v))),
        const SizedBox(height: 6),
        Expanded(
          child: ListView.builder(
            itemCount: filteredStock.length,
            itemBuilder: (ctx, idx) {
              final item = filteredStock[idx];
              final stock = _getItemCurrentStock(item.id);
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: _cardTouchStyle(item.id),
                child: ListTile(
                  onTap: () => _toggleTouch(item.id),
                  title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text(item.category),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [Text('${_fmtQty(stock)} ${item.uom}', style: TextStyle(fontWeight: FontWeight.bold, color: stock > 0 ? Colors.green : Colors.red)), IconButton(icon: const Icon(Icons.tune, size: 18), tooltip: 'Adjust Stock', onPressed: () => _openStockAdjustDialog(item))]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _exportStockDoc({required bool isPdf}) async {
    final dir = await _promptFolderSelection();
    if (dir == null) return;
    final nowStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final List<List<String>> rows = [];
    for (int i = 0; i < catalog.length; i++) {
      final item = catalog[i];
      final st = _getItemCurrentStock(item.id);
      rows.add(['${i + 1}', item.name.toUpperCase(), item.category, _fmtQty(st), item.uom, st > 0 ? 'In Stock' : 'Out of Stock']);
    }
    final sec = _ExportSection(title: '', headers: const ['Sr. No.', 'Item Name', 'Category', 'Stock Balance', 'UOM', 'Status'], rows: rows, colWidths: const [10, 42, 24, 16, 12, 16], leftAlignCols: const {1, 2});
    final sub = 'Report Date: ${DateFormat('dd-MMM-yyyy').format(DateTime.now())}   |   Total Catalog Items: ${catalog.length}';
    if (!isPdf) {
      final file = await _generateProfessionalExcel(dir: dir, fileName: 'Stock_Balance_$nowStr.xlsx', sheetName: 'Stock Balance', reportTitle: 'SAARI GENERAL STORE - PHYSICAL STOCK BALANCE', reportSubtitle: sub, sections: [sec]);
      _showExportSuccessDialog('Excel (.xlsx) Exported', file.path);
    } else {
      final file = await _generateProfessionalPdf(dir: dir, fileName: 'Stock_Balance_$nowStr.pdf', reportTitle: 'SAARI GENERAL STORE - PHYSICAL STOCK BALANCE', reportSubtitle: sub, sections: [sec]);
      _showExportSuccessDialog('PDF (.pdf) Exported', file.path);
    }
  }

  Widget _buildJpRequisitionsApprovalScreen() {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(backgroundColor: const Color(0xFF0B2545), icon: const Icon(Icons.send_to_mobile, color: Colors.white), label: const Text('Direct Issue to JP (No Request)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), onPressed: _openDirectIssueDialog),
      body: jpRequisitions.isEmpty
          ? const Center(child: Text('No Site Requisitions received from JPs.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 80),
              itemCount: jpRequisitions.length,
              itemBuilder: (ctx, idx) {
                final req = jpRequisitions[jpRequisitions.length - 1 - idx];
                final isDirect = req.reqNo.startsWith('DIRECT-') || req.remarks == 'Direct Issue from Store';
                Color stColor = req.status == 'Issued' ? Colors.green : (req.status == 'Partial' ? Colors.blue : Colors.orange);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: _cardTouchStyle(req.id, defaultBg: isDirect ? const Color(0xFFF0F9FF) : null),
                  child: ExpansionTile(
                    onExpansionChanged: (_) => _toggleTouch(req.id),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text('${req.jpName} - ${req.reqNo}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                        Row(children: [
                          if (isDirect) ...[
                            Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF0B2545), borderRadius: BorderRadius.circular(4)), child: const Text('DIRECT ISSUE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white))),
                            const SizedBox(width: 4),
                          ],
                          if (req.isEdited) ...[Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: Colors.amber.shade200, borderRadius: BorderRadius.circular(4)), child: const Text('EDITED BY JP', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.brown))), const SizedBox(width: 4)],
                          Chip(label: Text(req.status, style: TextStyle(color: stColor, fontSize: 10, fontWeight: FontWeight.bold)), backgroundColor: stColor.withOpacity(0.12)),
                        ]),
                      ],
                    ),
                    subtitle: Text(
                      isDirect
                          ? 'Direct Issue from Store | Date: ${_fmtPrettyDate(req.requestDate)}\nItems: ${req.items.length}'
                          : 'Requested: ${_fmtPrettyDate(req.requestDate)} | Required By: ${_fmtPrettyDate(req.requiredByDate)}\nItems: ${req.items.length}${req.isEdited ? " | Last Modified: ${req.lastEditedAt}" : ""}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    children: [
                      const Divider(height: 1),
                      ...req.items.asMap().entries.map((entry) {
                        final lineIdx = entry.key;
                        final line = entry.value;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(line.itemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), if (line.itemRemarks.isNotEmpty) Text('Note: ${line.itemRemarks}', style: const TextStyle(fontSize: 10, color: Colors.blueGrey))])),
                              Text('Req: ${_fmtQty(line.reqQty)} ${line.uom}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                              const SizedBox(width: 8),
                              Text('Issued: ${_fmtQty(line.issuedQty)} ${line.uom}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: line.issuedQty >= line.reqQty ? Colors.green : Colors.orange.shade800)),
                              IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red), tooltip: 'Remove Item from Request', onPressed: () => _deleteSingleItemFromJpRequest(req, lineIdx)),
                            ],
                          ),
                        );
                      }),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Wrap(
                          spacing: 8,
                          alignment: WrapAlignment.end,
                          children: [
                            OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: Colors.red), icon: const Icon(Icons.delete, size: 15), label: const Text('Delete Request', style: TextStyle(fontSize: 11)), onPressed: () => _deleteJpRequisition(req, requireAdminAuth: true)),
                            if (req.status != 'Issued')
                              ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF25F22)), icon: const Icon(Icons.check, size: 14, color: Colors.white), label: const Text('Review, Adjust & Issue Material', style: TextStyle(color: Colors.white, fontSize: 11)), onPressed: () => _openReviewAndIssueDialog(req)),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Future<void> _deleteSingleItemFromJpRequest(JpRequisition req, int lineIndex) async {
    if (!await _authenticateStoreKeeper()) return;
    if (!mounted) return;
    final line = req.items[lineIndex];
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(title: const Text('Remove Requested Item?'), content: Text('Remove "${line.itemName} (${_fmtQty(line.reqQty)} ${line.uom})" from ${req.jpName} request ${req.reqNo}?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove'))]),
    );
    if (confirm != true) return;
    if (req.items.length <= 1) {
      await _deleteJpRequisition(req, requireAdminAuth: false);
      return;
    }
    setState(() {
      req.items.removeAt(lineIndex);
      bool allFull = req.items.every((l) => l.issuedQty >= l.reqQty);
      bool anyIssued = req.items.any((l) => l.issuedQty > 0);
      req.status = allFull ? 'Issued' : (anyIssued ? 'Partial' : 'Pending');
      req.updatedAt = DateTime.now().toIso8601String();
    });
    _saveData();
    _syncWithCloud(silent: true);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Item removed from JP Request.')));
  }

  Future<void> _deleteJpRequisition(JpRequisition req, {bool requireAdminAuth = true}) async {
    if (requireAdminAuth && !await _authenticateStoreKeeper()) return;
    if (!mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(title: const Text('Delete JP Request?'), content: Text('Delete request "${req.reqNo}" for ${req.jpName}? It will move to Recycle Bin and sync with Cloud.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete'))]),
    );
    if (confirm != true) return;
    setState(() {
      jpRequisitions.removeWhere((r) => r.id == req.id);
      if (!deletedJpReqIds.contains(req.id)) deletedJpReqIds.add(req.id);
      recycleBin.insert(0, TrashItem(id: req.id, type: 'JP_REQUISITION', title: 'JP Request: ${req.reqNo} (${req.jpName})', subtitle: 'Date: ${req.requestDate} | Items: ${req.items.length}', deletedAt: DateTime.now().toIso8601String(), rawData: req.toMap()));
    });
    _saveData();
    _syncWithCloud(silent: true);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('JP Request moved to Recycle Bin.')));
  }

  void _openDirectIssueDialog() {
    if (jpList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one JP first.')));
      return;
    }
    String selJp = jpList.first.name;
    String qSearch = '';
    final issueDateCtrl = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
    final Map<String, bool> chk = {for (var i in catalog) i.id: false};
    final Map<String, TextEditingController> qCtrls = {for (var i in catalog) i.id: TextEditingController(text: '1')};
    final Map<String, bool> retMap = {for (var i in catalog) i.id: false};
    final Map<String, String> dueMap = {for (var i in catalog) i.id: DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 7)))};
    final Map<String, TextEditingController> srCtrls = {for (var i in catalog) i.id: TextEditingController()};

    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setDState) {
            final freqMap = _getRoutineFrequencyMapForJp(selJp);
            final sortedCatalog = _sortCatalogForJp(catalog, selJp);
            final displayList = _filterCatalog(qSearch, source: sortedCatalog);
            final selectedCount = chk.values.where((v) => v).length;
            return Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B2545),
                foregroundColor: Colors.white,
                title: const Text('Direct Issue to JP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                actions: [Center(child: Container(margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFF25F22), borderRadius: BorderRadius.circular(16)), child: Text('Selected: $selectedCount Items', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))))],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                      child: Column(
                        children: [
                          DropdownButtonFormField<String>(value: selJp, items: jpList.map((j) => DropdownMenuItem(value: j.name, child: Text(j.name))).toList(), onChanged: (v) => setDState(() => selJp = v!), decoration: const InputDecoration(labelText: 'Select Destination JP *')),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(child: TextField(controller: issueDateCtrl, decoration: const InputDecoration(isDense: true, labelText: 'Issue Date (YYYY-MM-DD) *', hintText: 'YYYY-MM-DD'))),
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(Icons.calendar_today, color: Color(0xFF0B2545)),
                                tooltip: 'Pick Issue Date',
                                onPressed: () async {
                                  final initDt = DateTime.tryParse(issueDateCtrl.text.trim()) ?? DateTime.now();
                                  final d = await showDatePicker(context: ctx, initialDate: initDt, firstDate: DateTime(2020), lastDate: DateTime(2035));
                                  if (d != null) setDState(() => issueDateCtrl.text = DateFormat('yyyy-MM-dd').format(d));
                                },
                              ),
                              ActionChip(label: const Text('Today', style: TextStyle(fontSize: 10)), onPressed: () => setDState(() => issueDateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now()))),
                              const SizedBox(width: 4),
                              ActionChip(label: const Text('Next Day', style: TextStyle(fontSize: 10)), onPressed: () => setDState(() => issueDateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 1))))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 18), hintText: 'Search material by any part of name or category...'), onChanged: (v) => setDState(() => qSearch = v)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: displayList.isEmpty
                          ? const Center(child: Text('No matching material found.'))
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              itemCount: displayList.length,
                              itemBuilder: (ctx, idx) {
                                final item = displayList[idx];
                                final isChecked = chk[item.id] ?? false;
                                final ctrl = qCtrls[item.id]!;
                                final curStock = _getItemCurrentStock(item.id);
                                final isRoutine = (freqMap[item.id] ?? 0) > 0;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  decoration: BoxDecoration(color: isChecked ? const Color(0xFFFFF7ED) : (isRoutine ? const Color(0xFFF0F9FF) : Colors.white), borderRadius: BorderRadius.circular(8), border: Border.all(color: isChecked ? const Color(0xFFF25F22) : Colors.black12)),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      InkWell(
                                        onTap: () => setDState(() => chk[item.id] = !isChecked),
                                        child: Row(
                                          children: [
                                            Checkbox(value: isChecked, onChanged: (v) => setDState(() => chk[item.id] = v ?? false)),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(children: [
                                                    if (isRoutine) Container(margin: const EdgeInsets.only(right: 5), padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: const Color(0xFF0B2545), borderRadius: BorderRadius.circular(4)), child: const Text('ROUTINE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))),
                                                    Expanded(child: Text(item.name, style: TextStyle(fontWeight: isChecked || isRoutine ? FontWeight.bold : FontWeight.w500, fontSize: 13))),
                                                  ]),
                                                  Text('Stock: ${_fmtQty(curStock)} ${item.uom} | ${item.category}', style: TextStyle(fontSize: 11, color: curStock > 0 ? Colors.green.shade700 : Colors.red)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isChecked) ...[
                                        const SizedBox(height: 6),
                                        Padding(
                                          padding: const EdgeInsets.only(left: 12),
                                          child: Row(
                                            children: [
                                              const Text('Issue Qty: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B2545))),
                                              IconButton(constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero, icon: const Icon(Icons.remove_circle, size: 22, color: Colors.red), onPressed: () { double q = double.tryParse(ctrl.text) ?? 1; if (q > 1) { ctrl.text = (q - 1).toStringAsFixed(0); setDState(() {}); } }),
                                              SizedBox(width: 78, child: TextField(controller: ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8)))),
                                              IconButton(constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero, icon: const Icon(Icons.add_circle, size: 22, color: Colors.green), onPressed: () { double q = double.tryParse(ctrl.text) ?? 0; ctrl.text = (q + 1).toStringAsFixed(0); setDState(() {}); }),
                                              const SizedBox(width: 6),
                                              Text(item.uom, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Checkbox(value: retMap[item.id] ?? false, onChanged: (v) => setDState(() => retMap[item.id] = v ?? false)),
                                            const Text('Returnable', style: TextStyle(fontSize: 11, color: Colors.teal, fontWeight: FontWeight.bold)),
                                            const SizedBox(width: 8),
                                            Expanded(child: TextField(controller: srCtrls[item.id], style: const TextStyle(fontSize: 11), decoration: const InputDecoration(isDense: true, labelText: 'Serial No (Optional)', hintText: 'Enter serial number', contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)))),
                                          ],
                                        ),
                                        if (retMap[item.id] == true)
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: TextButton.icon(
                                              icon: const Icon(Icons.calendar_today, size: 13),
                                              label: Text('Return Due Date: ${dueMap[item.id]}', style: const TextStyle(fontSize: 12)),
                                              onPressed: () async {
                                                final d = await showDatePicker(context: context, initialDate: DateTime.now().add(const Duration(days: 7)), firstDate: DateTime.now(), lastDate: DateTime(2035));
                                                if (d != null) setDState(() => dueMap[item.id] = DateFormat('yyyy-MM-dd').format(d));
                                              },
                                            ),
                                          ),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white, border: const Border(top: BorderSide(color: Colors.black12)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, -2))]),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Selected: $selectedCount Item(s)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0B2545))),
                          Row(
                            children: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                              const SizedBox(width: 6),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545), foregroundColor: Colors.white),
                                onPressed: () {
                                  final parsedDt = DateTime.tryParse(issueDateCtrl.text.trim());
                                  if (parsedDt == null) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Please enter valid Issue Date (YYYY-MM-DD).')));
                                    return;
                                  }
                                  final chosenDate = DateFormat('yyyy-MM-dd').format(parsedDt);
                                  final List<StoreTx> issues = [];
                                  final List<JpReqLine> directLines = [];

                                  final existingDirect = jpRequisitions.where((q) => q.jpName == selJp && q.requestDate == chosenDate && q.reqNo.startsWith('DIRECT-')).firstOrNull;
                                  final String targetReqId = existingDirect?.id ?? const Uuid().v4();

                                  for (var item in catalog) {
                                    if (chk[item.id] == true) {
                                      double q = double.tryParse(qCtrls[item.id]?.text ?? '0') ?? 0;
                                      if (q > 0) {
                                        issues.add(StoreTx(id: const Uuid().v4(), type: 'ISSUE', itemId: item.id, itemName: item.name, category: item.category, uom: item.uom, qty: q, date: chosenDate, jpName: selJp, serialNo: srCtrls[item.id]?.text.trim() ?? '', isReturnable: retMap[item.id] ?? false, returnDueDate: retMap[item.id] == true ? (dueMap[item.id] ?? '') : '', remarks: 'Direct Issue from Store', requisitionId: targetReqId, updatedAt: DateTime.now().toIso8601String()));
                                        directLines.add(JpReqLine(itemId: item.id, itemName: item.name, uom: item.uom, reqQty: q, issuedQty: q, itemRemarks: 'Direct Issue from Store'));
                                      }
                                    }
                                  }
                                  if (issues.isEmpty) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Please select at least 1 item.')));
                                    return;
                                  }
                                  setState(() {
                                    transactions.addAll(issues);
                                    if (existingDirect != null) {
                                      existingDirect.items.addAll(directLines);
                                      existingDirect.updatedAt = DateTime.now().toIso8601String();
                                    } else {
                                      jpRequisitions.add(JpRequisition(
                                        id: targetReqId,
                                        reqNo: 'DIRECT-${DateFormat('yyMMdd').format(parsedDt)}-${jpRequisitions.length + 1}',
                                        jpName: selJp,
                                        requestDate: chosenDate,
                                        requiredByDate: chosenDate,
                                        status: 'Issued',
                                        remarks: 'Direct Issue from Store',
                                        items: directLines,
                                        updatedAt: DateTime.now().toIso8601String(),
                                      ));
                                    }
                                  });
                                  _saveData();
                                  _syncWithCloud(silent: true);
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${issues.length} Items Direct Issued to $selJp (${_fmtPrettyDate(chosenDate)})!')));
                                },
                                child: Text('Issue ($selectedCount)'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openReviewAndIssueDialog(JpRequisition req) {
    final defaultDt = DateTime.tryParse(req.requiredByDate) ?? DateTime.now();
    final issueDateCtrl = TextEditingController(text: DateFormat('yyyy-MM-dd').format(defaultDt));
    final Map<String, TextEditingController> issueCtrls = {for (var l in req.items) l.itemId: TextEditingController(text: (l.reqQty - l.issuedQty).clamp(0.0, double.infinity).toString())};
    final Map<String, bool> retMap = {for (var l in req.items) l.itemId: false};
    final Map<String, String> dueMap = {for (var l in req.items) l.itemId: DateFormat('yyyy-MM-dd').format(defaultDt.add(const Duration(days: 7)))};
    final Map<String, TextEditingController> srCtrls = {for (var l in req.items) l.itemId: TextEditingController()};

    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setDState) {
            final issuingCount = req.items.where((l) => (double.tryParse(issueCtrls[l.itemId]?.text ?? '0') ?? 0) > 0).length;
            return Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B2545),
                foregroundColor: Colors.white,
                title: Text('Issue to ${req.jpName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                actions: [Center(child: Container(margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFF25F22), borderRadius: BorderRadius.circular(16)), child: Text('Issuing: $issuingCount / ${req.items.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))))],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                      color: const Color(0xFFEFF6FF),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('JP Requested For: ${_fmtPrettyDate(req.requiredByDate)} | Issue Date:', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0B2545))),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(child: TextField(controller: issueDateCtrl, decoration: const InputDecoration(isDense: true, labelText: 'Issue Date (YYYY-MM-DD) *', hintText: 'YYYY-MM-DD'))),
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(Icons.calendar_today, color: Color(0xFF0B2545)),
                                tooltip: 'Pick Issue Date',
                                onPressed: () async {
                                  final initDt = DateTime.tryParse(issueDateCtrl.text.trim()) ?? defaultDt;
                                  final d = await showDatePicker(context: ctx, initialDate: initDt, firstDate: DateTime(2020), lastDate: DateTime(2035));
                                  if (d != null) setDState(() => issueDateCtrl.text = DateFormat('yyyy-MM-dd').format(d));
                                },
                              ),
                              ActionChip(label: const Text('Today', style: TextStyle(fontSize: 10)), onPressed: () => setDState(() => issueDateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now()))),
                              const SizedBox(width: 4),
                              ActionChip(label: const Text('Next Day', style: TextStyle(fontSize: 10)), onPressed: () => setDState(() => issueDateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 1))))),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(10),
                        itemCount: req.items.length,
                        itemBuilder: (ctx, idx) {
                          final line = req.items[idx];
                          final ctrl = issueCtrls[line.itemId]!;
                          final curStock = _getItemCurrentStock(line.itemId);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.black12)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(line.itemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                Text('Requested: ${_fmtQty(line.reqQty)} ${line.uom} | In-Stock: ${_fmtQty(curStock)}', style: TextStyle(fontSize: 11, color: curStock > 0 ? Colors.green.shade700 : Colors.red)),
                                if (line.itemRemarks.isNotEmpty) Text('JP Note: ${line.itemRemarks}', style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Text('Issue Qty: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B2545))),
                                    IconButton(constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero, icon: const Icon(Icons.remove_circle, size: 22, color: Colors.red), onPressed: () { double q = double.tryParse(ctrl.text) ?? 0; if (q > 0) { ctrl.text = (q - 1).toStringAsFixed(0); setDState(() {}); } }),
                                    SizedBox(width: 78, child: TextField(controller: ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), onChanged: (_) => setDState(() {}), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8)))),
                                    IconButton(constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero, icon: const Icon(Icons.add_circle, size: 22, color: Colors.green), onPressed: () { double q = double.tryParse(ctrl.text) ?? 0; ctrl.text = (q + 1).toStringAsFixed(0); setDState(() {}); }),
                                    const SizedBox(width: 6),
                                    Text(line.uom, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Checkbox(value: retMap[line.itemId] ?? false, onChanged: (v) => setDState(() => retMap[line.itemId] = v ?? false)),
                                    const Text('Returnable Item', style: TextStyle(fontSize: 11, color: Colors.teal, fontWeight: FontWeight.bold)),
                                    const SizedBox(width: 8),
                                    Expanded(child: TextField(controller: srCtrls[line.itemId], style: const TextStyle(fontSize: 11), decoration: const InputDecoration(isDense: true, labelText: 'Serial No (Optional)', hintText: 'Enter serial number', contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8)))),
                                  ],
                                ),
                                if (retMap[line.itemId] == true)
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      icon: const Icon(Icons.calendar_today, size: 13),
                                      label: Text('Return Due Date: ${dueMap[line.itemId]}', style: const TextStyle(fontSize: 12)),
                                      onPressed: () async {
                                        final d = await showDatePicker(context: context, initialDate: DateTime.now().add(const Duration(days: 7)), firstDate: DateTime.now(), lastDate: DateTime(2035));
                                        if (d != null) setDState(() => dueMap[line.itemId] = DateFormat('yyyy-MM-dd').format(d));
                                      },
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white, border: const Border(top: BorderSide(color: Colors.black12)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, -2))]),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Issuing: $issuingCount Item(s)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0B2545))),
                          Row(
                            children: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                              const SizedBox(width: 6),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF25F22), foregroundColor: Colors.white),
                                onPressed: () {
                                  final parsedDt = DateTime.tryParse(issueDateCtrl.text.trim());
                                  if (parsedDt == null) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Please enter valid Issue Date (YYYY-MM-DD).')));
                                    return;
                                  }
                                  final chosenDate = DateFormat('yyyy-MM-dd').format(parsedDt);
                                  bool allFull = true, anyIssued = false;
                                  setState(() {
                                    for (var line in req.items) {
                                      double issueQ = double.tryParse(issueCtrls[line.itemId]?.text ?? '0') ?? 0;
                                      if (issueQ > 0) {
                                        anyIssued = true;
                                        transactions.add(StoreTx(id: const Uuid().v4(), type: 'ISSUE', itemId: line.itemId, itemName: line.itemName, category: '', uom: line.uom, qty: issueQ, date: chosenDate, jpName: req.jpName, serialNo: srCtrls[line.itemId]?.text.trim() ?? '', isReturnable: retMap[line.itemId] ?? false, returnDueDate: retMap[line.itemId] == true ? (dueMap[line.itemId] ?? '') : '', remarks: 'Issued against JP Req #${req.reqNo}', requisitionId: req.id, updatedAt: DateTime.now().toIso8601String()));
                                      }
                                      line.issuedQty += issueQ;
                                      if (line.issuedQty < line.reqQty) allFull = false;
                                    }
                                    req.status = allFull ? 'Issued' : (anyIssued ? 'Partial' : 'Pending');
                                    req.updatedAt = DateTime.now().toIso8601String();
                                  });
                                  _saveData();
                                  _syncWithCloud(silent: true);
                                  Navigator.pop(ctx);
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Material Issued to ${req.jpName} on ${_fmtPrettyDate(chosenDate)}!')));
                                },
                                child: Text('Issue ($issuingCount)'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildJpScreen() {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(backgroundColor: const Color(0xFF0B2545), icon: const Icon(Icons.person_add, color: Colors.white), label: const Text('Add New JP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), onPressed: () => _openJpDialog()),
      body: jpList.isEmpty
          ? const Center(child: Text('No JPs Configured.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 80),
              itemCount: jpList.length,
              itemBuilder: (ctx, idx) {
                final jp = jpList[idx];
                final int totalIssues = transactions.where((t) => t.jpName == jp.name && t.type == 'ISSUE').length;
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: _cardTouchStyle(jp.id),
                  child: ListTile(
                    onTap: () {
                      _toggleTouch(jp.id);
                      _openJpDetailProfileScreen(jp);
                    },
                    leading: const CircleAvatar(backgroundColor: Color(0xFF0B2545), child: Icon(Icons.engineering, color: Colors.white, size: 18)),
                    title: Text(jp.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('Location: ${jp.location} | User: ${jp.username} | Pass: ${jp.password} | Issues: $totalIssues'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.edit, size: 16, color: Colors.blue), tooltip: 'Edit JP Account', onPressed: () => _openJpDialog(existingJp: jp)), IconButton(icon: const Icon(Icons.delete, size: 16, color: Colors.red), tooltip: 'Delete JP Account', onPressed: () => _deleteJpProfile(jp))]),
                  ),
                );
              },
            ),
    );
  }

  void _openJpDialog({JpProfile? existingJp}) async {
    final bool isEdit = existingJp != null;
    if (isEdit && !await _authenticateStoreKeeper()) return;
    final nameCtrl = TextEditingController(text: isEdit ? existingJp.name : '');
    final locCtrl = TextEditingController(text: isEdit ? existingJp.location : '');
    final userCtrl = TextEditingController(text: isEdit ? existingJp.username : '');
    final passCtrl = TextEditingController(text: isEdit ? existingJp.password : '1234');
    String err = '';

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          void saveJp() {
            final n = nameCtrl.text.trim();
            final u = userCtrl.text.trim();
            final p = passCtrl.text.trim();
            if (n.isEmpty || u.isEmpty || p.isEmpty) {
              setDState(() => err = 'JP Name, Username, and Password are required.');
              return;
            }
            setState(() {
              if (isEdit) {
                final old = existingJp.name;
                existingJp.name = n;
                existingJp.location = locCtrl.text.trim();
                existingJp.username = u;
                existingJp.password = p;
                existingJp.updatedAt = DateTime.now().toIso8601String();
                for (var t in transactions) {
                  if (t.jpName == old) {
                    t.jpName = n;
                    t.updatedAt = DateTime.now().toIso8601String();
                  }
                }
                for (var q in jpRequisitions) {
                  if (q.jpName == old) {
                    q.jpName = n;
                    q.updatedAt = DateTime.now().toIso8601String();
                  }
                }
                for (var pr in ppeRequests) {
                  if (pr.requestedByJp == old) {
                    pr.requestedByJp = n;
                    pr.updatedAt = DateTime.now().toIso8601String();
                  }
                }
              } else {
                jpList.add(JpProfile(id: const Uuid().v4(), name: n, location: locCtrl.text.trim(), username: u, password: p, updatedAt: DateTime.now().toIso8601String()));
              }
            });
            _saveData();
            _syncWithCloud(silent: true);
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEdit ? 'JP Account Updated!' : 'New JP Account Saved!')));
          }

          return AlertDialog(
            title: Text(isEdit ? 'Edit JP Account' : 'New JP Account'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, autofocus: true, textInputAction: TextInputAction.next, onSubmitted: (_) => FocusScope.of(context).nextFocus(), decoration: const InputDecoration(labelText: 'JP Name *', hintText: 'e.g. JP-Alpha (Site 1)')),
                const SizedBox(height: 6),
                TextField(controller: locCtrl, textInputAction: TextInputAction.next, onSubmitted: (_) => FocusScope.of(context).nextFocus(), decoration: const InputDecoration(labelText: 'Location / Line', hintText: 'e.g. Yard 1')),
                const SizedBox(height: 6),
                TextField(controller: userCtrl, textInputAction: TextInputAction.next, onSubmitted: (_) => FocusScope.of(context).nextFocus(), decoration: const InputDecoration(labelText: 'Login Username *', hintText: 'Enter login username')),
                const SizedBox(height: 6),
                TextField(controller: passCtrl, textInputAction: TextInputAction.done, onSubmitted: (_) => saveJp(), decoration: InputDecoration(labelText: 'Login Password / PIN *', hintText: 'Enter login password', errorText: err.isNotEmpty ? err : null)),
              ],
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), ElevatedButton(onPressed: saveJp, child: const Text('Save'))],
          );
        },
      ),
    );
  }

  void _deleteJpProfile(JpProfile jp) async {
    if (!await _authenticateStoreKeeper()) return;
    setState(() {
      jpList.removeWhere((j) => j.id == jp.id);
      deletedJpIds.add(jp.id);
      recycleBin.insert(0, TrashItem(id: jp.id, type: 'JP', title: 'JP: ${jp.name}', subtitle: 'Location: ${jp.location}', deletedAt: DateTime.now().toIso8601String(), rawData: jp.toMap()));
    });
    _saveData();
    _syncWithCloud(silent: true);
  }

  void _openJpDetailProfileScreen(JpProfile jp) {
    String fromDate = '';
    String toDate = '';
    String searchTxt = '';
    bool onlyReturnables = false;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (ctx, setPState) {
            final now = DateTime.now();
            final pendingReturnables = transactions.where((t) => t.jpName == jp.name && t.isReturnable && !t.isReturned && t.type == 'ISSUE').toList()
              ..sort((a, b) {
                final da = DateTime.tryParse(a.returnDueDate) ?? DateTime(2099);
                final db = DateTime.tryParse(b.returnDueDate) ?? DateTime(2099);
                return da.compareTo(db);
              });

            final filteredTx = transactions.where((t) {
              if (t.jpName != jp.name) return false;
              if (onlyReturnables && !t.isReturnable) return false;
              if (fromDate.isNotEmpty && t.date.compareTo(fromDate) < 0) return false;
              if (toDate.isNotEmpty && t.date.compareTo(toDate) > 0) return false;
              if (searchTxt.trim().isNotEmpty) {
                final q = searchTxt.toLowerCase().trim();
                final hay = '${t.itemName} ${t.serialNo} ${t.remarks} ${t.type}'.toLowerCase();
                if (!hay.contains(q)) return false;
              }
              return true;
            }).toList();

            final Map<String, Map<String, dynamic>> summaryMap = {};
            for (var t in filteredTx) {
              final key = '${t.itemName}__${t.uom}';
              summaryMap.putIfAbsent(key, () => {'itemName': t.itemName, 'uom': t.uom, 'issued': 0.0, 'returned': 0.0});
              if (t.type == 'ISSUE') {
                summaryMap[key]!['issued'] = (summaryMap[key]!['issued'] as double) + t.qty;
              } else if (t.type == 'RETURN') {
                summaryMap[key]!['returned'] = (summaryMap[key]!['returned'] as double) + t.qty;
              }
            }
            final summaryList = summaryMap.values.toList();

            final uniqueDates = <String>[];
            for (var t in filteredTx) {
              if (!uniqueDates.contains(t.date)) uniqueDates.add(t.date);
            }

            return Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B2545),
                foregroundColor: Colors.white,
                title: Text('${jp.name} - Ledger', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                actions: [
                  IconButton(icon: const Icon(Icons.restore_from_trash), tooltip: 'Recycle Bin', onPressed: () => _openRecycleBinScreen(onChanged: () => setPState(() {}))),
                  IconButton(icon: const Icon(Icons.table_chart), tooltip: 'Export Excel (.xlsx)', onPressed: () => _exportJpLedgerDoc(jp, filteredTx, summaryList, fromDate, toDate, isPdf: false)),
                  IconButton(icon: const Icon(Icons.picture_as_pdf), tooltip: 'Export PDF (.pdf)', onPressed: () => _exportJpLedgerDoc(jp, filteredTx, summaryList, fromDate, toDate, isPdf: true)),
                ],
              ),
              body: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.grey.shade100,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.date_range, size: 14), label: Text(fromDate.isEmpty ? 'From Date: All' : 'From: ${_fmtPrettyDate(fromDate)}', style: const TextStyle(fontSize: 11)), onPressed: () async { final d = await showDatePicker(context: ctx, initialDate: DateTime.tryParse(fromDate) ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035)); if (d != null) setPState(() => fromDate = DateFormat('yyyy-MM-dd').format(d)); })),
                            const SizedBox(width: 6),
                            Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.date_range, size: 14), label: Text(toDate.isEmpty ? 'To Date: All' : 'To: ${_fmtPrettyDate(toDate)}', style: const TextStyle(fontSize: 11)), onPressed: () async { final d = await showDatePicker(context: ctx, initialDate: DateTime.tryParse(toDate) ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035)); if (d != null) setPState(() => toDate = DateFormat('yyyy-MM-dd').format(d)); })),
                            if (fromDate.isNotEmpty || toDate.isNotEmpty) IconButton(icon: const Icon(Icons.clear, size: 18, color: Colors.red), tooltip: 'Clear Date Filter', onPressed: () => setPState(() { fromDate = ''; toDate = ''; })),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 16), hintText: 'Search by item name, serial no, or remarks...'), onChanged: (v) => setPState(() => searchTxt = v))),
                            const SizedBox(width: 6),
                            FilterChip(label: Text('Returnable (${pendingReturnables.length})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), selected: onlyReturnables, selectedColor: Colors.teal.shade100, onSelected: (v) => setPState(() => onlyReturnables = v)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(8),
                      children: [
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(color: pendingReturnables.isEmpty ? Colors.grey.shade50 : const Color(0xFFF0FDFA), borderRadius: BorderRadius.circular(8), border: Border.all(color: pendingReturnables.isEmpty ? Colors.black12 : Colors.teal, width: 1.4)),
                          child: ExpansionTile(
                            initiallyExpanded: pendingReturnables.isNotEmpty,
                            leading: Icon(Icons.assignment_return, color: pendingReturnables.isEmpty ? Colors.grey : Colors.teal),
                            title: Text('Returnable Items Pending (${pendingReturnables.length})', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: pendingReturnables.isEmpty ? Colors.black54 : Colors.teal.shade900)),
                            subtitle: Text(pendingReturnables.isEmpty ? 'No pending returnable items with ${jp.name}' : 'Tap "Extend Date" to change due date or "Return" when received back', style: const TextStyle(fontSize: 10)),
                            children: pendingReturnables.map((t) {
                              final isOverdue = (DateTime.tryParse(t.returnDueDate)?.isBefore(now) ?? false);
                              return Container(
                                margin: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: isOverdue ? Colors.red.shade50 : Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: isOverdue ? Colors.red : Colors.teal.shade200)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                      Expanded(child: Text('${t.itemName} (${_fmtQty(t.qty)} ${t.uom})${t.serialNo.isNotEmpty ? " [Sr: ${t.serialNo}]" : ""}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                                      if (isOverdue) Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)), child: const Text('OVERDUE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))),
                                    ]),
                                    const SizedBox(height: 3),
                                    Text('Issued: ${_fmtPrettyDate(t.date)}  |  Return Due: ${_fmtPrettyDate(t.returnDueDate)}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isOverdue ? Colors.red.shade800 : Colors.black87)),
                                    const SizedBox(height: 6),
                                    Wrap(spacing: 8, runSpacing: 4, children: [
                                      OutlinedButton.icon(icon: const Icon(Icons.event_repeat, size: 15, color: Colors.deepPurple), label: const Text('Extend Date', style: TextStyle(fontSize: 11, color: Colors.deepPurple, fontWeight: FontWeight.bold)), onPressed: () => _openExtendDueDateDialog(t, () => setPState(() {}))),
                                      ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: isOverdue ? Colors.red : Colors.teal, foregroundColor: Colors.white), icon: const Icon(Icons.check_circle, size: 15), label: const Text('Mark Returned', style: TextStyle(fontSize: 11)), onPressed: () => _markItemReturned(t, () => setPState(() {}))),
                                    ]),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        if (summaryList.isNotEmpty)
                          Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            color: const Color(0xFFEBF5FF),
                            child: ExpansionTile(
                              initiallyExpanded: false,
                              title: Text('Total Summary (${summaryList.length} Items | ${filteredTx.length} Records)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0B2545))),
                              children: [
                                ...summaryList.map((s) {
                                  final issued = s['issued'] as double;
                                  final returned = s['returned'] as double;
                                  return Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Text('${s['itemName']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))), Text('Issued: ${_fmtQty(issued)}  |  Ret: ${_fmtQty(returned)}  |  Net: ${_fmtQty(issued - returned)} ${s['uom']}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0B2545)))]));
                                }),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                                    ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white), icon: const Icon(Icons.table_chart, size: 14), label: const Text('Export Excel (.xlsx)', style: TextStyle(fontSize: 11)), onPressed: () => _exportJpLedgerDoc(jp, filteredTx, summaryList, fromDate, toDate, isPdf: false)),
                                    const SizedBox(width: 8),
                                    ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), icon: const Icon(Icons.picture_as_pdf, size: 14), label: const Text('Export PDF', style: TextStyle(fontSize: 11)), onPressed: () => _exportJpLedgerDoc(jp, filteredTx, summaryList, fromDate, toDate, isPdf: true)),
                                  ]),
                                ),
                              ],
                            ),
                          ),
                        if (filteredTx.isEmpty)
                          const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No material records found for this filter.')))
                        else
                          ...filteredTx.reversed.map((t) {
                            int dateIdx = uniqueDates.indexOf(t.date);
                            Color dateBg = dateBgPalette[dateIdx % dateBgPalette.length];
                            Color dateBorder = dateBorderPalette[dateIdx % dateBorderPalette.length];

                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              decoration: _cardTouchStyle(t.id, defaultBg: dateBg, defaultBorder: dateBorder),
                              child: ListTile(
                                onTap: () => _toggleTouch(t.id),
                                title: Text('${t.itemName} - ${_fmtQty(t.qty)} ${t.uom}${t.serialNo.isNotEmpty ? " (Sr: ${t.serialNo})" : ""}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                subtitle: Text('Date: ${_fmtPrettyDate(t.date)} | ${t.type} ${t.isReturnable ? (t.isReturned ? "[Returned]" : "[Due: ${_fmtPrettyDate(t.returnDueDate)}]") : ""}${t.remarks.isNotEmpty ? "\nRemarks: ${t.remarks}" : ""}', style: const TextStyle(fontSize: 11)),
                                trailing: Wrap(
                                  spacing: 2,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (t.isReturnable && !t.isReturned && t.type == 'ISSUE') ...[
                                      IconButton(icon: const Icon(Icons.event_repeat, size: 18, color: Colors.deepPurple), tooltip: 'Extend Return Date', onPressed: () => _openExtendDueDateDialog(t, () => setPState(() {}))),
                                      ElevatedButton(onPressed: () => _markItemReturned(t, () => setPState(() {})), child: const Text('Return', style: TextStyle(fontSize: 10))),
                                    ],
                                    IconButton(icon: const Icon(Icons.edit, size: 17, color: Colors.blue), tooltip: 'Edit Entry', onPressed: () => _openEditTxDialog(t, () => setPState(() {}))),
                                    IconButton(icon: const Icon(Icons.delete, size: 17, color: Colors.red), tooltip: 'Delete Entry', onPressed: () => _deleteTx(t, () => setPState(() {}))),
                                  ],
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _exportJpLedgerDoc(JpProfile jp, List<StoreTx> list, List<Map<String, dynamic>> summaryList, String fromDate, String toDate, {required bool isPdf}) async {
    final dir = await _promptFolderSelection();
    if (dir == null) return;
    final nowStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final safeJp = jp.name.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final periodLabel = '${fromDate.isEmpty ? "Start" : _fmtPrettyDate(fromDate)} to ${toDate.isEmpty ? "All Dates" : _fmtPrettyDate(toDate)}';

    final List<_ExportSection> sections = [];
    if (summaryList.isNotEmpty) {
      final sumRows = <List<String>>[];
      for (int i = 0; i < summaryList.length; i++) {
        final s = summaryList[i];
        final issued = s['issued'] as double;
        final returned = s['returned'] as double;
        sumRows.add(['${i + 1}', (s['itemName'] as String).toUpperCase(), _fmtQty(issued), _fmtQty(returned), _fmtQty(issued - returned), s['uom'] as String]);
      }
      sections.add(_ExportSection(title: 'TOTAL SUMMARY (ITEM-WISE)', headers: const ['Sr. No.', 'Item Name', 'Total Issued', 'Total Returned', 'Net With JP', 'UOM'], rows: sumRows, colWidths: const [9, 40, 15, 16, 15, 12], leftAlignCols: const {1}));
    }

    final detRows = <List<String>>[];
    for (int i = 0; i < list.length; i++) {
      final t = list[i];
      String retStatus = 'Consumable';
      if (t.isReturnable) {
        if (t.isReturned) {
          retStatus = 'Returned';
        } else {
          final due = DateTime.tryParse(t.returnDueDate);
          retStatus = (due != null && due.isBefore(DateTime.now())) ? 'OVERDUE' : 'Pending Return';
        }
      }
      detRows.add(['${i + 1}', _fmtPrettyDate(t.date), t.type, t.itemName.toUpperCase(), '${_fmtQty(t.qty)} ${t.uom}', t.serialNo, retStatus, t.returnDueDate.isNotEmpty ? _fmtPrettyDate(t.returnDueDate) : '', t.remarks]);
    }
    sections.add(_ExportSection(title: 'DETAILED MATERIAL RECORDS', headers: const ['Sr. No.', 'Date', 'Type', 'Item Name', 'Qty', 'Serial No', 'Status', 'Due Date', 'Remarks'], rows: detRows, colWidths: const [8, 15, 11, 36, 13, 14, 15, 15, 22], leftAlignCols: const {3, 8}));

    final title = 'SAARI GENERAL STORE - JP MATERIAL LEDGER';
    final sub = 'JP Name: ${jp.name}   |   Location: ${jp.location}   |   Period: $periodLabel';

    if (!isPdf) {
      final file = await _generateProfessionalExcel(dir: dir, fileName: 'JP_Ledger_${safeJp}_$nowStr.xlsx', sheetName: 'JP Ledger', reportTitle: title, reportSubtitle: sub, sections: sections);
      _showExportSuccessDialog('JP Excel (.xlsx) Exported', file.path);
    } else {
      final file = await _generateProfessionalPdf(dir: dir, fileName: 'JP_Ledger_${safeJp}_$nowStr.pdf', reportTitle: title, reportSubtitle: sub, sections: sections);
      _showExportSuccessDialog('JP PDF (.pdf) Exported', file.path);
    }
  }

  void _openEditTxDialog(StoreTx tx, VoidCallback onDone) async {
    if (!await _authenticateStoreKeeper()) return;
    final qtyCtrl = TextEditingController(text: tx.qty.toString());
    final srCtrl = TextEditingController(text: tx.serialNo);
    final remCtrl = TextEditingController(text: tx.remarks);
    String txDate = tx.date;
    bool isRet = tx.isReturnable;
    String dueDate = tx.returnDueDate.isNotEmpty ? tx.returnDueDate : DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 7)));

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text('Edit Entry: ${tx.itemName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: qtyCtrl, autofocus: true, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Quantity (${tx.uom}) *', hintText: 'Enter quantity')),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Date: ${_fmtPrettyDate(txDate)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), TextButton.icon(icon: const Icon(Icons.calendar_today, size: 14), label: const Text('Change Date'), onPressed: () async { final d = await showDatePicker(context: ctx, initialDate: DateTime.tryParse(txDate) ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035)); if (d != null) setDState(() => txDate = DateFormat('yyyy-MM-dd').format(d)); })]),
                TextField(controller: srCtrl, decoration: const InputDecoration(labelText: 'Serial No (Optional)', hintText: 'Enter serial number')),
                const SizedBox(height: 8),
                TextField(controller: remCtrl, decoration: const InputDecoration(labelText: 'Remarks', hintText: 'Enter remarks')),
                CheckboxListTile(title: const Text('Returnable Item', style: TextStyle(fontSize: 12)), value: isRet, onChanged: (v) => setDState(() => isRet = v ?? false)),
                if (isRet)
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Due Date: ${_fmtPrettyDate(dueDate)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)), TextButton.icon(icon: const Icon(Icons.event, size: 14), label: const Text('Change Due Date'), onPressed: () async { final d = await showDatePicker(context: ctx, initialDate: DateTime.tryParse(dueDate) ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2035)); if (d != null) setDState(() => dueDate = DateFormat('yyyy-MM-dd').format(d)); })]),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final q = double.tryParse(qtyCtrl.text.trim()) ?? 0;
                if (q <= 0) return;
                setState(() {
                  tx.qty = q;
                  tx.date = txDate;
                  tx.serialNo = srCtrl.text.trim();
                  tx.remarks = remCtrl.text.trim();
                  tx.isReturnable = isRet;
                  tx.returnDueDate = isRet ? dueDate : '';
                  tx.updatedAt = DateTime.now().toIso8601String();
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
                onDone();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Entry Updated Successfully!')));
              },
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteTx(StoreTx tx, VoidCallback onDone) async {
    if (!await _authenticateStoreKeeper()) return;
    if (!mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(title: const Text('Delete Entry?'), content: Text('Move "${tx.itemName} (${_fmtQty(tx.qty)} ${tx.uom})" to Recycle Bin?'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete'))]),
    );
    if (confirm != true) return;
    setState(() {
      transactions.removeWhere((t) => t.id == tx.id);
      deletedTxIds.add(tx.id);
      recycleBin.insert(0, TrashItem(id: tx.id, type: 'TX', title: '${tx.type}: ${tx.itemName} (${_fmtQty(tx.qty)} ${tx.uom})', subtitle: 'JP: ${tx.jpName} | Date: ${tx.date}', deletedAt: DateTime.now().toIso8601String(), rawData: tx.toMap()));
    });
    _saveData();
    _syncWithCloud(silent: true);
    onDone();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Entry moved to Recycle Bin.')));
  }

  void _openExtendDueDateDialog(StoreTx tx, VoidCallback onDone) async {
    if (!await _authenticateStoreKeeper()) return;
    DateTime baseDate = DateTime.tryParse(tx.returnDueDate) ?? DateTime.now();
    if (baseDate.isBefore(DateTime.now())) baseDate = DateTime.now();
    DateTime newDate = baseDate.add(const Duration(days: 7));

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('Extend Return Due Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Item: ${tx.itemName} (${_fmtQty(tx.qty)} ${tx.uom})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text('JP: ${tx.jpName}', style: const TextStyle(fontSize: 12)),
              Text('Current Due Date: ${_fmtPrettyDate(tx.returnDueDate)}', style: const TextStyle(fontSize: 12, color: Colors.red)),
              const SizedBox(height: 10),
              Text('New Due Date: ${DateFormat('dd-MMM-yyyy').format(newDate)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.teal)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  OutlinedButton(onPressed: () => setDState(() => newDate = baseDate.add(const Duration(days: 7))), child: const Text('+1 Week (7 Days)', style: TextStyle(fontSize: 11))),
                  OutlinedButton(onPressed: () => setDState(() => newDate = baseDate.add(const Duration(days: 14))), child: const Text('+2 Weeks (14 Days)', style: TextStyle(fontSize: 11))),
                  OutlinedButton(onPressed: () => setDState(() => newDate = DateTime(baseDate.year, baseDate.month + 1, baseDate.day)), child: const Text('+1 Month', style: TextStyle(fontSize: 11))),
                  ElevatedButton.icon(icon: const Icon(Icons.calendar_today, size: 14), label: const Text('Custom Date', style: TextStyle(fontSize: 11)), onPressed: () async { final d = await showDatePicker(context: ctx, initialDate: newDate, firstDate: DateTime.now(), lastDate: DateTime(2035)); if (d != null) setDState(() => newDate = d); }),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545), foregroundColor: Colors.white),
              onPressed: () {
                setState(() {
                  tx.returnDueDate = DateFormat('yyyy-MM-dd').format(newDate);
                  tx.updatedAt = DateTime.now().toIso8601String();
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
                onDone();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Return Due Date extended to ${_fmtPrettyDate(tx.returnDueDate)}!')));
              },
              child: const Text('Save Due Date'),
            ),
          ],
        ),
      ),
    );
  }

  void _markItemReturned(StoreTx tx, VoidCallback onDone) async {
    if (!await _authenticateStoreKeeper()) return;
    setState(() {
      tx.isReturned = true;
      tx.updatedAt = DateTime.now().toIso8601String();
      transactions.add(StoreTx(id: const Uuid().v4(), type: 'RETURN', itemId: tx.itemId, itemName: tx.itemName, category: tx.category, uom: tx.uom, qty: tx.qty, date: DateFormat('yyyy-MM-dd').format(DateTime.now()), jpName: tx.jpName, serialNo: tx.serialNo, remarks: 'Returned from site', updatedAt: DateTime.now().toIso8601String()));
    });
    _saveData();
    _syncWithCloud(silent: true);
    onDone();
  }

  Widget _buildReturnsAndAlarmsScreen() {
    final now = DateTime.now();
    final returnList = transactions.where((t) => t.isReturnable && !t.isReturned && t.type == 'ISSUE').toList();
    returnList.sort((a, b) {
      final da = DateTime.tryParse(a.returnDueDate) ?? DateTime(2099);
      final db = DateTime.tryParse(b.returnDueDate) ?? DateTime(2099);
      final aOver = da.isBefore(now);
      final bOver = db.isBefore(now);
      if (aOver && !bOver) return -1;
      if (!aOver && bOver) return 1;
      return da.compareTo(db);
    });

    return Scaffold(
      body: returnList.isEmpty
          ? const Center(child: Text('No Active Returnable Items.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 80),
              itemCount: returnList.length,
              itemBuilder: (ctx, idx) {
                final t = returnList[idx];
                final isOverdue = (DateTime.tryParse(t.returnDueDate)?.isBefore(now) ?? false);
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: isOverdue ? Colors.red.shade50 : (touchedId == t.id ? const Color(0xFFFEF3C7) : Colors.white),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: isOverdue ? Colors.red : (touchedId == t.id ? const Color(0xFFF25F22) : Colors.black12), width: isOverdue || (touchedId == t.id) ? 2.0 : 1.0),
                  ),
                  child: ListTile(
                    onTap: () => _toggleTouch(t.id),
                    title: Text('${t.itemName} (${_fmtQty(t.qty)} ${t.uom})${t.serialNo.isNotEmpty ? " [Sr: ${t.serialNo}]" : ""}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('JP: ${t.jpName} | Due: ${_fmtPrettyDate(t.returnDueDate)}${t.hasAlarm ? " | Alarm Set" : ""}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton.icon(icon: const Icon(Icons.event_repeat, size: 14), label: const Text('Extend', style: TextStyle(fontSize: 11)), onPressed: () => _openExtendDueDateDialog(t, () => setState(() {}))),
                        const SizedBox(width: 6),
                        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: isOverdue ? Colors.red : Colors.teal), onPressed: () => _markItemReturned(t, () => setState(() {})), child: const Text('Return', style: TextStyle(color: Colors.white, fontSize: 11))),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

// =====================================================================
// JP PORTAL, MANAGEMENT, RECYCLE BIN, DASHBOARD & SETTINGS
// =====================================================================

  Widget _buildJpPortalScreen() {
    final myReqs = jpRequisitions.where((q) => q.jpName == _loggedJpName).toList();
    final myTx = transactions.where((t) => t.jpName == _loggedJpName).toList();

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const Material(
            color: Colors.white,
            elevation: 1,
            child: TabBar(
              labelColor: Color(0xFF0B2545),
              indicatorColor: Color(0xFFF25F22),
              labelStyle: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
              tabs: [
                Tab(icon: Icon(Icons.assignment, size: 18), text: 'Material Req'),
                Tab(icon: Icon(Icons.inventory, size: 18), text: 'Issued Ledger'),
                Tab(icon: Icon(Icons.checkroom, size: 18), text: 'PPE / Coverall'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                Scaffold(
                  floatingActionButton: FloatingActionButton.extended(
                    backgroundColor: const Color(0xFFF25F22),
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text('Create Material Request', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onPressed: () => _openJpCreateOrEditRequestDialog(),
                  ),
                  body: myReqs.isEmpty
                      ? Center(child: Text('No Requisitions created yet for $_loggedJpName.'))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(10, 10, 10, 80),
                          itemCount: myReqs.length,
                          itemBuilder: (ctx, idx) {
                            final req = myReqs[myReqs.length - 1 - idx];
                            final isDirect = req.reqNo.startsWith('DIRECT-') || req.remarks == 'Direct Issue from Store';
                            Color stColor = req.status == 'Issued' ? Colors.green : (req.status == 'Partial' ? Colors.blue : Colors.orange);
                            final canEdit = !isDirect && req.status != 'Issued';
                            final canDelete = !isDirect && req.status == 'Pending';

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: _cardTouchStyle(req.id, defaultBg: isDirect ? const Color(0xFFFFF7ED) : null, defaultBorder: isDirect ? const Color(0xFFF25F22) : null),
                              child: ExpansionTile(
                                onExpansionChanged: (_) => _toggleTouch(req.id),
                                title: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                  Expanded(child: Text(isDirect ? 'Direct Issue from Store' : 'Req #: ${req.reqNo}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                                  Row(children: [
                                    if (isDirect) ...[
                                      Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFF25F22), borderRadius: BorderRadius.circular(4)), child: const Text('DIRECT ISSUE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white))),
                                      const SizedBox(width: 4),
                                    ],
                                    Chip(label: Text(req.status, style: TextStyle(color: stColor, fontSize: 10, fontWeight: FontWeight.bold)), backgroundColor: stColor.withOpacity(0.12)),
                                  ]),
                                ]),
                                subtitle: Text(
                                  isDirect
                                      ? 'Direct Issue from Store | Date: ${_fmtPrettyDate(req.requestDate)} | Items: ${req.items.length}'
                                      : 'Date: ${_fmtPrettyDate(req.requestDate)} | Needed By: ${_fmtPrettyDate(req.requiredByDate)}\nItems: ${req.items.length}',
                                  style: TextStyle(fontSize: 11, color: isDirect ? Colors.deepOrange.shade900 : Colors.black54, fontWeight: isDirect ? FontWeight.w600 : FontWeight.normal),
                                ),
                                children: [
                                  ...req.items.map((i) => ListTile(dense: true, title: Text('${i.itemName} - ${isDirect ? "Direct Issued" : "Req"}: ${_fmtQty(i.reqQty)} ${i.uom}'), subtitle: Text('Issued: ${_fmtQty(i.issuedQty)} ${i.uom}${i.itemRemarks.isNotEmpty ? " | ${i.itemRemarks}" : ""}'))),
                                  if (canEdit || canDelete)
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          if (canDelete) OutlinedButton.icon(style: OutlinedButton.styleFrom(foregroundColor: Colors.red), icon: const Icon(Icons.delete, size: 14), label: const Text('Delete Request', style: TextStyle(fontSize: 11)), onPressed: () => _deleteJpOwnRequest(req)),
                                          if (canDelete && canEdit) const SizedBox(width: 8),
                                          if (canEdit) ElevatedButton.icon(icon: const Icon(Icons.edit, size: 14), label: const Text('Edit Qty / Items', style: TextStyle(fontSize: 11)), onPressed: () => _openJpCreateOrEditRequestDialog(existingReq: req)),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                myTx.isEmpty
                    ? Center(child: Text('No material issued yet to $_loggedJpName.'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 80),
                        itemCount: myTx.length,
                        itemBuilder: (ctx, idx) {
                          final t = myTx[myTx.length - 1 - idx];
                          return Card(
                            child: ListTile(
                              title: Text('${t.itemName} - ${_fmtQty(t.qty)} ${t.uom}${t.serialNo.isNotEmpty ? " (Sr: ${t.serialNo})" : ""}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              subtitle: Text('Date: ${_fmtPrettyDate(t.date)} | Type: ${t.type}${t.isReturnable ? (t.isReturned ? " | Returned" : " | Return Due: ${_fmtPrettyDate(t.returnDueDate)}") : ""}${t.remarks.isNotEmpty ? "\nNote: ${t.remarks}" : ""}'),
                            ),
                          );
                        },
                      ),
                _buildJpPpeTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteJpOwnRequest(JpRequisition req) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(title: const Text('Delete Request?'), content: Text('Delete request "${req.reqNo}" (${_fmtPrettyDate(req.requestDate)})? It will also be removed from Store & Cloud.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete'))]),
    );
    if (confirm != true) return;
    setState(() {
      jpRequisitions.removeWhere((r) => r.id == req.id);
      if (!deletedJpReqIds.contains(req.id)) deletedJpReqIds.add(req.id);
      recycleBin.insert(0, TrashItem(id: req.id, type: 'JP_REQUISITION', title: 'JP Request: ${req.reqNo} (${req.jpName})', subtitle: 'Deleted by JP | Date: ${req.requestDate}', deletedAt: DateTime.now().toIso8601String(), rawData: req.toMap()));
    });
    await _saveData();
    await _syncWithCloud(silent: false);
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request deleted and synced with Cloud!')));
  }

  void _openJpCreateOrEditRequestDialog({JpRequisition? existingReq}) {
    final bool isEdit = existingReq != null;
    String reqDate = isEdit ? existingReq.requestDate : DateFormat('yyyy-MM-dd').format(DateTime.now());
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final needDateCtrl = TextEditingController(
      text: isEdit ? existingReq.requiredByDate : DateFormat('yyyy-MM-dd').format(tomorrow),
    );
    String qSearch = '';

    final freqMap = _getRoutineFrequencyMapForJp(_loggedJpName);
    final sortedCatalog = _sortCatalogForJp(catalog, _loggedJpName);

    final Map<String, bool> chk = {};
    final Map<String, TextEditingController> qCtrls = {};
    final Map<String, TextEditingController> remCtrls = {};
    final Map<String, String> uomMap = {};
    final Map<String, double> issuedMap = {};

    for (var catItem in catalog) {
      chk[catItem.id] = false;
      qCtrls[catItem.id] = TextEditingController(text: '1');
      remCtrls[catItem.id] = TextEditingController();
      uomMap[catItem.id] = catItem.uom;
      issuedMap[catItem.id] = 0.0;
    }

    if (isEdit) {
      for (var line in existingReq.items) {
        chk[line.itemId] = true;
        qCtrls.putIfAbsent(line.itemId, () => TextEditingController()).text = line.reqQty.toString();
        remCtrls.putIfAbsent(line.itemId, () => TextEditingController()).text = line.itemRemarks;
        uomMap[line.itemId] = line.uom;
        issuedMap[line.itemId] = line.issuedQty;
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setDState) {
            final displayList = _filterCatalog(qSearch, source: sortedCatalog);
            final selectedCount = chk.values.where((v) => v).length;
            return Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B2545),
                foregroundColor: Colors.white,
                title: Text(isEdit ? 'Edit Request (${existingReq.reqNo})' : 'New Material Request', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                actions: [Center(child: Container(margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFF25F22), borderRadius: BorderRadius.circular(16)), child: Text('Selected: $selectedCount Items', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))))],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Request Date: ${_fmtPrettyDate(reqDate)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                          const SizedBox(height: 6),
                          const Text('Required By Date (Default: Next Day):', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0B2545))),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(child: TextField(controller: needDateCtrl, decoration: const InputDecoration(isDense: true, labelText: 'Required Date (YYYY-MM-DD) *', hintText: 'YYYY-MM-DD'))),
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(Icons.calendar_today, color: Color(0xFF0B2545)),
                                tooltip: 'Select Required Date',
                                onPressed: () async {
                                  final initDt = DateTime.tryParse(needDateCtrl.text.trim()) ?? tomorrow;
                                  final d = await showDatePicker(context: ctx, initialDate: initDt, firstDate: DateTime(2020), lastDate: DateTime(2035));
                                  if (d != null) setDState(() => needDateCtrl.text = DateFormat('yyyy-MM-dd').format(d));
                                },
                              ),
                              ActionChip(label: const Text('Today', style: TextStyle(fontSize: 10)), onPressed: () => setDState(() => needDateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now()))),
                              const SizedBox(width: 4),
                              ActionChip(label: const Text('Next Day', style: TextStyle(fontSize: 10)), onPressed: () => setDState(() => needDateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 1))))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 18), hintText: 'Search material by any part of name or category...'), onChanged: (v) => setDState(() => qSearch = v)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: displayList.isEmpty
                          ? const Center(child: Text('No matching material found.'))
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              itemCount: displayList.length,
                              itemBuilder: (ctx, idx) {
                                final item = displayList[idx];
                                final isChecked = chk[item.id] ?? false;
                                final ctrl = qCtrls[item.id]!;
                                final remCtrl = remCtrls[item.id]!;
                                final selectedUom = uomMap[item.id] ?? item.uom;
                                final alreadyIssued = issuedMap[item.id] ?? 0.0;
                                final isRoutine = (freqMap[item.id] ?? 0) > 0;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  decoration: BoxDecoration(color: isChecked ? const Color(0xFFFFF7ED) : (isRoutine ? const Color(0xFFF0F9FF) : Colors.white), borderRadius: BorderRadius.circular(8), border: Border.all(color: isChecked ? const Color(0xFFF25F22) : Colors.black12)),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      InkWell(
                                        onTap: alreadyIssued > 0 ? null : () => setDState(() => chk[item.id] = !isChecked),
                                        child: Row(
                                          children: [
                                            Checkbox(value: isChecked, onChanged: alreadyIssued > 0 ? null : (v) => setDState(() => chk[item.id] = v ?? false)),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(children: [
                                                    if (isRoutine) Container(margin: const EdgeInsets.only(right: 5), padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: const Color(0xFF0B2545), borderRadius: BorderRadius.circular(4)), child: const Text('ROUTINE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))),
                                                    Expanded(child: Text('${item.name} (${item.category})', style: TextStyle(fontWeight: isChecked || isRoutine ? FontWeight.bold : FontWeight.w500, fontSize: 13))),
                                                  ]),
                                                  if (alreadyIssued > 0) Text('Already Issued: ${_fmtQty(alreadyIssued)} $selectedUom', style: const TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (isChecked) ...[
                                        const SizedBox(height: 6),
                                        Padding(
                                          padding: const EdgeInsets.only(left: 12),
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Row(
                                              children: [
                                                const Text('Qty: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0B2545))),
                                                IconButton(constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero, icon: const Icon(Icons.remove_circle, size: 22, color: Colors.red), onPressed: () { double q = double.tryParse(ctrl.text) ?? 1; double minAllowed = alreadyIssued > 0 ? alreadyIssued : 1; if (q > minAllowed) { ctrl.text = (q - 1).toStringAsFixed(0); setDState(() {}); } }),
                                                SizedBox(width: 78, child: TextField(controller: ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 8)))),
                                                IconButton(constraints: const BoxConstraints(minWidth: 36, minHeight: 36), padding: EdgeInsets.zero, icon: const Icon(Icons.add_circle, size: 22, color: Colors.green), onPressed: () { double q = double.tryParse(ctrl.text) ?? 0; ctrl.text = (q + 1).toStringAsFixed(0); setDState(() {}); }),
                                                const SizedBox(width: 8),
                                                DropdownButton<String>(value: commonUoms.contains(selectedUom) ? selectedUom : commonUoms.first, items: commonUoms.map((u) => DropdownMenuItem(value: u, child: Text(u, style: const TextStyle(fontSize: 12)))).toList(), onChanged: (v) => setDState(() => uomMap[item.id] = v!)),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        TextField(controller: remCtrl, style: const TextStyle(fontSize: 12), decoration: const InputDecoration(isDense: true, labelText: 'Item Note / Reason (Optional)', hintText: 'Enter item note', contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8))),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.white, border: const Border(top: BorderSide(color: Colors.black12)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 4, offset: const Offset(0, -2))]),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Selected: $selectedCount Item(s)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0B2545))),
                          Row(
                            children: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                              const SizedBox(width: 6),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF25F22), foregroundColor: Colors.white),
                                onPressed: () {
                                  final parsedNeedDt = DateTime.tryParse(needDateCtrl.text.trim());
                                  if (parsedNeedDt == null) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text('Please enter valid Required Date (YYYY-MM-DD).')));
                                    return;
                                  }
                                  final needDate = DateFormat('yyyy-MM-dd').format(parsedNeedDt);
                                  final List<JpReqLine> lines = [];
                                  for (var item in catalog) {
                                    if (chk[item.id] == true) {
                                      double q = double.tryParse(qCtrls[item.id]?.text ?? '0') ?? 0;
                                      double issued = issuedMap[item.id] ?? 0.0;
                                      if (q < issued) q = issued;
                                      if (q > 0) {
                                        lines.add(JpReqLine(
                                          itemId: item.id,
                                          itemName: item.name,
                                          uom: uomMap[item.id] ?? item.uom,
                                          reqQty: q,
                                          issuedQty: issued,
                                          itemRemarks: remCtrls[item.id]?.text.trim() ?? '',
                                        ));
                                      }
                                    }
                                  }
                                  if (lines.isEmpty) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Please select at least 1 item.')));
                                    return;
                                  }
                                  setState(() {
                                    if (isEdit) {
                                      existingReq.requiredByDate = needDate;
                                      existingReq.items = lines;
                                      existingReq.isEdited = true;
                                      existingReq.lastEditedAt = DateFormat('hh:mm a').format(DateTime.now());
                                      bool allFull = lines.every((l) => l.issuedQty >= l.reqQty);
                                      bool anyIssued = lines.any((l) => l.issuedQty > 0);
                                      existingReq.status = allFull ? 'Issued' : (anyIssued ? 'Partial' : 'Pending');
                                      existingReq.updatedAt = DateTime.now().toIso8601String();
                                    } else {
                                      jpRequisitions.add(JpRequisition(
                                        id: const Uuid().v4(),
                                        reqNo: 'JPREQ-${DateFormat('yyMMdd').format(DateTime.now())}-${jpRequisitions.length + 1}',
                                        jpName: _loggedJpName,
                                        requestDate: reqDate,
                                        requiredByDate: needDate,
                                        items: lines,
                                        updatedAt: DateTime.now().toIso8601String(),
                                      ));
                                    }
                                  });
                                  _saveData();
                                  _syncWithCloud(silent: false);
                                  Navigator.pop(ctx);
                                },
                                child: Text(isEdit ? 'Save ($selectedCount)' : 'Send to Store ($selectedCount)'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildManagementPortalScreen() {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
        title: const Text('Management Audit (Requested vs Issued)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        actions: [
          Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: _buildCloudStatusBadge(darkBg: true)),
          IconButton(icon: const Icon(Icons.table_chart), tooltip: 'Export Excel (.xlsx)', onPressed: () => _exportManagementAuditDoc(isPdf: false)),
          IconButton(icon: const Icon(Icons.picture_as_pdf), tooltip: 'Export PDF (.pdf)', onPressed: () => _exportManagementAuditDoc(isPdf: true)),
        ],
      ),
      body: jpRequisitions.isEmpty
          ? const Center(child: Text('No JP Requisition records found.'))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: jpRequisitions.length,
              itemBuilder: (ctx, idx) {
                final req = jpRequisitions[jpRequisitions.length - 1 - idx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ExpansionTile(
                    title: Text('${req.jpName} (Req: ${req.reqNo})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('Requested Date: ${_fmtPrettyDate(req.requestDate)} | Needed By: ${_fmtPrettyDate(req.requiredByDate)}\nStatus: ${req.status}'),
                    children: req.items.map((line) {
                      double pending = (line.reqQty - line.issuedQty).clamp(0.0, double.infinity);
                      return ListTile(dense: true, title: Text(line.itemName, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text('Requested: ${_fmtQty(line.reqQty)} ${line.uom} | Issued: ${_fmtQty(line.issuedQty)} ${line.uom}'), trailing: Text('Pending: ${_fmtQty(pending)}', style: TextStyle(color: pending > 0 ? Colors.red : Colors.green, fontWeight: FontWeight.bold)));
                    }).toList(),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _exportManagementAuditDoc({bool isPdf = false}) async {
    final dir = await _promptFolderSelection();
    if (dir == null) return;
    final nowStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final List<List<String>> rows = [];
    int sr = 1;
    for (var r in jpRequisitions) {
      for (var l in r.items) {
        double pend = (l.reqQty - l.issuedQty).clamp(0.0, double.infinity);
        rows.add(['${sr++}', r.jpName, r.reqNo, _fmtPrettyDate(r.requestDate), _fmtPrettyDate(r.requiredByDate), l.itemName.toUpperCase(), '${_fmtQty(l.reqQty)} ${l.uom}', '${_fmtQty(l.issuedQty)} ${l.uom}', '${_fmtQty(pend)} ${l.uom}', r.status]);
      }
    }
    final sec = _ExportSection(title: '', headers: const ['Sr. No.', 'JP Name', 'Req No', 'Request Date', 'Needed By', 'Item Name', 'Requested Qty', 'Issued Qty', 'Pending Qty', 'Status'], rows: rows, colWidths: const [8, 22, 18, 15, 15, 36, 14, 14, 14, 13], leftAlignCols: const {1, 5});
    final sub = 'Generated: ${DateFormat('dd-MMM-yyyy hh:mm a').format(DateTime.now())}   |   Total JP Requisitions: ${jpRequisitions.length}';
    if (!isPdf) {
      final file = await _generateProfessionalExcel(dir: dir, fileName: 'Management_Audit_$nowStr.xlsx', sheetName: 'Management Audit', reportTitle: 'SAARI GENERAL STORE - MANAGEMENT AUDIT (REQUESTED VS ISSUED)', reportSubtitle: sub, sections: [sec]);
      _showExportSuccessDialog('Excel (.xlsx) Exported', file.path);
    } else {
      final file = await _generateProfessionalPdf(dir: dir, fileName: 'Management_Audit_$nowStr.pdf', reportTitle: 'SAARI GENERAL STORE - MANAGEMENT AUDIT (REQUESTED VS ISSUED)', reportSubtitle: sub, sections: [sec]);
      _showExportSuccessDialog('PDF (.pdf) Exported', file.path);
    }
  }

  void _openRecycleBinScreen({VoidCallback? onChanged}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (ctx, setTrashState) => Scaffold(
            appBar: AppBar(title: const Text('Recycle Bin (Restore / Delete)'), backgroundColor: const Color(0xFF0B2545), foregroundColor: Colors.white),
            body: recycleBin.isEmpty
                ? const Center(child: Text('Recycle Bin is Empty.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: recycleBin.length,
                    itemBuilder: (ctx, idx) {
                      final item = recycleBin[idx];
                      return Card(
                        child: ListTile(
                          title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${item.subtitle}\nDeleted: ${item.deletedAt}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                onPressed: () {
                                  setState(() {
                                    recycleBin.removeWhere((t) => t.id == item.id);
                                    if (item.type == 'ITEM') {
                                      deletedItemIds.remove(item.id);
                                      catalog.add(CatalogItem.fromMap(item.rawData)..updatedAt = DateTime.now().toIso8601String());
                                    }
                                    if (item.type == 'JP') {
                                      deletedJpIds.remove(item.id);
                                      jpList.add(JpProfile.fromMap(item.rawData)..updatedAt = DateTime.now().toIso8601String());
                                    }
                                    if (item.type == 'REQUISITION') {
                                      deletedReqIds.remove(item.id);
                                      requisitions.add(MaterialRequisition.fromMap(item.rawData)..updatedAt = DateTime.now().toIso8601String());
                                    }
                                    if (item.type == 'TX') {
                                      deletedTxIds.remove(item.id);
                                      transactions.add(StoreTx.fromMap(item.rawData)..updatedAt = DateTime.now().toIso8601String());
                                    }
                                    if (item.type == 'JP_REQUISITION') {
                                      deletedJpReqIds.remove(item.id);
                                      jpRequisitions.add(JpRequisition.fromMap(item.rawData)..updatedAt = DateTime.now().toIso8601String());
                                    }
                                    if (item.type == 'PPE_EMP') {
                                      deletedPpeEmployeeIds.remove(item.id);
                                      ppeEmployees.add(PpeEmployee.fromMap(item.rawData)..updatedAt = DateTime.now().toIso8601String());
                                    }
                                    if (item.type == 'PPE_REQ') {
                                      deletedPpeRequestIds.remove(item.id);
                                      ppeRequests.add(PpeRequest.fromMap(item.rawData)..updatedAt = DateTime.now().toIso8601String());
                                    }
                                  });
                                  _saveData();
                                  _syncWithCloud(silent: true);
                                  setTrashState(() {});
                                  onChanged?.call();
                                },
                                child: const Text('Restore', style: TextStyle(color: Colors.white, fontSize: 11)),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_forever, color: Colors.red),
                                tooltip: 'Delete Permanently',
                                onPressed: () {
                                  setState(() => recycleBin.removeWhere((t) => t.id == item.id));
                                  _saveData();
                                  setTrashState(() {});
                                  onChanged?.call();
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_activeRole == 'NONE') return _buildGatewayScreen();

    if (_activeRole == 'JP') {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0B2545),
          foregroundColor: Colors.white,
          title: Text('Site Portal - $_loggedJpName', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          actions: [
            Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: _buildCloudStatusBadge(darkBg: true)),
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () {
                setState(() {
                  _activeRole = 'NONE';
                  _loggedJpName = '';
                  _rememberedJpName = '';
                  _rememberedJpUsername = '';
                });
                _saveData();
              },
            ),
          ],
        ),
        body: _buildJpPortalScreen(),
      );
    }

    if (_activeRole == 'MANAGEMENT') {
      return Scaffold(
        body: _buildManagementPortalScreen(),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color(0xFF0B2545),
          icon: const Icon(Icons.logout, color: Colors.white),
          label: const Text('Exit / Logout', style: TextStyle(color: Colors.white)),
          onPressed: () => setState(() => _activeRole = 'NONE'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2545),
        foregroundColor: Colors.white,
        title: const Text('SAARI STORE (ADMIN)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        actions: [
          Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: _buildCloudStatusBadge(darkBg: true)),
          IconButton(icon: const Icon(Icons.restore_from_trash), tooltip: 'Recycle Bin', onPressed: () => _openRecycleBinScreen()),
          IconButton(icon: const Icon(Icons.cloud_sync), tooltip: 'Sync Cloud', onPressed: () => _syncWithCloud(silent: false)),
          IconButton(icon: const Icon(Icons.logout), tooltip: 'Logout / Lock', onPressed: () => setState(() => _activeRole = 'NONE')),
        ],
      ),
      body: _buildCurrentStoreScreen(),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
        ),
        child: NavigationBar(
          selectedIndex: _navIndex.clamp(0, 7),
          onDestinationSelected: (i) async {
            if (i == 7 && _navIndex != 7) {
              if (!await _authenticateStoreKeeper()) return;
            }
            if (mounted) setState(() => _navIndex = i);
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.notification_important), label: 'JP Req'),
            NavigationDestination(icon: Icon(Icons.post_add), label: 'Central'),
            NavigationDestination(icon: Icon(Icons.groups), label: 'JPs'),
            NavigationDestination(icon: Icon(Icons.assignment_return), label: 'Returns'),
            NavigationDestination(icon: Icon(Icons.inventory_2), label: 'Items'),
            NavigationDestination(icon: Icon(Icons.checkroom), label: 'PPE'),
            NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStoreScreen() {
    if (_navIndex == 0) return _buildDashboardScreen();
    if (_navIndex == 1) return _buildJpRequisitionsApprovalScreen();
    if (_navIndex == 2) return _buildRequisitionsScreen();
    if (_navIndex == 3) return _buildJpScreen();
    if (_navIndex == 4) return _buildReturnsAndAlarmsScreen();
    if (_navIndex == 5) {
      return DefaultTabController(
        length: 2,
        child: Scaffold(appBar: const TabBar(labelColor: Color(0xFF0B2545), tabs: [Tab(text: 'Catalog'), Tab(text: 'Stock Balance')]), body: TabBarView(children: [_buildCatalogScreen(), _buildStockBalanceScreen()])),
      );
    }
    if (_navIndex == 6) return _buildStorePpeScreen();
    return _buildSettingsScreen();
  }

  Widget _buildDashboardScreen() {
    final now = DateTime.now();
    final overdue = transactions.where((t) => t.isReturnable && !t.isReturned && t.type == 'ISSUE' && (DateTime.tryParse(t.returnDueDate)?.isBefore(now) ?? false)).toList();
    final pendingJpCount = jpRequisitions.where((q) => q.status == 'Pending').length;
    final pendingOutCount = _getPendingSentOutItems().length;
    final pendingPpeCount = ppeRequests.where((p) => p.status == 'Pending').length;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (_securityUpdatedAt.isEmpty)
          Card(
            color: Colors.red.shade100,
            child: ListTile(
              leading: const Icon(Icons.security, color: Colors.red),
              title: const Text('Default Password (1234) Active!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.red)),
              subtitle: const Text('Tap here to open Settings and update your default password across all devices.'),
              onTap: () => setState(() => _navIndex = 7),
            ),
          ),
        if (pendingJpCount > 0)
          Card(color: Colors.orange.shade100, child: ListTile(leading: const Icon(Icons.notifications_active, color: Colors.deepOrange), title: Text('$pendingJpCount New Site Requisition(s) Pending Review!', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), subtitle: const Text('Tap "JP Req" tab to review and issue material.'), onTap: () => setState(() => _navIndex = 1))),
        if (pendingPpeCount > 0)
          Card(color: Colors.blue.shade50, child: ListTile(leading: const Icon(Icons.checkroom, color: Color(0xFF0B2545)), title: Text('$pendingPpeCount PPE / Coverall Request(s) Pending!', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0B2545))), subtitle: const Text('Tap "PPE" tab to export Excel or update item status.'), onTap: () => setState(() => _navIndex = 6))),
        if (pendingOutCount > 0)
          Card(color: Colors.teal.shade50, child: ListTile(leading: const Icon(Icons.build_circle, color: Colors.teal), title: Text('$pendingOutCount Machine/Tool(s) Sent Out - Pending Return', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), subtitle: const Text('Tap "Central" tab to track or request their return.'), onTap: () => setState(() => _navIndex = 2))),
        if (overdue.isNotEmpty)
          Card(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${overdue.length} Returnable Items OVERDUE!', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 12)),
                ...overdue.take(3).map((t) => Text('• ${t.itemName} (${_fmtQty(t.qty)} ${t.uom}) to ${t.jpName} - Due: ${_fmtPrettyDate(t.returnDueDate)}', style: const TextStyle(fontSize: 11))),
              ]),
            ),
          ),
        Card(
          color: const Color(0xFF0B2545),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              'Total Catalog Items: ${catalog.length}\nTotal JPs Active: ${jpList.length}\nPPE Staff/Workers: ${ppeEmployees.length} (Requests: ${ppeRequests.length})\nCloud Status: $_lastSyncStatus',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsScreen() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const Text('Store & Cloud Settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(
          color: _cloudConnectionState == 'OFFLINE' ? Colors.red.shade50 : (_cloudConnectionState == 'ONLINE' || _cloudConnectionState == 'RECONNECTED' ? Colors.green.shade50 : Colors.grey.shade100),
          child: ListTile(
            leading: Icon(
              _cloudConnectionState == 'OFFLINE' ? Icons.cloud_off : (_cloudConnectionState == 'ONLINE' || _cloudConnectionState == 'RECONNECTED' ? Icons.cloud_done : Icons.cloud_queue),
              color: _cloudConnectionState == 'OFFLINE' ? Colors.red : (_cloudConnectionState == 'ONLINE' || _cloudConnectionState == 'RECONNECTED' ? Colors.green : Colors.grey),
            ),
            title: Text('Firebase Status: $_lastSyncStatus', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            subtitle: Text(_firebaseUrl.trim().isEmpty ? 'Enter your Firebase Database URL below to enable cloud sync.' : (_lastSyncError.isNotEmpty ? 'Error: $_lastSyncError' : 'URL: $_firebaseUrl'), style: const TextStyle(fontSize: 11)),
            trailing: _buildCloudStatusBadge(darkBg: false),
          ),
        ),
        const SizedBox(height: 10),
        TextField(controller: _settingsUrlCtrl, decoration: const InputDecoration(labelText: 'Firebase URL', hintText: 'https://saari-store-default-rtdb.firebaseio.com')),
        const SizedBox(height: 8),
        TextField(controller: _settingsKeyCtrl, decoration: const InputDecoration(labelText: 'Branch Key', hintText: 'saari_general_store')),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.cloud_sync),
                label: const Text('Save Firebase & Test Connection'),
                onPressed: () {
                  setState(() {
                    _firebaseUrl = _settingsUrlCtrl.text.trim();
                    _cloudStoreId = _settingsKeyCtrl.text.trim().isEmpty ? _defaultCloudStoreId : _settingsKeyCtrl.text.trim();
                  });
                  _saveData();
                  _syncWithCloud(silent: false);
                },
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () {
                setState(() {
                  _firebaseUrl = _defaultFirebaseUrl;
                  _cloudStoreId = _defaultCloudStoreId;
                  _settingsUrlCtrl.text = _defaultFirebaseUrl;
                  _settingsKeyCtrl.text = _defaultCloudStoreId;
                });
                _saveData();
                _syncWithCloud(silent: false);
              },
              child: const Text('Default URL'),
            ),
          ],
        ),
        const Divider(height: 24),
        ListTile(
          title: const Text('Store Keeper Password (Syncs Everywhere)', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('Tap to change admin password across all devices'),
          trailing: ElevatedButton(
            onPressed: () {
              final nCtrl = TextEditingController();
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Change Store Password'),
                  content: TextField(controller: nCtrl, autofocus: true, textInputAction: TextInputAction.done, decoration: const InputDecoration(labelText: 'New Password', hintText: 'Enter new password'), onSubmitted: (_) { if (nCtrl.text.trim().isNotEmpty) { setState(() { _storePassword = nCtrl.text.trim(); _securityUpdatedAt = DateTime.now().toIso8601String(); }); _saveData(); _syncWithCloud(silent: false); Navigator.pop(ctx); } }),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), ElevatedButton(onPressed: () { if (nCtrl.text.trim().isNotEmpty) { setState(() { _storePassword = nCtrl.text.trim(); _securityUpdatedAt = DateTime.now().toIso8601String(); }); _saveData(); _syncWithCloud(silent: false); Navigator.pop(ctx); } }, child: const Text('Save & Sync'))],
                ),
              );
            },
            child: const Text('Change'),
          ),
        ),
        ListTile(
          title: const Text('Management PIN (Syncs Everywhere)', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('Current: $_managementPin'),
          trailing: ElevatedButton(
            onPressed: () {
              final nCtrl = TextEditingController();
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Change Management PIN'),
                  content: TextField(controller: nCtrl, autofocus: true, keyboardType: TextInputType.number, textInputAction: TextInputAction.done, decoration: const InputDecoration(labelText: 'New Management PIN', hintText: 'Enter numeric PIN'), onSubmitted: (_) { if (nCtrl.text.trim().isNotEmpty) { setState(() { _managementPin = nCtrl.text.trim(); _securityUpdatedAt = DateTime.now().toIso8601String(); }); _saveData(); _syncWithCloud(silent: false); Navigator.pop(ctx); } }),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), ElevatedButton(onPressed: () { if (nCtrl.text.trim().isNotEmpty) { setState(() { _managementPin = nCtrl.text.trim(); _securityUpdatedAt = DateTime.now().toIso8601String(); }); _saveData(); _syncWithCloud(silent: false); Navigator.pop(ctx); } }, child: const Text('Save & Sync'))],
                ),
              );
            },
            child: const Text('Change'),
          ),
        ),
        ListTile(
          title: const Text('Master Recovery Key (Syncs Everywhere)', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('Current Key: $_recoveryKey'),
          trailing: ElevatedButton(
            onPressed: () {
              final nCtrl = TextEditingController(text: _recoveryKey);
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Change Master Recovery Key'),
                  content: TextField(controller: nCtrl, autofocus: true, textInputAction: TextInputAction.done, decoration: const InputDecoration(labelText: 'New Master Recovery Key', hintText: 'Enter secret recovery key'), onSubmitted: (_) { if (nCtrl.text.trim().isNotEmpty) { setState(() { _recoveryKey = nCtrl.text.trim(); _securityUpdatedAt = DateTime.now().toIso8601String(); }); _saveData(); _syncWithCloud(silent: false); Navigator.pop(ctx); } }),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')), ElevatedButton(onPressed: () { if (nCtrl.text.trim().isNotEmpty) { setState(() { _recoveryKey = nCtrl.text.trim(); _securityUpdatedAt = DateTime.now().toIso8601String(); }); _saveData(); _syncWithCloud(silent: false); Navigator.pop(ctx); } }, child: const Text('Save & Sync'))],
                ),
              );
            },
            child: const Text('Change'),
          ),
        ),
      ],
    );
  }
}
