// =====================================================================
// PART 1 OF 3: IMPORTS, MODELS, STORAGE, AUTH, SYNC & FILE PICKER
// =====================================================================

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:excel/excel.dart' as xl;
import 'package:file_picker/file_picker.dart';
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
  String itemId, itemName, uom, receivingDate, remarks;
  double prevStock, reqQty, receivedQty;
  RequisitionLine({
    required this.itemId,
    required this.itemName,
    required this.uom,
    required this.prevStock,
    required this.reqQty,
    this.receivedQty = 0.0,
    this.receivingDate = '',
    this.remarks = '',
  });
  Map<String, dynamic> toMap() => {
        'itemId': itemId,
        'itemName': itemName,
        'uom': uom,
        'prevStock': prevStock,
        'reqQty': reqQty,
        'receivedQty': receivedQty,
        'receivingDate': receivingDate,
        'remarks': remarks,
      };
  factory RequisitionLine.fromMap(Map<String, dynamic> m) => RequisitionLine(
        itemId: m['itemId'] ?? '',
        itemName: m['itemName'] ?? '',
        uom: m['uom'] ?? 'Pcs',
        prevStock: (m['prevStock'] as num?)?.toDouble() ?? 0.0,
        reqQty: (m['reqQty'] as num?)?.toDouble() ?? 0.0,
        receivedQty: (m['receivedQty'] as num?)?.toDouble() ?? 0.0,
        receivingDate: m['receivingDate'] ?? '',
        remarks: m['remarks'] ?? '',
      );
}

class SentToolRecord {
  String id,
      itemId,
      itemName,
      uom,
      serialNo,
      sentDate,
      purpose,
      sentTo,
      requisitionId,
      requisitionNo,
      status,
      returnRequestedInReqId,
      returnRequestedInReqNo,
      returnedDate,
      updatedAt;
  double qty;
  SentToolRecord({
    required this.id,
    this.itemId = '',
    required this.itemName,
    this.uom = 'Pcs',
    this.qty = 1.0,
    this.serialNo = '',
    required this.sentDate,
    this.purpose = '',
    this.sentTo = '',
    this.requisitionId = '',
    this.requisitionNo = '',
    this.status = 'Sent Out',
    this.returnRequestedInReqId = '',
    this.returnRequestedInReqNo = '',
    this.returnedDate = '',
    required this.updatedAt,
  });
  Map<String, dynamic> toMap() => {
        'id': id,
        'itemId': itemId,
        'itemName': itemName,
        'uom': uom,
        'qty': qty,
        'serialNo': serialNo,
        'sentDate': sentDate,
        'purpose': purpose,
        'sentTo': sentTo,
        'requisitionId': requisitionId,
        'requisitionNo': requisitionNo,
        'status': status,
        'returnRequestedInReqId': returnRequestedInReqId,
        'returnRequestedInReqNo': returnRequestedInReqNo,
        'returnedDate': returnedDate,
        'updatedAt': updatedAt,
      };
  factory SentToolRecord.fromMap(Map<String, dynamic> m) => SentToolRecord(
        id: m['id'] ?? '',
        itemId: m['itemId'] ?? '',
        itemName: m['itemName'] ?? '',
        uom: m['uom'] ?? 'Pcs',
        qty: (m['qty'] as num?)?.toDouble() ?? 1.0,
        serialNo: m['serialNo'] ?? '',
        sentDate: m['sentDate'] ?? '',
        purpose: m['purpose'] ?? '',
        sentTo: m['sentTo'] ?? '',
        requisitionId: m['requisitionId'] ?? '',
        requisitionNo: m['requisitionNo'] ?? '',
        status: m['status'] ?? 'Sent Out',
        returnRequestedInReqId: m['returnRequestedInReqId'] ?? '',
        returnRequestedInReqNo: m['returnRequestedInReqNo'] ?? '',
        returnedDate: m['returnedDate'] ?? '',
        updatedAt: m['updatedAt'] ?? '',
      );
}

class MaterialRequisition {
  String id, reqNo, date, targetStore, status, remarks, updatedAt;
  List<RequisitionLine> items;
  List<String> sentToolIds;
  List<String> returnRequestedToolIds;
  MaterialRequisition({
    required this.id,
    required this.reqNo,
    required this.date,
    required this.targetStore,
    this.status = 'Sent',
    this.remarks = '',
    required this.items,
    List<String>? sentToolIds,
    List<String>? returnRequestedToolIds,
    required this.updatedAt,
  })  : sentToolIds = sentToolIds ?? [],
        returnRequestedToolIds = returnRequestedToolIds ?? [];

  Map<String, dynamic> toMap() => {
        'id': id,
        'reqNo': reqNo,
        'date': date,
        'targetStore': targetStore,
        'status': status,
        'remarks': remarks,
        'items': items.map((i) => i.toMap()).toList(),
        'sentToolIds': sentToolIds,
        'returnRequestedToolIds': returnRequestedToolIds,
        'updatedAt': updatedAt,
      };
  factory MaterialRequisition.fromMap(Map<String, dynamic> m) =>
      MaterialRequisition(
        id: m['id'] ?? '',
        reqNo: m['reqNo'] ?? '',
        date: m['date'] ?? '',
        targetStore: m['targetStore'] ?? '',
        status: m['status'] ?? 'Sent',
        remarks: m['remarks'] ?? '',
        items: (m['items'] as List? ?? [])
            .map((i) => RequisitionLine.fromMap(i))
            .toList(),
        sentToolIds: List<String>.from(m['sentToolIds'] ?? []),
        returnRequestedToolIds:
            List<String>.from(m['returnRequestedToolIds'] ?? []),
        updatedAt: m['updatedAt'] ?? '',
      );
}

class StoreTx {
  String id,
      type,
      itemId,
      itemName,
      category,
      uom,
      date,
      jpName,
      sourceOrPerson,
      returnDueDate,
      remarks,
      requisitionId,
      serialNo,
      updatedAt;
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
  String id, name, location, updatedAt;
  JpProfile(
      {required this.id,
      required this.name,
      this.location = '',
      required this.updatedAt});
  Map<String, dynamic> toMap() =>
      {'id': id, 'name': name, 'location': location, 'updatedAt': updatedAt};
  factory JpProfile.fromMap(Map<String, dynamic> m) => JpProfile(
        id: m['id'] ?? '',
        name: m['name'] ?? '',
        location: m['location'] ?? '',
        updatedAt: m['updatedAt'] ?? '',
      );
}

class TrashItem {
  String id, type, title, subtitle, deletedAt;
  Map<String, dynamic> rawData;
  TrashItem(
      {required this.id,
      required this.type,
      required this.title,
      required this.subtitle,
      required this.deletedAt,
      required this.rawData});
  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'title': title,
        'subtitle': subtitle,
        'deletedAt': deletedAt,
        'rawData': rawData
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

class MainStoreScreen extends StatefulWidget {
  const MainStoreScreen({super.key});
  @override
  State<MainStoreScreen> createState() => _MainStoreScreenState();
}

class _MainStoreScreenState extends State<MainStoreScreen> {
  int _navIndex = 0;
  Timer? _autoSyncTimer;

  List<CatalogItem> catalog = [];
  List<JpProfile> jpList = [];
  List<StoreTx> transactions = [];
  List<MaterialRequisition> requisitions = [];
  List<SentToolRecord> sentTools = [];
  List<TrashItem> recycleBin = [];

  List<String> deletedItemIds = [],
      deletedJpIds = [],
      deletedTxIds = [],
      deletedReqIds = [],
      deletedSentToolIds = [];
  List<String> permanentlyDeletedIds = [];
  String? touchedId;

  // Search & Focus Controllers for Keyboard Operation
  final TextEditingController _storeSearchCtrl = TextEditingController();
  final TextEditingController _pendingSearchCtrl = TextEditingController();
  final TextEditingController _returnSearchCtrl = TextEditingController();
  final TextEditingController _reqSearchCtrl = TextEditingController();
  final TextEditingController _jpSearchCtrl = TextEditingController();

  final FocusNode _storeSearchFocus = FocusNode();
  final FocusNode _pendingSearchFocus = FocusNode();
  final FocusNode _returnSearchFocus = FocusNode();
  final FocusNode _reqSearchFocus = FocusNode();
  final FocusNode _jpSearchFocus = FocusNode();

  final List<String> commonUoms = [
    'Pcs',
    'Mtr',
    'Kg',
    'Ltr',
    'Box',
    'Ctn',
    'Roll',
    'Set',
    'Pair',
    'Drum',
    'Can',
    'Pkt',
    'Bundle',
    'Bag',
    'Sheet'
  ];
  final List<String> commonCategories = [
    'General',
    'Tools & Tackles',
    'Safety & PPE',
    'Electrical',
    'Mechanical Spares',
    'Welding Consumables',
    'Chemical & Paint',
    'Civil Material'
  ];

  String _securityPin = '1234',
      _firebaseUrl = '',
      _cloudStoreId = 'saari_general_store',
      _lastSyncStatus = 'Not Synced';
  bool _isSyncing = false, _isSettingsUnlocked = false;

  @override
  void initState() {
    super.initState();
    _loadData().then((_) {
      if (_firebaseUrl.isNotEmpty) {
        _syncWithCloud(silent: true);
      }
      _startAutoSync();
    });
  }

  @override
  void dispose() {
    _autoSyncTimer?.cancel();
    _storeSearchCtrl.dispose();
    _pendingSearchCtrl.dispose();
    _returnSearchCtrl.dispose();
    _reqSearchCtrl.dispose();
    _jpSearchCtrl.dispose();
    _storeSearchFocus.dispose();
    _pendingSearchFocus.dispose();
    _returnSearchFocus.dispose();
    _reqSearchFocus.dispose();
    _jpSearchFocus.dispose();
    super.dispose();
  }

  void _startAutoSync() {
    _autoSyncTimer?.cancel();
    _autoSyncTimer = Timer.periodic(const Duration(seconds: 12), (timer) {
      if (_firebaseUrl.trim().isNotEmpty && mounted && !_isSyncing) {
        _syncWithCloud(silent: true);
      }
    });
  }

  void _toggleTouch(String id) {
    setState(() {
      touchedId = (touchedId == id) ? null : id;
    });
  }

  BoxDecoration _cardTouchStyle(String id,
      {Color? defaultBg, Color? defaultBorder}) {
    final isT = (touchedId == id);
    return BoxDecoration(
      color: isT ? const Color(0xFFFEF3C7) : (defaultBg ?? Colors.white),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
          color:
              isT ? const Color(0xFFF25F22) : (defaultBorder ?? Colors.black12),
          width: isT ? 2.2 : 1.0),
    );
  }

  String _formatSheetDate(String raw) {
    if (raw.trim().isEmpty) return '';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw;
    return DateFormat('dd-MMM-yyyy').format(dt);
  }

  int _daysElapsed(String raw) {
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return 0;
    return DateTime.now().difference(dt).inDays;
  }

  String _fmtQty(double q) {
    if (q == q.roundToDouble()) return q.toInt().toString();
    return q.toStringAsFixed(2);
  }

  Widget _shortcutBadge(String keyText, {bool light = false}) {
    return Container(
      margin: const EdgeInsets.only(left: 5),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: light
            ? Colors.white.withOpacity(0.2)
            : Colors.black.withOpacity(0.08),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
            color: light ? Colors.white54 : Colors.black26, width: 0.7),
      ),
      child: Text(
        keyText,
        style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.bold,
            color: light ? Colors.white : Colors.black87),
      ),
    );
  }

  Future<void> _navigateToTab(int index) async {
    if (index == 6 && !_isSettingsUnlocked) {
      if (await _authenticateAction('Open Settings')) {
        if (!mounted) return;
        setState(() {
          _isSettingsUnlocked = true;
          _navIndex = index;
        });
      }
      return;
    }
    setState(() => _navIndex = index);
  }

  void _handleKeyboardAction(String action) {
    if (!mounted) return;
    switch (action) {
      case 'NAV_0':
        _navigateToTab(0);
        break;
      case 'NAV_1':
        _navigateToTab(1);
        break;
      case 'NAV_2':
        _navigateToTab(2);
        break;
      case 'NAV_3':
        _navigateToTab(3);
        break;
      case 'NAV_4':
        _navigateToTab(4);
        break;
      case 'NAV_5':
        _navigateToTab(5);
        break;
      case 'NAV_6':
        _navigateToTab(6);
        break;
      case 'SYNC':
        _syncWithCloud(silent: false);
        break;
      case 'RECYCLE':
        _openRecycleBinScreen();
        break;
      case 'NEW':
        if (_navIndex == 1) _openRequisitionDialog();
        if (_navIndex == 3) _openJpDialog();
        if (_navIndex == 5) _openCatalogItemDialog();
        break;
      case 'SEARCH':
        if (_navIndex == 1) _reqSearchFocus.requestFocus();
        if (_navIndex == 2) _pendingSearchFocus.requestFocus();
        if (_navIndex == 3) _jpSearchFocus.requestFocus();
        if (_navIndex == 4) _returnSearchFocus.requestFocus();
        if (_navIndex == 5) _storeSearchFocus.requestFocus();
        break;
      case 'EXPORT_EXCEL':
        if (_navIndex == 2) {
          _exportPendingItemsList(isPdf: false);
        } else if (_navIndex == 5) {
          _exportStockDoc(isPdf: false);
        }
        break;
      case 'EXPORT_PDF':
        if (_navIndex == 2) {
          _exportPendingItemsList(isPdf: true);
        } else if (_navIndex == 5) {
          _exportStockDoc(isPdf: true);
        }
        break;
    }
  }

  // ===================================================================
  // STORAGE & AUTHENTICATION
  // ===================================================================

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
          catalog = (data['catalog'] as List? ?? [])
              .map((x) => CatalogItem.fromMap(x))
              .toList();
          jpList = (data['jpList'] as List? ?? [])
              .map((x) => JpProfile.fromMap(x))
              .toList();
          transactions = (data['transactions'] as List? ?? [])
              .map((x) => StoreTx.fromMap(x))
              .toList();
          requisitions = (data['requisitions'] as List? ?? [])
              .map((x) => MaterialRequisition.fromMap(x))
              .toList();
          sentTools = (data['sentTools'] as List? ?? [])
              .map((x) => SentToolRecord.fromMap(x))
              .toList();
          recycleBin = (data['recycleBin'] as List? ?? [])
              .map((x) => TrashItem.fromMap(x))
              .toList();
          if (data['deletedItemIds'] != null) {
            deletedItemIds = List<String>.from(data['deletedItemIds']);
          }
          if (data['deletedJpIds'] != null) {
            deletedJpIds = List<String>.from(data['deletedJpIds']);
          }
          if (data['deletedTxIds'] != null) {
            deletedTxIds = List<String>.from(data['deletedTxIds']);
          }
          if (data['deletedReqIds'] != null) {
            deletedReqIds = List<String>.from(data['deletedReqIds']);
          }
          if (data['deletedSentToolIds'] != null) {
            deletedSentToolIds = List<String>.from(data['deletedSentToolIds']);
          }
          if (data['permanentlyDeletedIds'] != null) {
            permanentlyDeletedIds =
                List<String>.from(data['permanentlyDeletedIds']);
          }
          if (data['securityPin'] != null) {
            _securityPin = data['securityPin'].toString();
          }
          if (data['firebaseUrl'] != null) {
            _firebaseUrl = data['firebaseUrl'].toString();
          }
          if (data['cloudStoreId'] != null) {
            _cloudStoreId = data['cloudStoreId'].toString();
          }
          catalog.removeWhere((i) => deletedItemIds.contains(i.id));
          jpList.removeWhere((j) => deletedJpIds.contains(j.id));
          transactions.removeWhere((t) => deletedTxIds.contains(t.id));
          requisitions.removeWhere((r) => deletedReqIds.contains(r.id));
          sentTools.removeWhere((s) => deletedSentToolIds.contains(s.id));
          recycleBin.removeWhere((t) => permanentlyDeletedIds.contains(t.id));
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
      JpProfile(
          id: const Uuid().v4(),
          name: 'JP-Alpha (Site 1)',
          location: 'Yard 1',
          updatedAt: DateTime.now().toIso8601String()),
      JpProfile(
          id: const Uuid().v4(),
          name: 'JP-Beta (Workshop)',
          location: 'Bay 2',
          updatedAt: DateTime.now().toIso8601String()),
    ];
    catalog = [
      CatalogItem(
          id: const Uuid().v4(),
          name: 'WELDING MACHINE 400A',
          category: 'Tools & Tackles',
          uom: 'Set',
          isReturnableDefault: true,
          updatedAt: DateTime.now().toIso8601String()),
      CatalogItem(
          id: const Uuid().v4(),
          name: 'GRINDING WHEEL 4"',
          category: 'Tools & Tackles',
          uom: 'Pcs',
          updatedAt: DateTime.now().toIso8601String()),
      CatalogItem(
          id: const Uuid().v4(),
          name: 'WELDING GLOVES',
          category: 'Safety & PPE',
          uom: 'Pair',
          updatedAt: DateTime.now().toIso8601String()),
      CatalogItem(
          id: const Uuid().v4(),
          name: 'SAFETY HELMET',
          category: 'Safety & PPE',
          uom: 'Pcs',
          isReturnableDefault: true,
          updatedAt: DateTime.now().toIso8601String()),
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
        'sentTools': sentTools.map((x) => x.toMap()).toList(),
        'recycleBin': recycleBin.map((x) => x.toMap()).toList(),
        'deletedItemIds': deletedItemIds,
        'deletedJpIds': deletedJpIds,
        'deletedTxIds': deletedTxIds,
        'deletedReqIds': deletedReqIds,
        'deletedSentToolIds': deletedSentToolIds,
        'permanentlyDeletedIds': permanentlyDeletedIds,
        'securityPin': _securityPin,
        'firebaseUrl': _firebaseUrl,
        'cloudStoreId': _cloudStoreId,
      }));
    } catch (_) {}
  }

  double _getItemCurrentStock(String itemId) {
    double stock = 0.0;
    for (var t in transactions) {
      if (t.itemId == itemId) {
        if (t.type == 'RECEIVE' || t.type == 'RETURN' || t.type == 'ADJUST') {
          stock += t.qty;
        }
        if (t.type == 'ISSUE') stock -= t.qty;
      }
    }
    return stock;
  }

  Future<bool> _authenticateAction(String title) async {
    final pinResult = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final pinCtrl = TextEditingController();
        String err = '';
        return StatefulBuilder(
          builder: (context, setDState) => AlertDialog(
            title: Text('PIN Required - $title',
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            content: TextField(
              controller: pinCtrl,
              autofocus: true,
              obscureText: true,
              keyboardType: TextInputType.number,
              onSubmitted: (_) {
                if (pinCtrl.text.trim() == _securityPin.trim()) {
                  Navigator.pop(ctx, true);
                } else {
                  setDState(() => err = 'Incorrect PIN!');
                }
              },
              decoration: InputDecoration(
                  labelText: 'Master PIN (Press Enter to Confirm)',
                  errorText: err.isNotEmpty ? err : null),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel [Esc]')),
              ElevatedButton(
                onPressed: () {
                  if (pinCtrl.text.trim() == _securityPin.trim()) {
                    Navigator.pop(ctx, true);
                  } else {
                    setDState(() => err = 'Incorrect PIN!');
                  }
                },
                child: const Text('Confirm [Enter]'),
              ),
            ],
          ),
        );
      },
    );
    return pinResult ?? false;
  }

  // ===================================================================
  // NATIVE STORAGE / FOLDER PICKER FOR EXPORT FILES
  // ===================================================================

  Future<void> _saveExportFile({
    required String fileName,
    required List<int> bytes,
    required String ext,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    Directory? dlDir;
    try {
      dlDir = await getDownloadsDirectory();
    } catch (_) {}
    if (dlDir == null && Platform.isAndroid) {
      final androidDl = Directory('/storage/emulated/0/Download');
      if (await androidDl.exists()) dlDir = androidDl;
    }

    if (!mounted) return;
    final String? savedPath = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.folder_open, color: Color(0xFF0B2545)),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Save $ext File: Choose Location',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('File: $fileName',
                style:
                    const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF25F22),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.create_new_folder),
              label: const Text(
                'Browse Storage & Select Folder',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              onPressed: () async {
                try {
                  if (Platform.isAndroid || Platform.isIOS) {
                    final String? out = await FilePicker.platform.saveFile(
                      dialogTitle: 'Select Folder & Save $fileName',
                      fileName: fileName,
                      type: FileType.custom,
                      allowedExtensions: [ext],
                      bytes: Uint8List.fromList(bytes),
                    );
                    if (ctx.mounted && out != null && out.isNotEmpty) {
                      Navigator.pop(ctx, out);
                    }
                  } else {
                    final String? dirPath =
                        await FilePicker.platform.getDirectoryPath(
                      dialogTitle: 'Select Destination Folder',
                    );
                    if (dirPath != null && dirPath.isNotEmpty) {
                      final outFile = File('$dirPath/$fileName');
                      await outFile.writeAsBytes(bytes, flush: true);
                      if (ctx.mounted) Navigator.pop(ctx, outFile.path);
                    }
                  }
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(
                          backgroundColor: Colors.red,
                          content: Text('Could not open picker: $e')),
                    );
                  }
                }
              },
            ),
            if (!Platform.isAndroid && !Platform.isIOS) ...[
              const SizedBox(height: 6),
              OutlinedButton.icon(
                icon: const Icon(Icons.save_as),
                label: const Text('Save As (Rename & Choose Folder)'),
                onPressed: () async {
                  final String? out = await FilePicker.platform.saveFile(
                    dialogTitle: 'Save $fileName',
                    fileName: fileName,
                    type: FileType.custom,
                    allowedExtensions: [ext],
                  );
                  if (out != null && out.isNotEmpty) {
                    final finalPath =
                        out.toLowerCase().endsWith('.$ext') ? out : '$out.$ext';
                    final outFile = File(finalPath);
                    await outFile.writeAsBytes(bytes, flush: true);
                    if (ctx.mounted) Navigator.pop(ctx, outFile.path);
                  }
                },
              ),
            ],
            const Divider(height: 20),
            const Text('Quick Save Locations:',
                style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
            if (dlDir != null)
              ListTile(
                dense: true,
                leading: const Icon(Icons.download, color: Colors.blue),
                title: const Text('Downloads Folder',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                subtitle: Text(dlDir.path,
                    style: const TextStyle(fontSize: 10),
                    overflow: TextOverflow.ellipsis),
                onTap: () async {
                  final outFile = File('${dlDir!.path}/$fileName');
                  await outFile.writeAsBytes(bytes, flush: true);
                  if (ctx.mounted) Navigator.pop(ctx, outFile.path);
                },
              ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.folder, color: Colors.amber),
              title: const Text('Documents Folder',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              subtitle: Text(docsDir.path,
                  style: const TextStyle(fontSize: 10),
                  overflow: TextOverflow.ellipsis),
              onTap: () async {
                final outFile = File('${docsDir.path}/$fileName');
                await outFile.writeAsBytes(bytes, flush: true);
                if (ctx.mounted) Navigator.pop(ctx, outFile.path);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text('Cancel [Esc]')),
        ],
      ),
    );

    if (savedPath != null && mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text('File Saved Successfully',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          ),
          content: SelectableText('Saved location:\n$savedPath'),
          actions: [
            ElevatedButton(
                onPressed: () => Navigator.pop(ctx), child: const Text('OK'))
          ],
        ),
      );
    }
  }

  // ===================================================================
  // CLOUD SYNC & CONFLICT RESOLUTION
  // ===================================================================

  Future<void> _syncWithCloud({bool silent = false}) async {
    if (_firebaseUrl.trim().isEmpty) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              backgroundColor: Colors.orange,
              content: Text('Please enter Firebase URL in Settings first!')),
        );
      }
      return;
    }
    if (_isSyncing) return;
    setState(() => _isSyncing = true);

    try {
      String baseUrl = _firebaseUrl.trim();
      if (!baseUrl.startsWith('http')) baseUrl = 'https://$baseUrl';
      if (baseUrl.endsWith('/')) {
        baseUrl = baseUrl.substring(0, baseUrl.length - 1);
      }
      final syncUri = Uri.parse('$baseUrl/$_cloudStoreId.json');

      final res = await http.get(syncUri).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200 && res.body != 'null' && res.body.isNotEmpty) {
        final remote = jsonDecode(res.body);
        if (remote is Map) {
          permanentlyDeletedIds = {
            ...permanentlyDeletedIds,
            ...List<String>.from(remote['permanentlyDeletedIds'] ?? [])
          }.toList();

          deletedItemIds = {
            ...deletedItemIds,
            ...List<String>.from(remote['deletedItemIds'] ?? [])
          }.where((id) => !permanentlyDeletedIds.contains(id)).toList();
          deletedJpIds = {
            ...deletedJpIds,
            ...List<String>.from(remote['deletedJpIds'] ?? [])
          }.where((id) => !permanentlyDeletedIds.contains(id)).toList();
          deletedTxIds = {
            ...deletedTxIds,
            ...List<String>.from(remote['deletedTxIds'] ?? [])
          }.where((id) => !permanentlyDeletedIds.contains(id)).toList();
          deletedReqIds = {
            ...deletedReqIds,
            ...List<String>.from(remote['deletedReqIds'] ?? [])
          }.where((id) => !permanentlyDeletedIds.contains(id)).toList();
          deletedSentToolIds = {
            ...deletedSentToolIds,
            ...List<String>.from(remote['deletedSentToolIds'] ?? [])
          }.where((id) => !permanentlyDeletedIds.contains(id)).toList();

          final localCat = {for (var i in catalog) i.id: i}..removeWhere(
              (id, _) =>
                  deletedItemIds.contains(id) ||
                  permanentlyDeletedIds.contains(id));
          for (var r in (remote['catalog'] as List? ?? [])) {
            final remItem = CatalogItem.fromMap(r);
            if (!deletedItemIds.contains(remItem.id) &&
                !permanentlyDeletedIds.contains(remItem.id)) {
              if (localCat.containsKey(remItem.id)) {
                final locTime =
                    DateTime.tryParse(localCat[remItem.id]!.updatedAt) ??
                        DateTime(1970);
                final remTime =
                    DateTime.tryParse(remItem.updatedAt) ?? DateTime(1970);
                if (remTime.isAfter(locTime)) localCat[remItem.id] = remItem;
              } else {
                localCat[remItem.id] = remItem;
              }
            }
          }

          final localJp = {for (var j in jpList) j.id: j}..removeWhere(
              (id, _) =>
                  deletedJpIds.contains(id) ||
                  permanentlyDeletedIds.contains(id));
          for (var r in (remote['jpList'] as List? ?? [])) {
            final remJp = JpProfile.fromMap(r);
            if (!deletedJpIds.contains(remJp.id) &&
                !permanentlyDeletedIds.contains(remJp.id)) {
              if (localJp.containsKey(remJp.id)) {
                final locTime =
                    DateTime.tryParse(localJp[remJp.id]!.updatedAt) ??
                        DateTime(1970);
                final remTime =
                    DateTime.tryParse(remJp.updatedAt) ?? DateTime(1970);
                if (remTime.isAfter(locTime)) localJp[remJp.id] = remJp;
              } else {
                localJp[remJp.id] = remJp;
              }
            }
          }

          final localTx = {for (var t in transactions) t.id: t}..removeWhere(
              (id, _) =>
                  deletedTxIds.contains(id) ||
                  permanentlyDeletedIds.contains(id));
          for (var r in (remote['transactions'] as List? ?? [])) {
            final remTx = StoreTx.fromMap(r);
            if (!deletedTxIds.contains(remTx.id) &&
                !permanentlyDeletedIds.contains(remTx.id)) {
              if (localTx.containsKey(remTx.id)) {
                final locTx = localTx[remTx.id]!;
                final locTime =
                    DateTime.tryParse(locTx.updatedAt) ?? DateTime(1970);
                final remTime =
                    DateTime.tryParse(remTx.updatedAt) ?? DateTime(1970);
                if (remTime.isAfter(locTime)) {
                  localTx[remTx.id] = remTx;
                } else if (locTx.isReturned) {
                  localTx[remTx.id]!.isReturned = true;
                }
              } else {
                localTx[remTx.id] = remTx;
              }
            }
          }

          final localReq = {for (var q in requisitions) q.id: q}..removeWhere(
              (id, _) =>
                  deletedReqIds.contains(id) ||
                  permanentlyDeletedIds.contains(id));
          for (var r in (remote['requisitions'] as List? ?? [])) {
            final remReq = MaterialRequisition.fromMap(r);
            if (!deletedReqIds.contains(remReq.id) &&
                !permanentlyDeletedIds.contains(remReq.id)) {
              if (localReq.containsKey(remReq.id)) {
                final locTime =
                    DateTime.tryParse(localReq[remReq.id]!.updatedAt) ??
                        DateTime(1970);
                final remTime =
                    DateTime.tryParse(remReq.updatedAt) ?? DateTime(1970);
                if (remTime.isAfter(locTime)) localReq[remReq.id] = remReq;
              } else {
                localReq[remReq.id] = remReq;
              }
            }
          }

          final localSent = {for (var s in sentTools) s.id: s}..removeWhere(
              (id, _) =>
                  deletedSentToolIds.contains(id) ||
                  permanentlyDeletedIds.contains(id));
          for (var r in (remote['sentTools'] as List? ?? [])) {
            final remSent = SentToolRecord.fromMap(r);
            if (!deletedSentToolIds.contains(remSent.id) &&
                !permanentlyDeletedIds.contains(remSent.id)) {
              if (localSent.containsKey(remSent.id)) {
                final locTime =
                    DateTime.tryParse(localSent[remSent.id]!.updatedAt) ??
                        DateTime(1970);
                final remTime =
                    DateTime.tryParse(remSent.updatedAt) ?? DateTime(1970);
                if (remTime.isAfter(locTime)) localSent[remSent.id] = remSent;
              } else {
                localSent[remSent.id] = remSent;
              }
            }
          }

          for (var k in localCat.keys) {
            deletedItemIds.remove(k);
          }
          for (var k in localJp.keys) {
            deletedJpIds.remove(k);
          }
          for (var k in localTx.keys) {
            deletedTxIds.remove(k);
          }
          for (var k in localReq.keys) {
            deletedReqIds.remove(k);
          }
          for (var k in localSent.keys) {
            deletedSentToolIds.remove(k);
          }

          final localTrash = {for (var t in recycleBin) t.id: t};
          for (var r in (remote['recycleBin'] as List? ?? [])) {
            final trash = TrashItem.fromMap(r);
            if (!permanentlyDeletedIds.contains(trash.id)) {
              localTrash[trash.id] = trash;
            }
          }
          localTrash.removeWhere((id, _) =>
              localCat.containsKey(id) ||
              localJp.containsKey(id) ||
              localTx.containsKey(id) ||
              localReq.containsKey(id) ||
              localSent.containsKey(id) ||
              permanentlyDeletedIds.contains(id));

          if (mounted) {
            setState(() {
              catalog = localCat.values.toList();
              jpList = localJp.values.toList();
              transactions = localTx.values.toList();
              requisitions = localReq.values.toList();
              sentTools = localSent.values.toList();
              recycleBin = localTrash.values.toList();
            });
          }
        }
      }

      await http
          .put(syncUri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'updatedAt': DateTime.now().toIso8601String(),
                'catalog': catalog.map((x) => x.toMap()).toList(),
                'jpList': jpList.map((x) => x.toMap()).toList(),
                'transactions': transactions.map((x) => x.toMap()).toList(),
                'requisitions': requisitions.map((x) => x.toMap()).toList(),
                'sentTools': sentTools.map((x) => x.toMap()).toList(),
                'recycleBin': recycleBin.map((x) => x.toMap()).toList(),
                'deletedItemIds': deletedItemIds,
                'deletedJpIds': deletedJpIds,
                'deletedTxIds': deletedTxIds,
                'deletedReqIds': deletedReqIds,
                'deletedSentToolIds': deletedSentToolIds,
                'permanentlyDeletedIds': permanentlyDeletedIds,
              }))
          .timeout(const Duration(seconds: 10));

      await _saveData();
      final syncTime = DateFormat('hh:mm a').format(DateTime.now());
      if (mounted) {
        setState(() => _lastSyncStatus = 'Synced at $syncTime');
        if (!silent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                backgroundColor: Colors.green,
                content: Text('Synced Successfully! ($syncTime)')),
          );
        }
      }
    } catch (_) {
      if (mounted) setState(() => _lastSyncStatus = 'Sync Error');
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }
  // =====================================================================
// PART 2 OF 3: PROFESSIONAL EXCEL/PDF EXPORTS, REQUISITIONS & PENDING PAGE
// =====================================================================

  Future<void> _exportRowsToExcelAndSave({
    required String fileName,
    required String sheetTitle,
    required String subtitle,
    required List<String> headers,
    required List<List<String>> rows,
    List<int>? colWidths,
    String? extraSectionTitle,
    List<String>? extraHeaders,
    List<List<String>>? extraRows,
  }) async {
    final excel = xl.Excel.createExcel();
    final sheetName = excel.getDefaultSheet() ?? 'Sheet1';
    final sheet = excel[sheetName];

    final navyColor = xl.ExcelColor.fromHexString('#0B2545');
    final goldColor = xl.ExcelColor.fromHexString('#D48806');
    final borderGrey = xl.ExcelColor.fromHexString('#CBD5E1');
    final altRowBg = xl.ExcelColor.fromHexString('#F8FAFC');
    final redAlertBg = xl.ExcelColor.fromHexString('#FEE2E2');
    final redAlertText = xl.ExcelColor.fromHexString('#B91C1C');
    final greenOkBg = xl.ExcelColor.fromHexString('#DCFCE7');
    final greenOkText = xl.ExcelColor.fromHexString('#166534');
    final subBg = xl.ExcelColor.fromHexString('#E2E8F0');

    int r = 0;
    final int maxCol = headers.length > 0 ? headers.length - 1 : 0;

    // Title Banner Row
    if (sheetTitle.isNotEmpty) {
      sheet.merge(
        xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r),
        xl.CellIndex.indexByColumnRow(columnIndex: maxCol, rowIndex: r),
      );
      sheet.updateCell(
        xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r),
        xl.TextCellValue(sheetTitle),
        cellStyle: xl.CellStyle(
          bold: true,
          fontSize: 13,
          fontColorHex: xl.ExcelColor.white,
          backgroundColorHex: navyColor,
          horizontalAlign: xl.HorizontalAlign.Left,
          verticalAlign: xl.VerticalAlign.Center,
        ),
      );
      sheet.setRowHeight(r, 26);
      r++;
    }

    // Subtitle Row
    if (subtitle.isNotEmpty) {
      sheet.merge(
        xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r),
        xl.CellIndex.indexByColumnRow(columnIndex: maxCol, rowIndex: r),
      );
      sheet.updateCell(
        xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r),
        xl.TextCellValue(subtitle),
        cellStyle: xl.CellStyle(
          bold: true,
          fontSize: 10,
          fontColorHex: navyColor,
          backgroundColorHex: subBg,
          horizontalAlign: xl.HorizontalAlign.Left,
          verticalAlign: xl.VerticalAlign.Center,
        ),
      );
      sheet.setRowHeight(r, 20);
      r++;
    }

    // Main Table Header Row (Deep Navy Blue + White Bold + Gold Bottom Border)
    for (int c = 0; c < headers.length; c++) {
      sheet.updateCell(
        xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r),
        xl.TextCellValue(headers[c]),
        cellStyle: xl.CellStyle(
          bold: true,
          fontSize: 11,
          fontColorHex: xl.ExcelColor.white,
          backgroundColorHex: navyColor,
          horizontalAlign: headers[c].toLowerCase().contains('item') ||
                  headers[c].toLowerCase().contains('purpose') ||
                  headers[c].toLowerCase().contains('remarks')
              ? xl.HorizontalAlign.Left
              : xl.HorizontalAlign.Center,
          verticalAlign: xl.VerticalAlign.Center,
          leftBorder: xl.Border(
              borderStyle: xl.BorderStyle.Thin, borderColorHex: navyColor),
          rightBorder: xl.Border(
              borderStyle: xl.BorderStyle.Thin, borderColorHex: borderGrey),
          topBorder: xl.Border(
              borderStyle: xl.BorderStyle.Thin, borderColorHex: navyColor),
          bottomBorder: xl.Border(
              borderStyle: xl.BorderStyle.Medium, borderColorHex: goldColor),
        ),
      );
    }
    sheet.setRowHeight(r, 24);
    r++;

    // Data Rows
    for (int idx = 0; idx < rows.length; idx++) {
      final row = rows[idx];
      final bool isAlt = idx % 2 == 1;
      for (int c = 0; c < headers.length; c++) {
        final String val = c < row.length ? row[c] : '';
        final String upper = val.toUpperCase();
        xl.ExcelColor cellBg = isAlt ? altRowBg : xl.ExcelColor.white;
        xl.ExcelColor cellFg = xl.ExcelColor.black;
        bool isBold = false;

        if (upper.contains('OVER 10 DAYS') || upper.contains('OVERDUE')) {
          cellBg = redAlertBg;
          cellFg = redAlertText;
          isBold = true;
        } else if (upper == 'RECEIVED' || upper == 'RETURNED') {
          cellBg = greenOkBg;
          cellFg = greenOkText;
          isBold = true;
        }

        final bool isLeft = headers[c].toLowerCase().contains('item') ||
            headers[c].toLowerCase().contains('purpose') ||
            headers[c].toLowerCase().contains('remarks');

        sheet.updateCell(
          xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r),
          xl.TextCellValue(val),
          cellStyle: xl.CellStyle(
            bold: isBold,
            fontSize: 10,
            fontColorHex: cellFg,
            backgroundColorHex: cellBg,
            horizontalAlign:
                isLeft ? xl.HorizontalAlign.Left : xl.HorizontalAlign.Center,
            verticalAlign: xl.VerticalAlign.Center,
            leftBorder: xl.Border(
                borderStyle: xl.BorderStyle.Thin, borderColorHex: borderGrey),
            rightBorder: xl.Border(
                borderStyle: xl.BorderStyle.Thin, borderColorHex: borderGrey),
            topBorder: xl.Border(
                borderStyle: xl.BorderStyle.Thin, borderColorHex: borderGrey),
            bottomBorder: xl.Border(
                borderStyle: xl.BorderStyle.Thin, borderColorHex: borderGrey),
          ),
        );
      }
      sheet.setRowHeight(r, 20);
      r++;
    }

    // Optional Extra Section (e.g. Sent-Out Tools / Return Requests)
    if (extraSectionTitle != null &&
        extraHeaders != null &&
        extraRows != null &&
        extraRows.isNotEmpty) {
      r++;
      final int exMaxCol = extraHeaders.length - 1;
      sheet.merge(
        xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r),
        xl.CellIndex.indexByColumnRow(columnIndex: exMaxCol, rowIndex: r),
      );
      sheet.updateCell(
        xl.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r),
        xl.TextCellValue(extraSectionTitle),
        cellStyle: xl.CellStyle(
          bold: true,
          fontSize: 11,
          fontColorHex: xl.ExcelColor.white,
          backgroundColorHex: xl.ExcelColor.fromHexString('#F25F22'),
          horizontalAlign: xl.HorizontalAlign.Left,
          verticalAlign: xl.VerticalAlign.Center,
        ),
      );
      sheet.setRowHeight(r, 22);
      r++;

      for (int c = 0; c < extraHeaders.length; c++) {
        sheet.updateCell(
          xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r),
          xl.TextCellValue(extraHeaders[c]),
          cellStyle: xl.CellStyle(
            bold: true,
            fontSize: 10,
            fontColorHex: xl.ExcelColor.white,
            backgroundColorHex: navyColor,
            horizontalAlign: xl.HorizontalAlign.Center,
            verticalAlign: xl.VerticalAlign.Center,
            bottomBorder: xl.Border(
                borderStyle: xl.BorderStyle.Medium, borderColorHex: goldColor),
          ),
        );
      }
      sheet.setRowHeight(r, 22);
      r++;

      for (int idx = 0; idx < extraRows.length; idx++) {
        final row = extraRows[idx];
        for (int c = 0; c < extraHeaders.length; c++) {
          final String val = c < row.length ? row[c] : '';
          sheet.updateCell(
            xl.CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r),
            xl.TextCellValue(val),
            cellStyle: xl.CellStyle(
              fontSize: 10,
              backgroundColorHex: idx % 2 == 1 ? altRowBg : xl.ExcelColor.white,
              horizontalAlign:
                  extraHeaders[c].toLowerCase().contains('item') ||
                          extraHeaders[c].toLowerCase().contains('purpose')
                      ? xl.HorizontalAlign.Left
                      : xl.HorizontalAlign.Center,
              verticalAlign: xl.VerticalAlign.Center,
              leftBorder: xl.Border(
                  borderStyle: xl.BorderStyle.Thin, borderColorHex: borderGrey),
              rightBorder: xl.Border(
                  borderStyle: xl.BorderStyle.Thin, borderColorHex: borderGrey),
              topBorder: xl.Border(
                  borderStyle: xl.BorderStyle.Thin, borderColorHex: borderGrey),
              bottomBorder: xl.Border(
                  borderStyle: xl.BorderStyle.Thin, borderColorHex: borderGrey),
            ),
          );
        }
        sheet.setRowHeight(r, 20);
        r++;
      }
    }

    // Column Widths
    for (int c = 0; c < headers.length; c++) {
      double w = 16;
      if (colWidths != null && c < colWidths.length) {
        w = colWidths[c].toDouble();
      } else if (headers[c].toLowerCase().contains('item') ||
          headers[c].toLowerCase().contains('purpose')) {
        w = 38;
      } else if (headers[c].toLowerCase().contains('sr')) {
        w = 10;
      } else if (headers[c].toLowerCase().contains('date')) {
        w = 17;
      } else if (headers[c].toLowerCase().contains('status')) {
        w = 18;
      }
      sheet.setColumnWidth(c, w);
    }

    final bytes = excel.encode();
    if (bytes == null) return;
    await _saveExportFile(fileName: fileName, bytes: bytes, ext: 'xlsx');
  }

  Future<void> _exportRowsToPdfAndSave({
    required String fileName,
    required String sheetTitle,
    required String subtitle,
    required List<String> headers,
    required List<List<String>> rows,
    String? extraSectionTitle,
    List<String>? extraHeaders,
    List<List<String>>? extraRows,
  }) async {
    final pdf = pw.Document();
    final navyPdf = PdfColor.fromHex('#0B2545');
    final goldPdf = PdfColor.fromHex('#D48806');
    final borderPdf = PdfColor.fromHex('#CBD5E1');
    final altPdf = PdfColor.fromHex('#F8FAFC');
    final orangePdf = PdfColor.fromHex('#F25F22');
    final redBgPdf = PdfColor.fromHex('#FEE2E2');
    final redTxtPdf = PdfColor.fromHex('#B91C1C');
    final greenBgPdf = PdfColor.fromHex('#DCFCE7');
    final greenTxtPdf = PdfColor.fromHex('#166534');

    pw.Widget buildTable(
        List<String> tblHeaders, List<List<String>> tblRows, bool isExtra) {
      return pw.Table(
        border: pw.TableBorder(
          left: pw.BorderSide(color: borderPdf, width: 0.6),
          right: pw.BorderSide(color: borderPdf, width: 0.6),
          top: pw.BorderSide(color: navyPdf, width: 1.0),
          bottom: pw.BorderSide(color: borderPdf, width: 0.6),
          horizontalInside: pw.BorderSide(color: borderPdf, width: 0.5),
          verticalInside: pw.BorderSide(color: borderPdf, width: 0.5),
        ),
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(
              color: navyPdf,
              border: pw.Border(
                  bottom: pw.BorderSide(color: goldPdf, width: 1.8)),
            ),
            children: tblHeaders.map((h) {
              final bool isLeft = h.toLowerCase().contains('item') ||
                  h.toLowerCase().contains('purpose') ||
                  h.toLowerCase().contains('remarks');
              return pw.Padding(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                child: pw.Text(
                  h,
                  textAlign: isLeft ? pw.TextAlign.left : pw.TextAlign.center,
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                    fontSize: isExtra ? 8.5 : 9,
                  ),
                ),
              );
            }).toList(),
          ),
          ...List.generate(tblRows.length, (idx) {
            final row = tblRows[idx];
            final bool isAlt = idx % 2 == 1;
            return pw.TableRow(
              decoration:
                  pw.BoxDecoration(color: isAlt ? altPdf : PdfColors.white),
              children: List.generate(tblHeaders.length, (c) {
                final String val = c < row.length ? row[c] : '';
                final String upper = val.toUpperCase();
                final bool isLeft =
                    tblHeaders[c].toLowerCase().contains('item') ||
                        tblHeaders[c].toLowerCase().contains('purpose') ||
                        tblHeaders[c].toLowerCase().contains('remarks');
                PdfColor? cellBg;
                PdfColor cellFg = PdfColors.black;
                bool isBold = false;
                if (upper.contains('OVER 10 DAYS') ||
                    upper.contains('OVERDUE')) {
                  cellBg = redBgPdf;
                  cellFg = redTxtPdf;
                  isBold = true;
                } else if (upper == 'RECEIVED' || upper == 'RETURNED') {
                  cellBg = greenBgPdf;
                  cellFg = greenTxtPdf;
                  isBold = true;
                }
                return pw.Container(
                  color: cellBg,
                  padding:
                      const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                  child: pw.Text(
                    val,
                    textAlign: isLeft ? pw.TextAlign.left : pw.TextAlign.center,
                    style: pw.TextStyle(
                      color: cellFg,
                      fontWeight:
                          isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
                      fontSize: 8.5,
                    ),
                  ),
                );
              }),
            );
          }),
        ],
      );
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(18),
        build: (context) => [
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: pw.BoxDecoration(
              color: navyPdf,
              border: pw.Border(
                  bottom: pw.BorderSide(color: goldPdf, width: 2.0)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(sheetTitle,
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 13)),
                if (subtitle.isNotEmpty)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 3),
                    child: pw.Text(subtitle,
                        style: const pw.TextStyle(
                            color: PdfColors.white, fontSize: 9)),
                  ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          buildTable(headers, rows, false),
          if (extraSectionTitle != null &&
              extraHeaders != null &&
              extraRows != null &&
              extraRows.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Container(
              width: double.infinity,
              padding:
                  const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              color: orangePdf,
              child: pw.Text(extraSectionTitle,
                  style: pw.TextStyle(
                      color: PdfColors.white,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 10)),
            ),
            buildTable(extraHeaders, extraRows, true),
          ],
          pw.SizedBox(height: 10),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'Generated by SAARI GENERAL STORE on ${DateFormat('dd-MMM-yyyy hh:mm a').format(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
            ),
          ),
        ],
      ),
    );

    final bytes = await pdf.save();
    await _saveExportFile(fileName: fileName, bytes: bytes, ext: 'pdf');
  }

  // ===================================================================
  // REQUISITIONS & SENT TOOLS MANAGEMENT
  // ===================================================================

  Widget _buildRequisitionsScreen() {
    final String q = _reqSearchCtrl.text.trim().toLowerCase();
    final filteredReqs = requisitions.where((r) {
      if (q.isEmpty) return true;
      return r.reqNo.toLowerCase().contains(q) ||
          r.targetStore.toLowerCase().contains(q) ||
          r.date.contains(q) ||
          r.items.any((i) => i.itemName.toLowerCase().contains(q));
    }).toList();

    final filteredTools = sentTools.where((t) {
      if (q.isEmpty) return true;
      return t.itemName.toLowerCase().contains(q) ||
          t.serialNo.toLowerCase().contains(q) ||
          t.purpose.toLowerCase().contains(q) ||
          t.sentTo.toLowerCase().contains(q);
    }).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color(0xFFF25F22),
          icon: const Icon(Icons.add, color: Colors.white),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('New Requisition',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              _shortcutBadge('Ctrl+N', light: true),
            ],
          ),
          onPressed: () => _openRequisitionDialog(),
        ),
        body: Column(
          children: [
            const TabBar(
              labelColor: Color(0xFF0B2545),
              indicatorColor: Color(0xFFF25F22),
              tabs: [
                Tab(text: 'Material Requisitions'),
                Tab(text: 'Sent Tools & Machines'),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
              child: TextField(
                controller: _reqSearchCtrl,
                focusNode: _reqSearchFocus,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search, size: 18),
                  hintText:
                      'Search Requisition #, Store, Item, or Sent Tool... [Ctrl+F]',
                  suffixIcon: q.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _reqSearchCtrl.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Tab 1: Requisitions List
                  filteredReqs.isEmpty
                      ? const Center(child: Text('No Requisition Found.'))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(10, 6, 10, 80),
                          itemCount: filteredReqs.length,
                          itemBuilder: (ctx, idx) {
                            final req =
                                filteredReqs[filteredReqs.length - 1 - idx];
                            double totalReq = req.items
                                .fold(0.0, (sum, i) => sum + i.reqQty);
                            double totalRec = req.items
                                .fold(0.0, (sum, i) => sum + i.receivedQty);
                            Color stColor = req.status == 'Received'
                                ? Colors.green
                                : (req.status == 'Partial'
                                    ? Colors.blue
                                    : Colors.orange);
                            final attachedSent = sentTools
                                .where((s) => s.requisitionId == req.id)
                                .toList();
                            final attachedRetReq = sentTools
                                .where((s) =>
                                    req.returnRequestedToolIds.contains(s.id))
                                .toList();

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: _cardTouchStyle(req.id),
                              child: ExpansionTile(
                                onExpansionChanged: (_) => _toggleTouch(req.id),
                                title: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text('Req #: ${req.reqNo}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13)),
                                    ),
                                    Chip(
                                        label: Text(req.status,
                                            style: TextStyle(
                                                color: stColor,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold)),
                                        backgroundColor:
                                            stColor.withOpacity(0.12)),
                                  ],
                                ),
                                subtitle: Text(
                                    'Date: ${_formatSheetDate(req.date)} | Target: ${req.targetStore}\nItems: ${req.items.length} | Req: ${_fmtQty(totalReq)} | Rec: ${_fmtQty(totalRec)}${attachedSent.isNotEmpty ? " | Tools Sent: ${attachedSent.length}" : ""}${attachedRetReq.isNotEmpty ? " | Return Req: ${attachedRetReq.length}" : ""}',
                                    style: const TextStyle(fontSize: 11)),
                                children: [
                                  const Divider(height: 1),
                                  ...req.items.map((line) {
                                    final double pend =
                                        (line.reqQty - line.receivedQty)
                                            .clamp(0.0, double.infinity);
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 5),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                              child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                Text(line.itemName,
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 12)),
                                                Text(
                                                    'Prev Balance: ${_fmtQty(line.prevStock)} ${line.uom}${line.receivingDate.isNotEmpty ? " | Rec Date: ${_formatSheetDate(line.receivingDate)}" : ""}',
                                                    style: const TextStyle(
                                                        fontSize: 10,
                                                        color:
                                                            Colors.blueGrey)),
                                              ])),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                  'Req: ${_fmtQty(line.reqQty)} ${line.uom} | Rec: ${_fmtQty(line.receivedQty)}',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 11,
                                                      color: line.receivedQty >=
                                                              line.reqQty
                                                          ? Colors.green
                                                          : const Color(
                                                              0xFF0B2545))),
                                              if (pend > 0)
                                                Text(
                                                    'Pending: ${_fmtQty(pend)} ${line.uom}',
                                                    style: const TextStyle(
                                                        fontSize: 10,
                                                        color: Colors.red,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                  if (attachedSent.isNotEmpty) ...[
                                    const Divider(height: 1),
                                    Container(
                                      width: double.infinity,
                                      color: const Color(0xFFFFF7ED),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 6),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                              'Sent Out Tools / Machines with this Requisition:',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 11,
                                                  color: Color(0xFFF25F22))),
                                          ...attachedSent.map((st) => Text(
                                              '• ${st.itemName} (${_fmtQty(st.qty)} ${st.uom})${st.serialNo.isNotEmpty ? " [Sr: ${st.serialNo}]" : ""} | Sent: ${_formatSheetDate(st.sentDate)} | Purpose: ${st.purpose} | Status: ${st.status}',
                                              style: const TextStyle(
                                                  fontSize: 10))),
                                        ],
                                      ),
                                    ),
                                  ],
                                  if (attachedRetReq.isNotEmpty) ...[
                                    const Divider(height: 1),
                                    Container(
                                      width: double.infinity,
                                      color: const Color(0xFFEFF6FF),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 6),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                              'Return Requested for Previously Sent Tools:',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 11,
                                                  color: Color(0xFF0B2545))),
                                          ...attachedRetReq.map((rt) => Text(
                                              '• Please return: ${rt.itemName} (Sent on ${_formatSheetDate(rt.sentDate)} for ${rt.purpose}) | Status: ${rt.status}',
                                              style: const TextStyle(
                                                  fontSize: 10))),
                                        ],
                                      ),
                                    ),
                                  ],
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      alignment: WrapAlignment.end,
                                      children: [
                                        OutlinedButton.icon(
                                            icon: const Icon(Icons.table_chart,
                                                size: 14, color: Colors.green),
                                            label: const Text('Excel',
                                                style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.green)),
                                            onPressed: () =>
                                                _exportRequisitionDoc(req,
                                                    isPdf: false)),
                                        OutlinedButton.icon(
                                            icon: const Icon(
                                                Icons.picture_as_pdf,
                                                size: 14,
                                                color: Colors.red),
                                            label: const Text('PDF',
                                                style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.red)),
                                            onPressed: () =>
                                                _exportRequisitionDoc(req,
                                                    isPdf: true)),
                                        ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    const Color(0xFF0B2545)),
                                            icon: const Icon(Icons.check,
                                                size: 14, color: Colors.white),
                                            label: const Text('Receive Goods',
                                                style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.white)),
                                            onPressed: () =>
                                                _openRequisitionReceiveDialog(
                                                    req)),
                                        IconButton(
                                            tooltip: 'Edit Requisition',
                                            icon: const Icon(Icons.edit,
                                                size: 18, color: Colors.blue),
                                            onPressed: () =>
                                                _openRequisitionDialog(
                                                    existingReq: req)),
                                        IconButton(
                                            tooltip: 'Delete Requisition',
                                            icon: const Icon(Icons.delete,
                                                size: 18, color: Colors.red),
                                            onPressed: () =>
                                                _deleteRequisition(req)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                  // Tab 2: Sent Tools & Machines Register
                  filteredTools.isEmpty
                      ? const Center(
                          child: Text(
                              'No Tools/Machines Sent Out yet.\nYou can send tools inside "New Requisition".',
                              textAlign: TextAlign.center))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(10, 6, 10, 80),
                          itemCount: filteredTools.length,
                          itemBuilder: (ctx, idx) {
                            final tool =
                                filteredTools[filteredTools.length - 1 - idx];
                            final bool isBack = tool.status == 'Returned';
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              decoration: _cardTouchStyle(tool.id,
                                  defaultBg: isBack
                                      ? const Color(0xFFF0FDF4)
                                      : Colors.white,
                                  defaultBorder: isBack
                                      ? Colors.green.shade300
                                      : Colors.orange.shade300),
                              child: ListTile(
                                onTap: () => _toggleTouch(tool.id),
                                leading: Icon(
                                    isBack
                                        ? Icons.check_circle
                                        : Icons.build_circle,
                                    color:
                                        isBack ? Colors.green : Colors.orange),
                                title: Text(
                                    '${tool.itemName} (${_fmtQty(tool.qty)} ${tool.uom})${tool.serialNo.isNotEmpty ? " | Sr: ${tool.serialNo}" : ""}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12)),
                                subtitle: Text(
                                    'Sent Date: ${_formatSheetDate(tool.sentDate)} | To: ${tool.sentTo}\nPurpose: ${tool.purpose} | Req: ${tool.requisitionNo}\nStatus: ${tool.status}${tool.returnRequestedInReqNo.isNotEmpty ? " (Return Req in ${tool.returnRequestedInReqNo})" : ""}',
                                    style: const TextStyle(fontSize: 11)),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!isBack)
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.teal),
                                        onPressed: () =>
                                            _markSentToolReturned(tool),
                                        child: const Text('Mark Returned',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10)),
                                      ),
                                    IconButton(
                                        tooltip: 'Edit',
                                        icon: const Icon(Icons.edit,
                                            size: 16, color: Colors.blue),
                                        onPressed: () => _editSentTool(tool)),
                                    IconButton(
                                        tooltip: 'Delete',
                                        icon: const Icon(Icons.delete,
                                            size: 16, color: Colors.red),
                                        onPressed: () => _deleteSentTool(tool)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openRequisitionDialog({
    MaterialRequisition? existingReq,
    List<RequisitionLine>? prefillShortLines,
  }) async {
    final bool isEdit = existingReq != null;
    if (isEdit && !await _authenticateAction('Edit Requisition')) return;

    final targetCtrl = TextEditingController(
        text: isEdit ? existingReq.targetStore : 'Main Warehouse / Store 1');
    final remarksCtrl =
        TextEditingController(text: isEdit ? existingReq.remarks : '');
    String reqDate = isEdit
        ? existingReq.date
        : DateFormat('yyyy-MM-dd').format(DateTime.now());

    final Map<String, bool> checkedMap = {};
    final Map<String, TextEditingController> reqQtyCtrls = {};
    final Map<String, TextEditingController> prevStockCtrls = {};

    for (var catItem in catalog) {
      checkedMap[catItem.id] = false;
      reqQtyCtrls[catItem.id] = TextEditingController(text: '1');
      prevStockCtrls[catItem.id] =
          TextEditingController(text: _fmtQty(_getItemCurrentStock(catItem.id)));
    }

    // Collect previously short / unreceived items from past requisitions
    final Map<String, Map<String, dynamic>> prevShortMap = {};
    if (!isEdit) {
      for (var r in requisitions) {
        for (var l in r.items) {
          final double pend = l.reqQty - l.receivedQty;
          if (pend > 0) {
            prevShortMap.putIfAbsent(
                l.itemId,
                () => {
                      'itemId': l.itemId,
                      'itemName': l.itemName,
                      'uom': l.uom,
                      'pendingQty': 0.0,
                      'reqNos': <String>[],
                    });
            prevShortMap[l.itemId]!['pendingQty'] =
                (prevShortMap[l.itemId]!['pendingQty'] as double) + pend;
            (prevShortMap[l.itemId]!['reqNos'] as List<String>).add(r.reqNo);
          }
        }
      }
    }

    if (isEdit) {
      for (var line in existingReq.items) {
        checkedMap[line.itemId] = true;
        reqQtyCtrls
            .putIfAbsent(line.itemId, () => TextEditingController())
            .text = _fmtQty(line.reqQty);
        prevStockCtrls
            .putIfAbsent(line.itemId, () => TextEditingController())
            .text = _fmtQty(line.prevStock);
      }
    } else if (prefillShortLines != null) {
      for (var line in prefillShortLines) {
        checkedMap[line.itemId] = true;
        reqQtyCtrls
            .putIfAbsent(line.itemId, () => TextEditingController())
            .text = _fmtQty(line.reqQty);
      }
    }

    // Tools being sent out WITH this requisition
    final List<SentToolRecord> newSentToolsDraft = [];
    final toolNameCtrl = TextEditingController();
    final toolQtyCtrl = TextEditingController(text: '1');
    final toolUomCtrl = TextEditingController(text: 'Pcs');
    final toolSrCtrl = TextEditingController();
    final toolPurposeCtrl = TextEditingController();
    String toolSentDate = reqDate;

    // Previously sent-out tools available to request return for
    final List<SentToolRecord> unreturnedTools =
        sentTools.where((s) => s.status != 'Returned').toList();
    final Set<String> selectedReturnToolIds = isEdit
        ? Set<String>.from(existingReq.returnRequestedToolIds)
        : <String>{};

    String qSearch = '';
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => DefaultTabController(
        length: 3,
        child: StatefulBuilder(
          builder: (context, setDState) {
            final displayList = catalog
                .where((i) =>
                    i.name.toLowerCase().contains(qSearch.toLowerCase()) ||
                    i.category.toLowerCase().contains(qSearch.toLowerCase()))
                .toList();

            return AlertDialog(
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(isEdit ? 'Edit Requisition' : 'New Material Requisition',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15)),
                  InkWell(
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate:
                            DateTime.tryParse(reqDate) ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (d != null) {
                        setDState(() {
                          reqDate = DateFormat('yyyy-MM-dd').format(d);
                          toolSentDate = reqDate;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFF25F22))),
                      child: Text('Date: ${_formatSheetDate(reqDate)}',
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 620,
                height: 510,
                child: Column(
                  children: [
                    TextField(
                        controller: targetCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Target Store *')),
                    const SizedBox(height: 6),
                    const TabBar(
                      labelColor: Color(0xFF0B2545),
                      indicatorColor: Color(0xFFF25F22),
                      labelStyle:
                          TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                      tabs: [
                        Tab(text: '1. Request Items'),
                        Tab(text: '2. Send Tool/Machine'),
                        Tab(text: '3. Request Tool Return'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: TabBarView(
                        children: [
                          // TAB 1: REQUEST ITEMS + PREVIOUS SHORT ITEMS
                          Column(
                            children: [
                              if (!isEdit && prevShortMap.isNotEmpty)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 6),
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFEF2F2),
                                    borderRadius: BorderRadius.circular(6),
                                    border:
                                        Border.all(color: Colors.red.shade300),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Previous Pending / Short Items (${prevShortMap.length})',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 11,
                                                color: Colors.red),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              setDState(() {
                                                for (var entry
                                                    in prevShortMap.entries) {
                                                  checkedMap[entry.key] = true;
                                                  reqQtyCtrls
                                                      .putIfAbsent(
                                                          entry.key,
                                                          () =>
                                                              TextEditingController())
                                                      .text = _fmtQty(entry
                                                              .value[
                                                          'pendingQty']
                                                      as double);
                                                }
                                              });
                                            },
                                            child: const Text(
                                                'Re-Request All Short',
                                                style: TextStyle(fontSize: 10)),
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: 40,
                                        child: ListView(
                                          scrollDirection: Axis.horizontal,
                                          children: prevShortMap.entries.map((e) {
                                            final bool sel =
                                                checkedMap[e.key] == true;
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                  right: 4),
                                              child: FilterChip(
                                                label: Text(
                                                  '${e.value['itemName']} (${_fmtQty(e.value['pendingQty'] as double)} ${e.value['uom']})',
                                                  style: const TextStyle(
                                                      fontSize: 10),
                                                ),
                                                selected: sel,
                                                onSelected: (v) {
                                                  setDState(() {
                                                    checkedMap[e.key] = v;
                                                    if (v) {
                                                      reqQtyCtrls
                                                          .putIfAbsent(
                                                              e.key,
                                                              () =>
                                                                  TextEditingController())
                                                          .text = _fmtQty(e
                                                                  .value[
                                                              'pendingQty']
                                                          as double);
                                                    }
                                                  });
                                                },
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              TextField(
                                  decoration: const InputDecoration(
                                      prefixIcon: Icon(Icons.search, size: 16),
                                      hintText: 'Search catalog items...'),
                                  onChanged: (v) =>
                                      setDState(() => qSearch = v.trim())),
                              const SizedBox(height: 6),
                              Expanded(
                                child: ListView.separated(
                                  itemCount: displayList.length,
                                  separatorBuilder: (_, __) =>
                                      const Divider(height: 1),
                                  itemBuilder: (ctx, idx) {
                                    final item = displayList[idx];
                                    final isChecked =
                                        checkedMap[item.id] ?? false;
                                    final reqCtrl = reqQtyCtrls[item.id]!;
                                    final prevCtrl = prevStockCtrls[item.id]!;

                                    return Container(
                                      color: isChecked
                                          ? const Color(0xFFFFF7ED)
                                          : Colors.transparent,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 4, vertical: 4),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Checkbox(
                                                  value: isChecked,
                                                  onChanged: (v) => setDState(
                                                      () => checkedMap[
                                                              item.id] =
                                                          v ?? false)),
                                              Expanded(
                                                  child: Text(item.name,
                                                      style: TextStyle(
                                                          fontWeight: isChecked
                                                              ? FontWeight.bold
                                                              : FontWeight
                                                                  .normal,
                                                          fontSize: 12))),
                                              if (isChecked) ...[
                                                IconButton(
                                                    icon: const Icon(
                                                        Icons.remove_circle,
                                                        size: 18,
                                                        color: Colors.red),
                                                    onPressed: () {
                                                      double q =
                                                          double.tryParse(
                                                                  reqCtrl
                                                                      .text) ??
                                                              1;
                                                      if (q > 1) {
                                                        reqCtrl.text =
                                                            _fmtQty(q - 1);
                                                        setDState(() {});
                                                      }
                                                    }),
                                                SizedBox(
                                                    width: 48,
                                                    child: TextField(
                                                        controller: reqCtrl,
                                                        keyboardType:
                                                            TextInputType
                                                                .number,
                                                        textAlign:
                                                            TextAlign.center)),
                                                IconButton(
                                                    icon: const Icon(
                                                        Icons.add_circle,
                                                        size: 18,
                                                        color: Colors.green),
                                                    onPressed: () {
                                                      double q =
                                                          double.tryParse(
                                                                  reqCtrl
                                                                      .text) ??
                                                              0;
                                                      reqCtrl.text =
                                                          _fmtQty(q + 1);
                                                      setDState(() {});
                                                    }),
                                                Text(item.uom,
                                                    style: const TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                              ],
                                            ],
                                          ),
                                          if (isChecked)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 45, bottom: 4),
                                              child: Row(
                                                children: [
                                                  const Text(
                                                      'Previous Balance: ',
                                                      style: TextStyle(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.bold)),
                                                  SizedBox(
                                                      width: 55,
                                                      child: TextField(
                                                          controller: prevCtrl,
                                                          keyboardType:
                                                              TextInputType
                                                                  .number,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 11,
                                                                  color: Colors
                                                                      .blue))),
                                                  const SizedBox(width: 4),
                                                  Text(item.uom,
                                                      style: const TextStyle(
                                                          fontSize: 10)),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),

                          // TAB 2: SEND TOOL / MACHINE OUT WITH THIS REQUISITION
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Send a Machine or Tool Out (for Calibration, Repair, or Site Work):',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0B2545)),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                      flex: 3,
                                      child: TextField(
                                          controller: toolNameCtrl,
                                          decoration: const InputDecoration(
                                              labelText:
                                                  'Tool / Machine Name *'))),
                                  const SizedBox(width: 6),
                                  Expanded(
                                      child: TextField(
                                          controller: toolQtyCtrl,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                              labelText: 'Qty'))),
                                  const SizedBox(width: 6),
                                  Expanded(
                                      child: TextField(
                                          controller: toolUomCtrl,
                                          decoration: const InputDecoration(
                                              labelText: 'Unit'))),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                      child: TextField(
                                          controller: toolSrCtrl,
                                          decoration: const InputDecoration(
                                              labelText:
                                                  'Serial No (Optional)'))),
                                  const SizedBox(width: 6),
                                  Expanded(
                                      flex: 2,
                                      child: TextField(
                                          controller: toolPurposeCtrl,
                                          decoration: const InputDecoration(
                                              labelText:
                                                  'Purpose / Work Description *'))),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  TextButton.icon(
                                    icon: const Icon(Icons.calendar_today,
                                        size: 14),
                                    label: Text(
                                        'Sent Date: ${_formatSheetDate(toolSentDate)}',
                                        style: const TextStyle(fontSize: 11)),
                                    onPressed: () async {
                                      final d = await showDatePicker(
                                        context: context,
                                        initialDate:
                                            DateTime.tryParse(toolSentDate) ??
                                                DateTime.now(),
                                        firstDate: DateTime(2020),
                                        lastDate: DateTime(2035),
                                      );
                                      if (d != null) {
                                        setDState(() => toolSentDate =
                                            DateFormat('yyyy-MM-dd').format(d));
                                      }
                                    },
                                  ),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF0B2545),
                                        foregroundColor: Colors.white),
                                    icon: const Icon(Icons.add, size: 15),
                                    label: const Text('Add Tool to Send List',
                                        style: TextStyle(fontSize: 11)),
                                    onPressed: () {
                                      if (toolNameCtrl.text.trim().isEmpty) {
                                        return;
                                      }
                                      setDState(() {
                                        newSentToolsDraft.add(SentToolRecord(
                                          id: const Uuid().v4(),
                                          itemName:
                                              toolNameCtrl.text.trim(),
                                          qty: double.tryParse(
                                                  toolQtyCtrl.text.trim()) ??
                                              1.0,
                                          uom: toolUomCtrl.text.trim().isEmpty
                                              ? 'Pcs'
                                              : toolUomCtrl.text.trim(),
                                          serialNo: toolSrCtrl.text.trim(),
                                          sentDate: toolSentDate,
                                          purpose: toolPurposeCtrl.text.trim(),
                                          sentTo: targetCtrl.text.trim(),
                                          updatedAt:
                                              DateTime.now().toIso8601String(),
                                        ));
                                        toolNameCtrl.clear();
                                        toolSrCtrl.clear();
                                        toolPurposeCtrl.clear();
                                        toolQtyCtrl.text = '1';
                                      });
                                    },
                                  ),
                                ],
                              ),
                              const Divider(),
                              Expanded(
                                child: newSentToolsDraft.isEmpty
                                    ? const Center(
                                        child: Text(
                                            'No tools added to send with this requisition.',
                                            style: TextStyle(fontSize: 11)))
                                    : ListView.builder(
                                        itemCount: newSentToolsDraft.length,
                                        itemBuilder: (c, i) {
                                          final st = newSentToolsDraft[i];
                                          return ListTile(
                                            dense: true,
                                            title: Text(
                                                '${st.itemName} (${_fmtQty(st.qty)} ${st.uom})${st.serialNo.isNotEmpty ? " [Sr: ${st.serialNo}]" : ""}',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12)),
                                            subtitle: Text(
                                                'Sent: ${_formatSheetDate(st.sentDate)} | Purpose: ${st.purpose}',
                                                style: const TextStyle(
                                                    fontSize: 10)),
                                            trailing: IconButton(
                                              icon: const Icon(Icons.delete,
                                                  color: Colors.red, size: 16),
                                              onPressed: () => setDState(() =>
                                                  newSentToolsDraft
                                                      .removeAt(i)),
                                            ),
                                          );
                                        },
                                      ),
                              ),
                            ],
                          ),

                          // TAB 3: REQUEST RETURN OF PREVIOUSLY SENT TOOLS
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Select Previously Sent Tools/Machines to Request Their Return in This Requisition:',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0B2545)),
                              ),
                              const SizedBox(height: 6),
                              Expanded(
                                child: unreturnedTools.isEmpty
                                    ? const Center(
                                        child: Text(
                                            'No pending Sent-Out tools awaiting return.',
                                            style: TextStyle(fontSize: 11)))
                                    : ListView.builder(
                                        itemCount: unreturnedTools.length,
                                        itemBuilder: (c, i) {
                                          final st = unreturnedTools[i];
                                          final bool sel =
                                              selectedReturnToolIds
                                                  .contains(st.id);
                                          return CheckboxListTile(
                                            value: sel,
                                            title: Text(
                                                '${st.itemName} (${_fmtQty(st.qty)} ${st.uom})${st.serialNo.isNotEmpty ? " [Sr: ${st.serialNo}]" : ""}',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12)),
                                            subtitle: Text(
                                                'Sent On: ${_formatSheetDate(st.sentDate)} | Purpose: ${st.purpose} | To: ${st.sentTo}',
                                                style: const TextStyle(
                                                    fontSize: 10)),
                                            onChanged: (v) {
                                              setDState(() {
                                                if (v == true) {
                                                  selectedReturnToolIds
                                                      .add(st.id);
                                                } else {
                                                  selectedReturnToolIds
                                                      .remove(st.id);
                                                }
                                              });
                                            },
                                          );
                                        },
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    TextField(
                        controller: remarksCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Remarks')),
                  ],
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cancel [Esc]')),
                ElevatedButton(
                  onPressed: () {
                    final List<RequisitionLine> lines = [];
                    for (var item in catalog) {
                      if (checkedMap[item.id] == true) {
                        double q =
                            double.tryParse(reqQtyCtrls[item.id]?.text ?? '0') ??
                                0;
                        double pStock = double.tryParse(
                                prevStockCtrls[item.id]?.text ?? '0') ??
                            0;
                        if (q > 0) {
                          final existingLine = isEdit
                              ? existingReq.items
                                  .where((x) => x.itemId == item.id)
                                  .firstOrNull
                              : null;
                          lines.add(RequisitionLine(
                            itemId: item.id,
                            itemName: item.name,
                            uom: item.uom,
                            prevStock: pStock,
                            reqQty: q,
                            receivedQty: existingLine?.receivedQty ?? 0.0,
                            receivingDate: existingLine?.receivingDate ?? '',
                            remarks: existingLine?.remarks ?? '',
                          ));
                        }
                      }
                    }
                    if (lines.isEmpty &&
                        newSentToolsDraft.isEmpty &&
                        selectedReturnToolIds.isEmpty) {
                      return;
                    }
                    setState(() {
                      final String reqId =
                          isEdit ? existingReq.id : const Uuid().v4();
                      final String reqNo = isEdit
                          ? existingReq.reqNo
                          : 'REQ-${DateFormat('yyMMdd').format(DateTime.now())}-${requisitions.length + 1}';

                      for (var st in newSentToolsDraft) {
                        st.requisitionId = reqId;
                        st.requisitionNo = reqNo;
                        st.sentTo = targetCtrl.text.trim();
                        sentTools.add(st);
                      }

                      for (var rtId in selectedReturnToolIds) {
                        final idx =
                            sentTools.indexWhere((s) => s.id == rtId);
                        if (idx != -1) {
                          sentTools[idx].returnRequestedInReqId = reqId;
                          sentTools[idx].returnRequestedInReqNo = reqNo;
                          sentTools[idx].status = 'Return Requested';
                          sentTools[idx].updatedAt =
                              DateTime.now().toIso8601String();
                        }
                      }

                      if (isEdit) {
                        existingReq.date = reqDate;
                        existingReq.targetStore = targetCtrl.text.trim();
                        existingReq.remarks = remarksCtrl.text.trim();
                        existingReq.items = lines;
                        existingReq.sentToolIds.addAll(
                            newSentToolsDraft.map((e) => e.id));
                        existingReq.returnRequestedToolIds =
                            selectedReturnToolIds.toList();
                        existingReq.updatedAt =
                            DateTime.now().toIso8601String();
                      } else {
                        requisitions.add(MaterialRequisition(
                          id: reqId,
                          reqNo: reqNo,
                          date: reqDate,
                          targetStore: targetCtrl.text.trim(),
                          remarks: remarksCtrl.text.trim(),
                          items: lines,
                          sentToolIds:
                              newSentToolsDraft.map((e) => e.id).toList(),
                          returnRequestedToolIds:
                              selectedReturnToolIds.toList(),
                          updatedAt: DateTime.now().toIso8601String(),
                        ));
                      }
                    });
                    _saveData();
                    _syncWithCloud(silent: true);
                    Navigator.pop(ctx);
                  },
                  child: Text(isEdit ? 'Update [Enter]' : 'Submit [Enter]'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _openRequisitionReceiveDialog(MaterialRequisition req) {
    final Map<String, TextEditingController> recCtrls = {
      for (var l in req.items)
        l.itemId: TextEditingController(
            text: _fmtQty(l.receivedQty > 0 ? l.receivedQty : l.reqQty))
    };
    String recDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text('Receive Goods - ${req.reqNo}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
              ),
              TextButton.icon(
                icon: const Icon(Icons.calendar_today, size: 14),
                label: Text(_formatSheetDate(recDate),
                    style: const TextStyle(fontSize: 11)),
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: DateTime.tryParse(recDate) ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (d != null) {
                    setDState(
                        () => recDate = DateFormat('yyyy-MM-dd').format(d));
                  }
                },
              ),
            ],
          ),
          content: SizedBox(
            width: 500,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: req.items.length,
              itemBuilder: (ctx, idx) {
                final line = req.items[idx];
                final ctrl = recCtrls[line.itemId]!;
                return Row(
                  children: [
                    Expanded(
                        child: Text(
                            '${line.itemName} (Req: ${_fmtQty(line.reqQty)})',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold))),
                    IconButton(
                        icon: const Icon(Icons.remove_circle,
                            size: 18, color: Colors.red),
                        onPressed: () {
                          double cur = double.tryParse(ctrl.text) ?? 0;
                          if (cur > 0) {
                            ctrl.text = _fmtQty(cur - 1);
                            setDState(() {});
                          }
                        }),
                    SizedBox(
                        width: 48,
                        child: TextField(
                            controller: ctrl,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center)),
                    IconButton(
                        icon: const Icon(Icons.add_circle,
                            size: 18, color: Colors.green),
                        onPressed: () {
                          double cur = double.tryParse(ctrl.text) ?? 0;
                          ctrl.text = _fmtQty(cur + 1);
                          setDState(() {});
                        }),
                    Text(line.uom,
                        style: const TextStyle(
                            fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                );
              },
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel [Esc]')),
            ElevatedButton(
              onPressed: () {
                bool allFull = true, anyRec = false;
                setState(() {
                  for (var line in req.items) {
                    double rec =
                        double.tryParse(recCtrls[line.itemId]?.text ?? '0') ??
                            0.0;
                    double delta = rec - line.receivedQty;
                    if (delta > 0) {
                      transactions.add(StoreTx(
                          id: const Uuid().v4(),
                          type: 'RECEIVE',
                          itemId: line.itemId,
                          itemName: line.itemName,
                          category: '',
                          uom: line.uom,
                          qty: delta,
                          date: recDate,
                          sourceOrPerson: req.targetStore,
                          remarks: 'Received ${req.reqNo}',
                          requisitionId: req.id,
                          updatedAt: DateTime.now().toIso8601String()));
                    }
                    line.receivedQty = rec;
                    if (rec > 0) line.receivingDate = recDate;
                    if (rec < line.reqQty) allFull = false;
                    if (rec > 0) anyRec = true;
                  }
                  req.status =
                      allFull ? 'Received' : (anyRec ? 'Partial' : 'Sent');
                  req.updatedAt = DateTime.now().toIso8601String();
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
              },
              child: const Text('Confirm Receipt [Enter]'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteRequisition(MaterialRequisition req) async {
    if (!await _authenticateAction('Delete Requisition')) return;
    setState(() {
      requisitions.removeWhere((r) => r.id == req.id);
      deletedReqIds.add(req.id);
      recycleBin.insert(
          0,
          TrashItem(
              id: req.id,
              type: 'REQUISITION',
              title: 'Requisition: ${req.reqNo}',
              subtitle:
                  'Target: ${req.targetStore} | Date: ${_formatSheetDate(req.date)}',
              deletedAt: DateTime.now().toIso8601String(),
              rawData: req.toMap()));
    });
    _saveData();
    _syncWithCloud(silent: true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Requisition moved to Recycle Bin!')));
    }
  }

  void _markSentToolReturned(SentToolRecord tool) async {
    if (!await _authenticateAction('Mark Sent Tool Returned')) return;
    setState(() {
      tool.status = 'Returned';
      tool.returnedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
      tool.updatedAt = DateTime.now().toIso8601String();
    });
    _saveData();
    _syncWithCloud(silent: true);
  }

  void _editSentTool(SentToolRecord tool) async {
    if (!await _authenticateAction('Edit Sent Tool')) return;
    final nameCtrl = TextEditingController(text: tool.itemName);
    final qtyCtrl = TextEditingController(text: _fmtQty(tool.qty));
    final srCtrl = TextEditingController(text: tool.serialNo);
    final purposeCtrl = TextEditingController(text: tool.purpose);
    final sentToCtrl = TextEditingController(text: tool.sentTo);
    String sDate = tool.sentDate;

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('Edit Sent Tool / Machine',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Tool Name *')),
                const SizedBox(height: 6),
                TextField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Qty')),
                const SizedBox(height: 6),
                TextField(
                    controller: srCtrl,
                    decoration: const InputDecoration(labelText: 'Serial No')),
                const SizedBox(height: 6),
                TextField(
                    controller: sentToCtrl,
                    decoration: const InputDecoration(labelText: 'Sent To')),
                const SizedBox(height: 6),
                TextField(
                    controller: purposeCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Purpose / Work')),
                const SizedBox(height: 6),
                TextButton.icon(
                  icon: const Icon(Icons.calendar_today, size: 14),
                  label: Text('Sent Date: ${_formatSheetDate(sDate)}'),
                  onPressed: () async {
                    final d = await showDatePicker(
                        context: context,
                        initialDate: DateTime.tryParse(sDate) ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035));
                    if (d != null) {
                      setDState(
                          () => sDate = DateFormat('yyyy-MM-dd').format(d));
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel [Esc]')),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                setState(() {
                  tool.itemName = nameCtrl.text.trim();
                  tool.qty = double.tryParse(qtyCtrl.text.trim()) ?? 1.0;
                  tool.serialNo = srCtrl.text.trim();
                  tool.sentTo = sentToCtrl.text.trim();
                  tool.purpose = purposeCtrl.text.trim();
                  tool.sentDate = sDate;
                  tool.updatedAt = DateTime.now().toIso8601String();
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
              },
              child: const Text('Update [Enter]'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteSentTool(SentToolRecord tool) async {
    if (!await _authenticateAction('Delete Sent Tool')) return;
    setState(() {
      sentTools.removeWhere((s) => s.id == tool.id);
      deletedSentToolIds.add(tool.id);
      recycleBin.insert(
          0,
          TrashItem(
              id: tool.id,
              type: 'SENT_TOOL',
              title: 'Sent Tool: ${tool.itemName}',
              subtitle:
                  'Sent: ${_formatSheetDate(tool.sentDate)} | Purpose: ${tool.purpose}',
              deletedAt: DateTime.now().toIso8601String(),
              rawData: tool.toMap()));
    });
    _saveData();
    _syncWithCloud(silent: true);
  }

  Future<void> _exportRequisitionDoc(MaterialRequisition req,
      {required bool isPdf}) async {
    final String? mode = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Export ${req.reqNo} (${isPdf ? "PDF" : "Excel"})',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        content: const Text(
          'Choose Report Format:\n\n'
          '• Full Detailed Report: Includes Previous Balance, Required Qty, Receiving Qty, Receiving Date, Pending Qty, Status, Remarks & Sent Tools.\n\n'
          '• Short Summary Report: Compact table with Sr. No., Requesting Date, Item Name, Required Qty, Receiving Qty, Receiving Date & Status.',
          style: TextStyle(fontSize: 12),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text('Cancel [Esc]')),
          OutlinedButton(
              onPressed: () => Navigator.pop(ctx, 'SHORT'),
              child: const Text('Short Summary')),
          ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0B2545),
                  foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(ctx, 'FULL'),
              child: const Text('Full Detailed')),
        ],
      ),
    );

    if (mode == null) return;
    final bool isFull = mode == 'FULL';
    final nowStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final String title =
        'SAARI GENERAL STORE - MATERIAL REQUISITION (${req.reqNo})';
    final String subtitle =
        'Target Store: ${req.targetStore}  |  Request Date: ${_formatSheetDate(req.date)}  |  Status: ${req.status}';

    final List<String> headers = isFull
        ? [
            'Sr. No.',
            'Requesting Date',
            'Item Name',
            'Prev Balance',
            'Required Qty',
            'Receiving Qty',
            'Receiving Date',
            'Pending Qty',
            'Status',
            'Remarks',
          ]
        : [
            'Sr. No.',
            'Requesting Date',
            'Item Name',
            'Required Qty',
            'Receiving Qty',
            'Receiving Date',
            'Status',
          ];

    final List<List<String>> rows = [];
    for (int i = 0; i < req.items.length; i++) {
      final l = req.items[i];
      final double pend = (l.reqQty - l.receivedQty).clamp(0.0, double.infinity);
      final int days = _daysElapsed(req.date);
      String st = 'Pending';
      if (pend <= 0) {
        st = 'Received';
      } else if (days > 10) {
        st = 'OVER 10 DAYS';
      } else if (l.receivedQty > 0) {
        st = 'Partial';
      }

      final String reqQtyTxt = '${_fmtQty(l.reqQty)} ${l.uom}'.toUpperCase();
      final String recQtyTxt = l.receivedQty > 0
          ? '${_fmtQty(l.receivedQty)} ${l.uom}'.toUpperCase()
          : '';
      final String recDateTxt =
          l.receivingDate.isNotEmpty ? _formatSheetDate(l.receivingDate) : '';

      if (isFull) {
        rows.add([
          '${i + 1}',
          _formatSheetDate(req.date),
          l.itemName.toUpperCase(),
          '${_fmtQty(l.prevStock)} ${l.uom}',
          reqQtyTxt,
          recQtyTxt,
          recDateTxt,
          pend > 0 ? '${_fmtQty(pend)} ${l.uom}' : '0',
          st,
          l.remarks,
        ]);
      } else {
        rows.add([
          '${i + 1}',
          _formatSheetDate(req.date),
          l.itemName.toUpperCase(),
          reqQtyTxt,
          recQtyTxt,
          recDateTxt,
          st,
        ]);
      }
    }

    // Sent Tools & Return Requests section for Full Report
    final List<List<String>> extraRows = [];
    if (isFull) {
      for (var st in sentTools.where((s) => s.requisitionId == req.id)) {
        extraRows.add([
          'SENT OUT',
          _formatSheetDate(st.sentDate),
          '${st.itemName}${st.serialNo.isNotEmpty ? " (Sr: ${st.serialNo})" : ""}',
          '${_fmtQty(st.qty)} ${st.uom}',
          st.purpose,
          st.status,
        ]);
      }
      for (var rt
          in sentTools.where((s) => req.returnRequestedToolIds.contains(s.id))) {
        extraRows.add([
          'RETURN REQUEST',
          _formatSheetDate(rt.sentDate),
          '${rt.itemName}${rt.serialNo.isNotEmpty ? " (Sr: ${rt.serialNo})" : ""}',
          '${_fmtQty(rt.qty)} ${rt.uom}',
          'Sent for ${rt.purpose} — PLEASE RETURN',
          rt.status,
        ]);
      }
    }

    if (isPdf) {
      await _exportRowsToPdfAndSave(
        fileName: 'Req_${req.reqNo}_${mode}_$nowStr.pdf',
        sheetTitle: title,
        subtitle: subtitle,
        headers: headers,
        rows: rows,
        extraSectionTitle: extraRows.isNotEmpty
            ? 'TOOLS / MACHINES SENT OUT & RETURN REQUESTS'
            : null,
        extraHeaders: extraRows.isNotEmpty
            ? ['Action', 'Sent Date', 'Item / Machine', 'Qty', 'Purpose', 'Status']
            : null,
        extraRows: extraRows.isNotEmpty ? extraRows : null,
      );
    } else {
      await _exportRowsToExcelAndSave(
        fileName: 'Req_${req.reqNo}_${mode}_$nowStr.xlsx',
        sheetTitle: title,
        subtitle: subtitle,
        headers: headers,
        rows: rows,
        extraSectionTitle: extraRows.isNotEmpty
            ? 'TOOLS / MACHINES SENT OUT & RETURN REQUESTS'
            : null,
        extraHeaders: extraRows.isNotEmpty
            ? ['Action', 'Sent Date', 'Item / Machine', 'Qty', 'Purpose', 'Status']
            : null,
        extraRows: extraRows.isNotEmpty ? extraRows : null,
      );
    }
  }

  // ===================================================================
  // PENDING / NOT RECEIVED ITEMS PAGE
  // ===================================================================

  String _pendingFilterMode = 'ALL';

  List<Map<String, dynamic>> _collectPendingItems() {
    final List<Map<String, dynamic>> list = [];
    int sr = 1;
    for (var req in requisitions) {
      for (var line in req.items) {
        final double pending = line.reqQty - line.receivedQty;
        if (pending > 0) {
          final int days = _daysElapsed(req.date);
          final String status = days > 10
              ? 'OVER 10 DAYS'
              : (line.receivedQty > 0 ? 'Partial ($days d)' : 'Pending ($days d)');
          list.add({
            'sr': sr++,
            'req': req,
            'line': line,
            'pending': pending,
            'days': days,
            'status': status,
          });
        }
      }
    }
    return list;
  }

  Widget _buildPendingItemsScreen() {
    final String q = _pendingSearchCtrl.text.trim().toLowerCase();
    final allPending = _collectPendingItems();

    final filtered = allPending.where((row) {
      final MaterialRequisition req = row['req'];
      final RequisitionLine line = row['line'];
      final int days = row['days'];
      if (_pendingFilterMode == 'OVER10' && days <= 10) return false;
      if (_pendingFilterMode == 'PARTIAL' && line.receivedQty <= 0) {
        return false;
      }
      if (_pendingFilterMode == 'ZERO' && line.receivedQty > 0) return false;
      if (q.isEmpty) return true;
      return line.itemName.toLowerCase().contains(q) ||
          req.reqNo.toLowerCase().contains(q) ||
          req.targetStore.toLowerCase().contains(q) ||
          req.date.contains(q);
    }).toList();

    return Scaffold(
      floatingActionButton: filtered.isNotEmpty
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF0B2545),
              icon: const Icon(Icons.repeat, color: Colors.white),
              label: const Text('Re-Request All Listed',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              onPressed: () {
                final prefill = filtered.map((row) {
                  final RequisitionLine line = row['line'];
                  final double pend = row['pending'];
                  return RequisitionLine(
                    itemId: line.itemId,
                    itemName: line.itemName,
                    uom: line.uom,
                    prevStock: _getItemCurrentStock(line.itemId),
                    reqQty: pend,
                  );
                }).toList();
                _openRequisitionDialog(prefillShortLines: prefill);
              },
            )
          : null,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
            color: const Color(0xFF0B2545).withOpacity(0.05),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Not Received / Pending Items (${filtered.length})',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF0B2545)),
                    ),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade700,
                              foregroundColor: Colors.white),
                          icon: const Icon(Icons.table_chart, size: 14),
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Excel',
                                  style: TextStyle(fontSize: 11)),
                              _shortcutBadge('Ctrl+E', light: true),
                            ],
                          ),
                          onPressed: () =>
                              _exportPendingItemsList(isPdf: false),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.shade700,
                              foregroundColor: Colors.white),
                          icon: const Icon(Icons.picture_as_pdf, size: 14),
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('PDF', style: TextStyle(fontSize: 11)),
                              _shortcutBadge('Ctrl+P', light: true),
                            ],
                          ),
                          onPressed: () => _exportPendingItemsList(isPdf: true),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _pendingSearchCtrl,
                  focusNode: _pendingSearchFocus,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, size: 18),
                    hintText:
                        'Search Pending Item, Req #, Target Store, Date... [Ctrl+F]',
                    suffixIcon: q.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _pendingSearchCtrl.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                          label: const Text('All Pending'),
                          selected: _pendingFilterMode == 'ALL',
                          onSelected: (_) =>
                              setState(() => _pendingFilterMode = 'ALL')),
                      const SizedBox(width: 6),
                      FilterChip(
                          label: const Text('Over 10 Days'),
                          selected: _pendingFilterMode == 'OVER10',
                          onSelected: (_) =>
                              setState(() => _pendingFilterMode = 'OVER10')),
                      const SizedBox(width: 6),
                      FilterChip(
                          label: const Text('Never Received (0)'),
                          selected: _pendingFilterMode == 'ZERO',
                          onSelected: (_) =>
                              setState(() => _pendingFilterMode = 'ZERO')),
                      const SizedBox(width: 6),
                      FilterChip(
                          label: const Text('Partial Received'),
                          selected: _pendingFilterMode == 'PARTIAL',
                          onSelected: (_) =>
                              setState(() => _pendingFilterMode = 'PARTIAL')),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                        'All requested items have been received! Zero pending items.',
                        style: TextStyle(fontWeight: FontWeight.bold)))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 80),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, idx) {
                      final row = filtered[idx];
                      final MaterialRequisition req = row['req'];
                      final RequisitionLine line = row['line'];
                      final double pending = row['pending'];
                      final int days = row['days'];
                      final bool isOver10 = days > 10;
                      final String touchKey = '${req.id}_${line.itemId}';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: isOver10
                              ? Colors.red.shade50
                              : (touchedId == touchKey
                                  ? const Color(0xFFFEF3C7)
                                  : Colors.white),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isOver10
                                ? Colors.red
                                : (touchedId == touchKey
                                    ? const Color(0xFFF25F22)
                                    : Colors.black12),
                            width: isOver10 ? 1.5 : 1.0,
                          ),
                        ),
                        child: ListTile(
                          onTap: () => _toggleTouch(touchKey),
                          leading: CircleAvatar(
                            backgroundColor: isOver10
                                ? Colors.red
                                : const Color(0xFF0B2545),
                            child: Text('${row['sr']}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                  child: Text(line.itemName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13))),
                              if (isOver10)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(4)),
                                  child: const Text('OVER 10 DAYS',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold)),
                                ),
                            ],
                          ),
                          subtitle: Text(
                            'Req #: ${req.reqNo} | Req Date: ${_formatSheetDate(req.date)} | Store: ${req.targetStore}\n'
                            'Required: ${_fmtQty(line.reqQty)} ${line.uom} | Received: ${_fmtQty(line.receivedQty)} ${line.uom} | Pending: ${_fmtQty(pending)} ${line.uom}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0B2545),
                                    foregroundColor: Colors.white),
                                onPressed: () =>
                                    _openRequisitionReceiveDialog(req),
                                child: const Text('Receive',
                                    style: TextStyle(fontSize: 10)),
                              ),
                              IconButton(
                                tooltip: 'Edit Requisition',
                                icon: const Icon(Icons.edit,
                                    size: 16, color: Colors.blue),
                                onPressed: () =>
                                    _openRequisitionDialog(existingReq: req),
                              ),
                              IconButton(
                                tooltip: 'Re-Request Only This Item',
                                icon: const Icon(Icons.repeat,
                                    size: 16, color: Colors.orange),
                                onPressed: () => _openRequisitionDialog(
                                  prefillShortLines: [
                                    RequisitionLine(
                                      itemId: line.itemId,
                                      itemName: line.itemName,
                                      uom: line.uom,
                                      prevStock:
                                          _getItemCurrentStock(line.itemId),
                                      reqQty: pending,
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
        ],
      ),
    );
  }

  Future<void> _exportPendingItemsList({required bool isPdf}) async {
    final allPending = _collectPendingItems();
    final nowStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final headers = [
      'Sr. No.',
      'Requesting Date',
      'Item Name',
      'Required Qty',
      'Receiving Qty',
      'Receiving Date',
      'Status',
    ];
    final List<List<String>> rows = [];
    for (var row in allPending) {
      final MaterialRequisition req = row['req'];
      final RequisitionLine line = row['line'];
      final int days = row['days'];
      final String status = days > 10
          ? 'OVER 10 DAYS'
          : (line.receivedQty > 0 ? 'PARTIAL' : 'PENDING');
      rows.add([
        '${row['sr']}',
        _formatSheetDate(req.date),
        line.itemName.toUpperCase(),
        '${_fmtQty(line.reqQty)} ${line.uom}'.toUpperCase(),
        line.receivedQty > 0
            ? '${_fmtQty(line.receivedQty)} ${line.uom}'.toUpperCase()
            : '',
        line.receivingDate.isNotEmpty
            ? _formatSheetDate(line.receivingDate)
            : '',
        status,
      ]);
    }
    if (isPdf) {
      await _exportRowsToPdfAndSave(
        fileName: 'Pending_Items_$nowStr.pdf',
        sheetTitle: 'SAARI GENERAL STORE - PENDING / NOT RECEIVED ITEMS',
        subtitle:
            'Total Pending Lines: ${rows.length} | Generated: ${DateFormat('dd-MMM-yyyy').format(DateTime.now())}',
        headers: headers,
        rows: rows,
      );
    } else {
      await _exportRowsToExcelAndSave(
        fileName: 'Pending_Items_$nowStr.xlsx',
        sheetTitle: 'SAARI GENERAL STORE - PENDING / NOT RECEIVED ITEMS',
        subtitle:
            'Total Pending Lines: ${rows.length} | Generated: ${DateFormat('dd-MMM-yyyy').format(DateTime.now())}',
        headers: headers,
        rows: rows,
      );
    }
  }
```
  // =====================================================================
// PART 3 OF 3: JPs, RETURNS/ALARMS, STORE SEARCH, ITEM DETAIL, SETTINGS & BUILD
// =====================================================================

  Widget _buildJpScreen() {
    final String q = _jpSearchCtrl.text.trim().toLowerCase();
    final filteredJps = jpList.where((j) {
      if (q.isEmpty) return true;
      return j.name.toLowerCase().contains(q) ||
          j.location.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0B2545),
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add New JP',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            _shortcutBadge('Ctrl+N', light: true),
          ],
        ),
        onPressed: () => _openJpDialog(),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
            child: TextField(
              controller: _jpSearchCtrl,
              focusNode: _jpSearchFocus,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, size: 18),
                hintText: 'Search JP Name or Location... [Ctrl+F]',
                suffixIcon: q.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _jpSearchCtrl.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: filteredJps.isEmpty
                ? const Center(child: Text('No JPs Found. Tap "Add New JP".'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 80),
                    itemCount: filteredJps.length,
                    itemBuilder: (ctx, idx) {
                      final jp = filteredJps[idx];
                      final int totalIssues = transactions
                          .where(
                              (t) => t.jpName == jp.name && t.type == 'ISSUE')
                          .length;
                      final int pendingReturns = transactions
                          .where((t) =>
                              t.jpName == jp.name &&
                              t.type == 'ISSUE' &&
                              t.isReturnable &&
                              !t.isReturned)
                          .length;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: _cardTouchStyle(jp.id),
                        child: ListTile(
                          onTap: () {
                            _toggleTouch(jp.id);
                            _openJpDetailProfileScreen(jp);
                          },
                          leading: const CircleAvatar(
                              backgroundColor: Color(0xFF0B2545),
                              child: Icon(Icons.engineering,
                                  color: Colors.white, size: 18)),
                          title: Text(jp.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text(
                              'Location: ${jp.location.isEmpty ? "Site" : jp.location} | Issues: $totalIssues | Pending Returns: $pendingReturns',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: pendingReturns > 0
                                      ? Colors.red.shade700
                                      : Colors.black54,
                                  fontWeight: pendingReturns > 0
                                      ? FontWeight.bold
                                      : FontWeight.normal)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                  tooltip: 'Edit JP',
                                  icon: const Icon(Icons.edit,
                                      size: 16, color: Colors.blue),
                                  onPressed: () =>
                                      _openJpDialog(existingJp: jp)),
                              IconButton(
                                  tooltip: 'Delete JP',
                                  icon: const Icon(Icons.delete,
                                      size: 16, color: Colors.red),
                                  onPressed: () => _deleteJpProfile(jp)),
                              const Icon(Icons.arrow_forward_ios, size: 14),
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

  void _openJpDialog({JpProfile? existingJp}) async {
    final bool isEdit = existingJp != null;
    if (isEdit && !await _authenticateAction('Edit JP')) return;
    final nameCtrl = TextEditingController(text: isEdit ? existingJp.name : '');
    final locCtrl =
        TextEditingController(text: isEdit ? existingJp.location : '');

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'Edit JP Profile' : 'Add New JP Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'JP Name *')),
            const SizedBox(height: 8),
            TextField(
                controller: locCtrl,
                decoration:
                    const InputDecoration(labelText: 'Location / Line')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel [Esc]')),
          ElevatedButton(
            onPressed: () {
              final n = nameCtrl.text.trim();
              if (n.isEmpty) return;
              setState(() {
                if (isEdit) {
                  final old = existingJp.name;
                  existingJp.name = n;
                  existingJp.location = locCtrl.text.trim();
                  existingJp.updatedAt = DateTime.now().toIso8601String();
                  for (var t in transactions) {
                    if (t.jpName == old) t.jpName = n;
                  }
                } else {
                  jpList.add(JpProfile(
                      id: const Uuid().v4(),
                      name: n,
                      location: locCtrl.text.trim(),
                      updatedAt: DateTime.now().toIso8601String()));
                }
              });
              _saveData();
              _syncWithCloud(silent: true);
              Navigator.pop(ctx);
            },
            child: const Text('Save [Enter]'),
          ),
        ],
      ),
    );
  }

  void _deleteJpProfile(JpProfile jp) async {
    if (!await _authenticateAction('Delete JP Profile')) return;
    setState(() {
      jpList.removeWhere((j) => j.id == jp.id);
      deletedJpIds.add(jp.id);
      recycleBin.insert(
          0,
          TrashItem(
              id: jp.id,
              type: 'JP',
              title: 'JP: ${jp.name}',
              subtitle: 'Location: ${jp.location}',
              deletedAt: DateTime.now().toIso8601String(),
              rawData: jp.toMap()));
    });
    _saveData();
    _syncWithCloud(silent: true);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('JP moved to Recycle Bin!')));
    }
  }

  void _openJpDetailProfileScreen(JpProfile jp) {
    String dateFilter = 'ALL';
    DateTime? cStart, cEnd;
    int viewMode = 0; // 0 = Date-wise, 1 = Item Totals, 2 = Pending Returns

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (ctx, setPState) {
            final now = DateTime.now();
            final todayStr = DateFormat('yyyy-MM-dd').format(now);
            final allTx =
                transactions.where((t) => t.jpName == jp.name).toList();

            final filteredTx = allTx.where((t) {
              final d = DateTime.tryParse(t.date);
              if (d == null) return true;
              if (dateFilter == 'TODAY') {
                return d.year == now.year &&
                    d.month == now.month &&
                    d.day == now.day;
              }
              if (dateFilter == 'WEEK') return now.difference(d).inDays <= 7;
              if (dateFilter == 'MONTH') {
                return d.year == now.year && d.month == now.month;
              }
              if (cStart != null && cEnd != null) {
                return !d.isBefore(cStart!) && !d.isAfter(cEnd!);
              }
              return true;
            }).toList();

            filteredTx.sort((a, b) => b.date.compareTo(a.date));

            final Map<String, List<StoreTx>> groupedByDate = {};
            for (var t in filteredTx) {
              groupedByDate.putIfAbsent(t.date, () => []).add(t);
            }
            final sortedDates = groupedByDate.keys.toList()
              ..sort((a, b) => b.compareTo(a));

            final Map<String, List<StoreTx>> groupedByItem = {};
            for (var t in filteredTx) {
              groupedByItem
                  .putIfAbsent(t.itemId.isNotEmpty ? t.itemId : t.itemName,
                      () => [])
                  .add(t);
            }

            final pendingReturnsForJp = allTx
                .where(
                    (t) => t.type == 'ISSUE' && t.isReturnable && !t.isReturned)
                .toList()
              ..sort((a, b) {
                final da = DateTime.tryParse(a.returnDueDate) ?? DateTime(2099);
                final db = DateTime.tryParse(b.returnDueDate) ?? DateTime(2099);
                return da.compareTo(db);
              });

            return Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B2545),
                foregroundColor: Colors.white,
                title: Text('${jp.name} (${jp.location.isEmpty ? "Site" : jp.location})',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                actions: [
                  IconButton(
                      icon: const Icon(Icons.table_chart,
                          color: Colors.greenAccent),
                      tooltip: 'Export Excel',
                      onPressed: () =>
                          _exportJpLedgerDoc(jp, filteredTx, isPdf: false)),
                  IconButton(
                      icon: const Icon(Icons.picture_as_pdf,
                          color: Colors.redAccent),
                      tooltip: 'Export PDF',
                      onPressed: () =>
                          _exportJpLedgerDoc(jp, filteredTx, isPdf: true)),
                ],
              ),
              floatingActionButton: FloatingActionButton.extended(
                backgroundColor: const Color(0xFFF25F22),
                icon: const Icon(Icons.send, color: Colors.white),
                label: const Text('Issue Material',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                onPressed: () async {
                  await _openMaterialIssueToJpDialog(jp);
                  setPState(() {});
                },
              ),
              body: Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      children: [
                        FilterChip(
                            label: const Text('All Time'),
                            selected: dateFilter == 'ALL',
                            onSelected: (_) => setPState(() {
                                  dateFilter = 'ALL';
                                  cStart = null;
                                  cEnd = null;
                                })),
                        const SizedBox(width: 4),
                        FilterChip(
                            label: const Text('Today'),
                            selected: dateFilter == 'TODAY',
                            onSelected: (_) =>
                                setPState(() => dateFilter = 'TODAY')),
                        const SizedBox(width: 4),
                        FilterChip(
                            label: const Text('Last 7 Days'),
                            selected: dateFilter == 'WEEK',
                            onSelected: (_) =>
                                setPState(() => dateFilter = 'WEEK')),
                        const SizedBox(width: 4),
                        FilterChip(
                            label: const Text('This Month'),
                            selected: dateFilter == 'MONTH',
                            onSelected: (_) =>
                                setPState(() => dateFilter = 'MONTH')),
                        const SizedBox(width: 4),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.date_range, size: 14),
                          label: Text(
                              cStart != null
                                  ? '${DateFormat('dd/MM').format(cStart!)} - ${DateFormat('dd/MM').format(cEnd!)}'
                                  : 'Custom Range',
                              style: const TextStyle(fontSize: 11)),
                          onPressed: () async {
                            final r = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2035));
                            if (r != null) {
                              setPState(() {
                                dateFilter = 'CUSTOM';
                                cStart = r.start;
                                cEnd = r.end;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setPState(() => viewMode = 0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: viewMode == 0
                                    ? const Color(0xFF0B2545)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Center(
                                child: Text('Date-wise Ledger',
                                    style: TextStyle(
                                        color: viewMode == 0
                                            ? Colors.white
                                            : Colors.black87,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11)),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => setPState(() => viewMode = 1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: viewMode == 1
                                    ? const Color(0xFFF25F22)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Center(
                                child: Text('Item Totals',
                                    style: TextStyle(
                                        color: viewMode == 1
                                            ? Colors.white
                                            : Colors.black87,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11)),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => setPState(() => viewMode = 2),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: viewMode == 2
                                    ? Colors.red.shade700
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Center(
                                child: Text(
                                    'Pending Returns (${pendingReturnsForJp.length})',
                                    style: TextStyle(
                                        color: viewMode == 2
                                            ? Colors.white
                                            : (pendingReturnsForJp.isNotEmpty
                                                ? Colors.red.shade700
                                                : Colors.black87),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: viewMode == 2
                        // TAB 3: DEDICATED PENDING RETURNS FOR THIS JP
                        ? (pendingReturnsForJp.isEmpty
                            ? Center(
                                child: Text(
                                    'No Pending Returnable Items for ${jp.name}!'))
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(8, 6, 8, 80),
                                itemCount: pendingReturnsForJp.length,
                                itemBuilder: (ctx, idx) {
                                  final t = pendingReturnsForJp[idx];
                                  final due =
                                      DateTime.tryParse(t.returnDueDate) ??
                                          DateTime(2099);
                                  final bool isOverdue = due.isBefore(now);
                                  final String srTxt = t.serialNo.isNotEmpty
                                      ? ' | Sr: ${t.serialNo}'
                                      : '';
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 6),
                                    decoration: BoxDecoration(
                                      color: isOverdue
                                          ? Colors.red.shade50
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                          color: isOverdue
                                              ? Colors.red
                                              : Colors.teal,
                                          width: isOverdue ? 1.8 : 1.0),
                                    ),
                                    child: ListTile(
                                      leading: Icon(
                                          isOverdue
                                              ? Icons.warning
                                              : Icons.assignment_return,
                                          color: isOverdue
                                              ? Colors.red
                                              : Colors.teal),
                                      title: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${t.itemName} - ${_fmtQty(t.qty)} ${t.uom}$srTxt',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12),
                                            ),
                                          ),
                                          if (isOverdue)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 5,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                  color: Colors.red,
                                                  borderRadius:
                                                      BorderRadius.circular(4)),
                                              child: const Text('OVERDUE',
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 9,
                                                      fontWeight:
                                                          FontWeight.bold)),
                                            ),
                                        ],
                                      ),
                                      subtitle: Text(
                                        'Issued: ${_formatSheetDate(t.date)} | Return Due: ${_formatSheetDate(t.returnDueDate)}${t.hasAlarm ? " | Alarm Active" : ""}',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                      trailing: Wrap(
                                        spacing: 4,
                                        children: [
                                          IconButton(
                                            tooltip:
                                                'Extend Due Date / Update Alarm',
                                            icon: const Icon(Icons.alarm_add,
                                                size: 18,
                                                color: Colors.deepOrange),
                                            onPressed: () =>
                                                _openUpdateReturnAlarmDialog(
                                                    t, () => setPState(() {})),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.teal,
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8)),
                                            onPressed: () => _markItemReturned(
                                                t, () => setPState(() {})),
                                            child: const Text('Return',
                                                style: TextStyle(fontSize: 10)),
                                          ),
                                          IconButton(
                                            tooltip: 'Edit',
                                            icon: const Icon(Icons.edit,
                                                size: 16, color: Colors.blue),
                                            onPressed: () =>
                                                _editStoreTransaction(
                                                    t, () => setPState(() {})),
                                          ),
                                          IconButton(
                                            tooltip: 'Delete',
                                            icon: const Icon(Icons.delete,
                                                size: 16, color: Colors.red),
                                            onPressed: () =>
                                                _deleteStoreTransaction(
                                                    t, () => setPState(() {})),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ))
                        : filteredTx.isEmpty
                            ? const Center(
                                child: Text(
                                    'No material records found for this period.'))
                            : viewMode == 1
                                // TAB 2: ITEM TOTALS SUMMARY
                                ? ListView.builder(
                                    padding:
                                        const EdgeInsets.fromLTRB(8, 6, 8, 80),
                                    itemCount: groupedByItem.keys.length,
                                    itemBuilder: (ctx, idx) {
                                      final k =
                                          groupedByItem.keys.elementAt(idx);
                                      final itemTxs = groupedByItem[k]!;
                                      final first = itemTxs.first;
                                      final double totalQtyIssued = itemTxs
                                          .where((x) => x.type == 'ISSUE')
                                          .fold(0.0, (sum, x) => sum + x.qty);
                                      final double totalQtyReturned = itemTxs
                                          .where((x) => x.type == 'RETURN')
                                          .fold(0.0, (sum, x) => sum + x.qty);
                                      final int issueCount = itemTxs
                                          .where((x) => x.type == 'ISSUE')
                                          .length;

                                      return Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: const Color(0xFF0B2545)
                                                  .withOpacity(0.2)),
                                        ),
                                        child: ExpansionTile(
                                          leading: CircleAvatar(
                                            backgroundColor:
                                                const Color(0xFF0B2545),
                                            child: Text('${idx + 1}',
                                                style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ),
                                          title: Text(first.itemName,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13)),
                                          subtitle: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const SizedBox(height: 2),
                                              Text(
                                                  'Total Issued: ${_fmtQty(totalQtyIssued)} ${first.uom} ($issueCount Times)',
                                                  style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color:
                                                          Color(0xFFF25F22))),
                                              if (totalQtyReturned > 0)
                                                Text(
                                                    'Total Returned: ${_fmtQty(totalQtyReturned)} ${first.uom}',
                                                    style: const TextStyle(
                                                        fontSize: 10,
                                                        color: Colors.teal,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                            ],
                                          ),
                                          children: [
                                            const Divider(height: 1),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 6),
                                              color: Colors.grey.shade50,
                                              alignment: Alignment.centerLeft,
                                              child: const Text(
                                                  'Date-wise Issue & Return History:',
                                                  style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.blueGrey)),
                                            ),
                                            ...itemTxs.map((t) {
                                              bool isIss = t.type == 'ISSUE';
                                              String sr = t.serialNo.isNotEmpty
                                                  ? ' | Sr: ${t.serialNo}'
                                                  : '';
                                              return Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 6),
                                                decoration: const BoxDecoration(
                                                    border: Border(
                                                        bottom: BorderSide(
                                                            color:
                                                                Colors.black12,
                                                            width: 0.5))),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                        isIss
                                                            ? Icons.arrow_upward
                                                            : Icons
                                                                .assignment_return,
                                                        size: 16,
                                                        color: isIss
                                                            ? Colors
                                                                .orange.shade800
                                                            : Colors.teal),
                                                    const SizedBox(width: 8),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                              '${_formatSheetDate(t.date)}  •  ${_fmtQty(t.qty)} ${t.uom}$sr',
                                                              style: const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize:
                                                                      11)),
                                                          if (t.remarks
                                                              .isNotEmpty)
                                                            Text(
                                                                'Note: ${t.remarks}',
                                                                style: const TextStyle(
                                                                    fontSize:
                                                                        10,
                                                                    color: Colors
                                                                        .black54)),
                                                        ],
                                                      ),
                                                    ),
                                                    if (t.isReturnable &&
                                                        !t.isReturned) ...[
                                                      IconButton(
                                                        tooltip:
                                                            'Extend Date / Alarm',
                                                        icon: const Icon(
                                                            Icons.alarm_add,
                                                            size: 16,
                                                            color: Colors
                                                                .deepOrange),
                                                        onPressed: () =>
                                                            _openUpdateReturnAlarmDialog(
                                                                t,
                                                                () => setPState(
                                                                    () {})),
                                                      ),
                                                      ElevatedButton(
                                                        style: ElevatedButton
                                                            .styleFrom(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .symmetric(
                                                                        horizontal:
                                                                            8),
                                                                minimumSize:
                                                                    const Size(
                                                                        0, 26)),
                                                        onPressed: () =>
                                                            _markItemReturned(
                                                                t,
                                                                () => setPState(
                                                                    () {})),
                                                        child: const Text(
                                                            'Return',
                                                            style: TextStyle(
                                                                fontSize: 10)),
                                                      ),
                                                    ],
                                                    IconButton(
                                                        icon: const Icon(
                                                            Icons.edit,
                                                            size: 15,
                                                            color: Colors.blue),
                                                        onPressed: () =>
                                                            _editStoreTransaction(
                                                                t,
                                                                () => setPState(
                                                                    () {}))),
                                                    IconButton(
                                                        icon: const Icon(
                                                            Icons.delete,
                                                            size: 15,
                                                            color: Colors.red),
                                                        onPressed: () =>
                                                            _deleteStoreTransaction(
                                                                t,
                                                                () => setPState(
                                                                    () {}))),
                                                  ],
                                                ),
                                              );
                                            }),
                                          ],
                                        ),
                                      );
                                    },
                                  )
                                // TAB 1: DATE-WISE LEDGER
                                : ListView.builder(
                                    padding:
                                        const EdgeInsets.fromLTRB(8, 6, 8, 80),
                                    itemCount: sortedDates.length,
                                    itemBuilder: (ctx, dIdx) {
                                      final dateStr = sortedDates[dIdx];
                                      final listForDate =
                                          groupedByDate[dateStr]!;
                                      final bool isToday = (dateStr == todayStr);

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: double.infinity,
                                            margin: const EdgeInsets.only(
                                                top: 8, bottom: 6),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: isToday
                                                  ? const Color(0xFFE8F5E9)
                                                  : const Color(0xFF0B2545)
                                                      .withOpacity(0.08),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                  color: isToday
                                                      ? Colors.green
                                                      : const Color(0xFF0B2545)
                                                          .withOpacity(0.3),
                                                  width: 1.2),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Row(
                                                  children: [
                                                    Icon(Icons.calendar_month,
                                                        size: 15,
                                                        color: isToday
                                                            ? Colors
                                                                .green.shade800
                                                            : const Color(
                                                                0xFF0B2545)),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      isToday
                                                          ? 'TODAY: ${_formatSheetDate(dateStr)}'
                                                          : 'DATE: ${_formatSheetDate(dateStr)}',
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 12,
                                                        color: isToday
                                                            ? Colors
                                                                .green.shade900
                                                            : const Color(
                                                                0xFF0B2545),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Text(
                                                    '${listForDate.length} items',
                                                    style: TextStyle(
                                                        fontSize: 10,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: isToday
                                                            ? Colors
                                                                .green.shade800
                                                            : Colors.black54)),
                                              ],
                                            ),
                                          ),
                                          ...listForDate.map((t) {
                                            bool isIss = t.type == 'ISSUE';
                                            String srInfo =
                                                t.serialNo.isNotEmpty
                                                    ? ' | Sr: ${t.serialNo}'
                                                    : '';

                                            return Container(
                                              margin: const EdgeInsets.only(
                                                  bottom: 6),
                                              decoration: _cardTouchStyle(t.id),
                                              child: ListTile(
                                                onTap: () => _toggleTouch(t.id),
                                                leading: Icon(
                                                    isIss
                                                        ? Icons.arrow_upward
                                                        : Icons
                                                            .assignment_return,
                                                    color: isIss
                                                        ? Colors.orange.shade800
                                                        : Colors.teal.shade800),
                                                title: Text(
                                                    '${t.itemName} - ${_fmtQty(t.qty)} ${t.uom}$srInfo',
                                                    style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 12)),
                                                subtitle: Text(
                                                    '${t.remarks.isEmpty ? "" : "${t.remarks} | "}${t.isReturnable ? (t.isReturned ? "Returned" : "Due: ${_formatSheetDate(t.returnDueDate)}") : "Consumed"}${t.hasAlarm ? " | Alarm Active" : ""}'),
                                                trailing: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    if (t.isReturnable &&
                                                        !t.isReturned) ...[
                                                      IconButton(
                                                          tooltip:
                                                              'Extend Due Date / Alarm',
                                                          icon: const Icon(
                                                              Icons.alarm_add,
                                                              size: 16,
                                                              color: Colors
                                                                  .deepOrange),
                                                          onPressed: () =>
                                                              _openUpdateReturnAlarmDialog(
                                                                  t,
                                                                  () => setPState(
                                                                      () {}))),
                                                      ElevatedButton(
                                                          onPressed: () =>
                                                              _markItemReturned(
                                                                  t,
                                                                  () => setPState(
                                                                      () {})),
                                                          child: const Text(
                                                              'Return',
                                                              style: TextStyle(
                                                                  fontSize:
                                                                      10))),
                                                    ],
                                                    IconButton(
                                                        tooltip: 'Edit',
                                                        icon: const Icon(
                                                            Icons.edit,
                                                            size: 16,
                                                            color: Colors.blue),
                                                        onPressed: () =>
                                                            _editStoreTransaction(
                                                                t,
                                                                () => setPState(
                                                                    () {}))),
                                                    IconButton(
                                                        tooltip: 'Delete',
                                                        icon: const Icon(
                                                            Icons.delete,
                                                            size: 16,
                                                            color: Colors.red),
                                                        onPressed: () =>
                                                            _deleteStoreTransaction(
                                                                t,
                                                                () => setPState(
                                                                    () {}))),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }),
                                        ],
                                      );
                                    },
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

  void _openUpdateReturnAlarmDialog(StoreTx tx, VoidCallback onDone) async {
    DateTime dueDt = DateTime.tryParse(tx.returnDueDate) ??
        DateTime.now().add(const Duration(days: 7));
    bool alarmOn = tx.hasAlarm;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.alarm_add, color: Colors.deepOrange),
              SizedBox(width: 8),
              Expanded(
                child: Text('Update Return Date & Alarm',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Item: ${tx.itemName} (${_fmtQty(tx.qty)} ${tx.uom})',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 12)),
              Text('JP: ${tx.jpName}',
                  style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFF25F22)),
                ),
                child: Text(
                  'New Return Due Date: ${DateFormat('dd-MMM-yyyy').format(dueDt)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Color(0xFF0B2545)),
                ),
              ),
              const SizedBox(height: 10),
              const Text('Quick Extend from Today / Current Date:',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ActionChip(
                      label: const Text('+3 Days'),
                      onPressed: () => setDState(
                          () => dueDt = dueDt.add(const Duration(days: 3)))),
                  ActionChip(
                      label: const Text('+7 Days'),
                      onPressed: () => setDState(
                          () => dueDt = dueDt.add(const Duration(days: 7)))),
                  ActionChip(
                      label: const Text('+15 Days'),
                      onPressed: () => setDState(
                          () => dueDt = dueDt.add(const Duration(days: 15)))),
                  ActionChip(
                      label: const Text('+30 Days'),
                      onPressed: () => setDState(
                          () => dueDt = dueDt.add(const Duration(days: 30)))),
                  ActionChip(
                      avatar: const Icon(Icons.calendar_today, size: 14),
                      label: const Text('Pick Date'),
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: dueDt,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (d != null) setDState(() => dueDt = d);
                      }),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Alarm Reminder Active',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                value: alarmOn,
                onChanged: (v) => setDState(() => alarmOn = v),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel [Esc]')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0B2545),
                  foregroundColor: Colors.white),
              onPressed: () {
                setState(() {
                  tx.returnDueDate = DateFormat('yyyy-MM-dd').format(dueDt);
                  tx.hasAlarm = alarmOn;
                  tx.updatedAt = DateTime.now().toIso8601String();
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
                onDone();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      backgroundColor: Colors.green,
                      content: Text(
                          'Return Date & Alarm updated to ${DateFormat('dd-MMM-yyyy').format(dueDt)}!')),
                );
              },
              child: const Text('Save Date & Alarm [Enter]'),
            ),
          ],
        ),
      ),
    );
  }

  void _editStoreTransaction(StoreTx t, VoidCallback onDone) async {
    if (!await _authenticateAction('Edit Record')) return;
    final qCtrl = TextEditingController(text: _fmtQty(t.qty));
    final srCtrl = TextEditingController(text: t.serialNo);
    final remCtrl = TextEditingController(text: t.remarks);
    bool isRet = t.isReturnable;
    bool hasAl = t.hasAlarm;
    DateTime dueDt = DateTime.tryParse(t.returnDueDate) ??
        DateTime.now().add(const Duration(days: 7));

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text('Edit Record: ${t.itemName}',
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: qCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        InputDecoration(labelText: 'Quantity (${t.uom}) *')),
                const SizedBox(height: 6),
                TextField(
                    controller: srCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Serial No (Optional)')),
                const SizedBox(height: 6),
                TextField(
                    controller: remCtrl,
                    decoration: const InputDecoration(labelText: 'Remarks')),
                if (t.type == 'ISSUE') ...[
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Returnable Item',
                        style: TextStyle(fontSize: 12)),
                    value: isRet,
                    onChanged: (v) => setDState(() => isRet = v ?? false),
                  ),
                  if (isRet) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Due: ${DateFormat('dd-MMM-yyyy').format(dueDt)}',
                            style: const TextStyle(fontSize: 11)),
                        TextButton(
                          onPressed: () async {
                            final d = await showDatePicker(
                                context: context,
                                initialDate: dueDt,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2035));
                            if (d != null) setDState(() => dueDt = d);
                          },
                          child: const Text('Change Due Date'),
                        ),
                      ],
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Alarm Reminder',
                          style: TextStyle(fontSize: 12)),
                      value: hasAl,
                      onChanged: (v) => setDState(() => hasAl = v ?? false),
                    ),
                  ],
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel [Esc]')),
            ElevatedButton(
              onPressed: () {
                double nq = double.tryParse(qCtrl.text) ?? 0;
                if (nq <= 0) return;
                setState(() {
                  t.qty = nq;
                  t.serialNo = srCtrl.text.trim();
                  t.remarks = remCtrl.text.trim();
                  t.isReturnable = isRet;
                  t.hasAlarm = hasAl;
                  t.returnDueDate =
                      isRet ? DateFormat('yyyy-MM-dd').format(dueDt) : '';
                  t.updatedAt = DateTime.now().toIso8601String();
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
                onDone();
              },
              child: const Text('Update [Enter]'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteStoreTransaction(StoreTx t, VoidCallback onDone) async {
    if (!await _authenticateAction('Delete Transaction Record')) return;
    setState(() {
      transactions.removeWhere((x) => x.id == t.id);
      deletedTxIds.add(t.id);
      recycleBin.insert(
          0,
          TrashItem(
            id: t.id,
            type: 'TX',
            title: '${t.type}: ${t.itemName} (${_fmtQty(t.qty)} ${t.uom})',
            subtitle:
                'JP: ${t.jpName} | Date: ${_formatSheetDate(t.date)} | Sr: ${t.serialNo}',
            deletedAt: DateTime.now().toIso8601String(),
            rawData: t.toMap(),
          ));
    });
    _saveData();
    _syncWithCloud(silent: true);
    onDone();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Record moved to Recycle Bin & stock updated!')));
    }
  }

  Future<void> _openMaterialIssueToJpDialog(JpProfile jp) async {
    final Map<String, int> freq = {};
    for (var t in transactions) {
      if (t.jpName == jp.name && t.type == 'ISSUE') {
        freq[t.itemId] = (freq[t.itemId] ?? 0) + 1;
      }
    }
    final sortedCat = List<CatalogItem>.from(catalog)
      ..sort((a, b) => (freq[b.id] ?? 0).compareTo(freq[a.id] ?? 0));

    final Map<String, bool> chk = {for (var i in catalog) i.id: false};
    final Map<String, bool> ret = {
      for (var i in catalog) i.id: i.isReturnableDefault
    };
    final Map<String, bool> alarmMap = {for (var i in catalog) i.id: false};
    final Map<String, TextEditingController> qCtrls = {
      for (var i in catalog) i.id: TextEditingController(text: '1')
    };
    final Map<String, TextEditingController> srCtrls = {
      for (var i in catalog) i.id: TextEditingController()
    };
    final Map<String, DateTime> returnDates = {
      for (var i in catalog)
        i.id: DateTime.now().add(const Duration(days: 7))
    };

    DateTime selDate = DateTime.now();
    String searchIssue = '';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          final displayList = sortedCat
              .where((i) =>
                  i.name.toLowerCase().contains(searchIssue.toLowerCase()) ||
                  i.category.toLowerCase().contains(searchIssue.toLowerCase()))
              .toList();

          return AlertDialog(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Issue Material to ${jp.name}',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: selDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );
                    if (d != null) setDState(() => selDate = d);
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: const Color(0xFFF25F22), width: 1.2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.edit_calendar,
                            size: 15, color: Color(0xFFF25F22)),
                        const SizedBox(width: 6),
                        Text(
                          'Issue Date: ${DateFormat('dd-MMM-yyyy').format(selDate)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Color(0xFF0B2545)),
                        ),
                        const SizedBox(width: 6),
                        const Text('(Change Date)',
                            style: TextStyle(
                                fontSize: 10,
                                color: Colors.blueGrey,
                                decoration: TextDecoration.underline)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 540,
              height: 480,
              child: Column(
                children: [
                  TextField(
                      decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search, size: 16),
                          hintText: 'Quick Search Material...'),
                      onChanged: (v) =>
                          setDState(() => searchIssue = v.trim())),
                  const SizedBox(height: 6),
                  Expanded(
                    child: ListView.builder(
                      itemCount: displayList.length,
                      itemBuilder: (ctx, idx) {
                        final item = displayList[idx];
                        final isChecked = chk[item.id] ?? false;
                        final ctrl = qCtrls[item.id]!;
                        final srCtrl = srCtrls[item.id]!;
                        final curStock = _getItemCurrentStock(item.id);

                        return Container(
                          color: isChecked
                              ? const Color(0xFFFFF7ED)
                              : Colors.transparent,
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Checkbox(
                                      value: isChecked,
                                      onChanged: (v) => setDState(
                                          () => chk[item.id] = v ?? false)),
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                        Text(item.name,
                                            style: TextStyle(
                                                fontWeight: isChecked
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                fontSize: 12)),
                                        Text(
                                            'Stock: ${_fmtQty(curStock)} ${item.uom} | Issued before: ${freq[item.id] ?? 0}',
                                            style: TextStyle(
                                                fontSize: 10,
                                                color: curStock > 0
                                                    ? Colors.green
                                                    : Colors.red)),
                                      ])),
                                  if (isChecked) ...[
                                    IconButton(
                                        icon: const Icon(Icons.remove_circle,
                                            size: 18, color: Colors.red),
                                        onPressed: () {
                                          double q =
                                              double.tryParse(ctrl.text) ?? 1;
                                          if (q > 1) {
                                            ctrl.text = _fmtQty(q - 1);
                                            setDState(() {});
                                          }
                                        }),
                                    SizedBox(
                                        width: 45,
                                        child: TextField(
                                            controller: ctrl,
                                            keyboardType: TextInputType.number,
                                            textAlign: TextAlign.center)),
                                    IconButton(
                                        icon: const Icon(Icons.add_circle,
                                            size: 18, color: Colors.green),
                                        onPressed: () {
                                          double q =
                                              double.tryParse(ctrl.text) ?? 0;
                                          ctrl.text = _fmtQty(q + 1);
                                          setDState(() {});
                                        }),
                                  ],
                                ],
                              ),
                              if (isChecked)
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 36, bottom: 6, right: 6),
                                  child: Column(
                                    children: [
                                      TextField(
                                        controller: srCtrl,
                                        style: const TextStyle(fontSize: 11),
                                        decoration: const InputDecoration(
                                            labelText: 'Serial No (Optional)',
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4)),
                                      ),
                                      const SizedBox(height: 4),
                                      Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 4,
                                        children: [
                                          Checkbox(
                                              value: ret[item.id] ?? false,
                                              onChanged: (v) => setDState(() =>
                                                  ret[item.id] = v ?? false)),
                                          const Text('Returnable',
                                              style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.teal,
                                                  fontWeight: FontWeight.bold)),
                                          if (ret[item.id] == true) ...[
                                            TextButton.icon(
                                              icon: const Icon(
                                                  Icons.calendar_today,
                                                  size: 13),
                                              label: Text(
                                                  'Due: ${DateFormat('dd-MMM').format(returnDates[item.id]!)}',
                                                  style: const TextStyle(
                                                      fontSize: 11)),
                                              onPressed: () async {
                                                final d = await showDatePicker(
                                                    context: context,
                                                    initialDate:
                                                        returnDates[item.id]!,
                                                    firstDate: DateTime(2020),
                                                    lastDate: DateTime(2035));
                                                if (d != null) {
                                                  setDState(() =>
                                                      returnDates[item.id] = d);
                                                }
                                              },
                                            ),
                                            Checkbox(
                                                value:
                                                    alarmMap[item.id] ?? false,
                                                onChanged: (v) => setDState(
                                                    () => alarmMap[item.id] =
                                                        v ?? false)),
                                            const Text('Set Alarm',
                                                style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.deepOrange,
                                                    fontWeight:
                                                        FontWeight.bold)),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel [Esc]')),
              ElevatedButton(
                onPressed: () async {
                  final List<StoreTx> issues = [];
                  final formattedDate =
                      DateFormat('yyyy-MM-dd').format(selDate);

                  for (var item in catalog) {
                    if (chk[item.id] == true) {
                      double q =
                          double.tryParse(qCtrls[item.id]?.text ?? '0') ?? 0;
                      if (q > 0) {
                        issues.add(StoreTx(
                          id: const Uuid().v4(),
                          type: 'ISSUE',
                          itemId: item.id,
                          itemName: item.name,
                          category: item.category,
                          uom: item.uom,
                          qty: q,
                          date: formattedDate,
                          jpName: jp.name,
                          serialNo: srCtrls[item.id]?.text.trim() ?? '',
                          isReturnable: ret[item.id] ?? false,
                          hasAlarm: alarmMap[item.id] ?? false,
                          returnDueDate: ret[item.id] == true
                              ? DateFormat('yyyy-MM-dd')
                                  .format(returnDates[item.id]!)
                              : '',
                          updatedAt: DateTime.now().toIso8601String(),
                        ));
                      }
                    }
                  }
                  if (issues.isEmpty) return;
                  if (!await _authenticateAction('Issue Material')) return;
                  setState(() => transactions.addAll(issues));
                  _saveData();
                  _syncWithCloud(silent: true);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Confirm Issue [Enter]'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _markItemReturned(StoreTx tx, VoidCallback onDone) async {
    if (!await _authenticateAction('Receive Return')) return;
    setState(() {
      tx.isReturned = true;
      tx.updatedAt = DateTime.now().toIso8601String();
      transactions.add(StoreTx(
        id: const Uuid().v4(),
        type: 'RETURN',
        itemId: tx.itemId,
        itemName: tx.itemName,
        category: tx.category,
        uom: tx.uom,
        qty: tx.qty,
        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        jpName: tx.jpName,
        serialNo: tx.serialNo,
        remarks: 'Returned',
        updatedAt: DateTime.now().toIso8601String(),
      ));
    });
    _saveData();
    _syncWithCloud(silent: true);
    onDone();
  }

  Future<void> _exportJpLedgerDoc(JpProfile jp, List<StoreTx> list,
      {required bool isPdf}) async {
    final nowStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final headers = [
      'Sr. No.',
      'Date',
      'Type',
      'Item Name',
      'Serial No',
      'Qty',
      'Status',
      'Alarm',
    ];
    final List<List<String>> rows = [];
    for (int i = 0; i < list.length; i++) {
      final t = list[i];
      String st = 'Consumed';
      if (t.type == 'RETURN') {
        st = 'RETURNED';
      } else if (t.isReturnable) {
        if (t.isReturned) {
          st = 'RETURNED';
        } else {
          final due = DateTime.tryParse(t.returnDueDate) ?? DateTime(2099);
          st = due.isBefore(DateTime.now())
              ? 'OVERDUE (${_formatSheetDate(t.returnDueDate)})'
              : 'Pending (Due: ${_formatSheetDate(t.returnDueDate)})';
        }
      }
      rows.add([
        '${i + 1}',
        _formatSheetDate(t.date),
        t.type,
        t.itemName.toUpperCase(),
        t.serialNo.isEmpty ? '-' : t.serialNo,
        '${_fmtQty(t.qty)} ${t.uom}',
        st,
        t.hasAlarm ? 'Active' : '-',
      ]);
    }
    final safeName = jp.name.replaceAll(RegExp(r'[^\w\-]'), '_');
    if (isPdf) {
      await _exportRowsToPdfAndSave(
        fileName: 'Ledger_${safeName}_$nowStr.pdf',
        sheetTitle: 'SAARI GENERAL STORE - JP MATERIAL LEDGER: ${jp.name}',
        subtitle:
            'Location: ${jp.location.isEmpty ? "Site" : jp.location} | Records: ${rows.length}',
        headers: headers,
        rows: rows,
      );
    } else {
      await _exportRowsToExcelAndSave(
        fileName: 'Ledger_${safeName}_$nowStr.xlsx',
        sheetTitle: 'SAARI GENERAL STORE - JP MATERIAL LEDGER: ${jp.name}',
        subtitle:
            'Location: ${jp.location.isEmpty ? "Site" : jp.location} | Records: ${rows.length}',
        headers: headers,
        rows: rows,
      );
    }
  }

  // ===================================================================
  // GLOBAL RETURNS & ALARMS SCREEN (WITH ALARM EXTEND + EDIT + DELETE)
  // ===================================================================

  Widget _buildReturnsAndAlarmsScreen() {
    final now = DateTime.now();
    final returnList = transactions
        .where((t) => t.isReturnable && !t.isReturned && t.type == 'ISSUE')
        .toList();

    returnList.sort((a, b) {
      final da = DateTime.tryParse(a.returnDueDate) ?? DateTime(2099);
      final db = DateTime.tryParse(b.returnDueDate) ?? DateTime(2099);
      final aOver = da.isBefore(now);
      final bOver = db.isBefore(now);
      if (aOver && !bOver) return -1;
      if (!aOver && bOver) return 1;
      return da.compareTo(db);
    });

    final s = _returnSearchCtrl.text.trim().toLowerCase();
    final filtered = returnList.where((t) {
      if (s.isEmpty) return true;
      return t.jpName.toLowerCase().contains(s) ||
          t.itemName.toLowerCase().contains(s) ||
          t.serialNo.toLowerCase().contains(s) ||
          t.returnDueDate.contains(s) ||
          t.date.contains(s);
    }).toList();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _returnSearchCtrl,
              focusNode: _returnSearchFocus,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText:
                    'Search by JP, Item, Serial No, or Date... [Ctrl+F]',
                suffixIcon: s.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _returnSearchCtrl.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No Pending Returnable Items!'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 80),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, idx) {
                      final t = filtered[idx];
                      final due =
                          DateTime.tryParse(t.returnDueDate) ?? DateTime(2099);
                      final isOverdue = due.isBefore(now);
                      String srTxt =
                          t.serialNo.isNotEmpty ? ' | Sr: ${t.serialNo}' : '';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: isOverdue
                              ? Colors.red.shade50
                              : (touchedId == t.id
                                  ? const Color(0xFFFEF3C7)
                                  : Colors.white),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: isOverdue
                                  ? Colors.red
                                  : (touchedId == t.id
                                      ? const Color(0xFFF25F22)
                                      : Colors.black12),
                              width:
                                  isOverdue || (touchedId == t.id) ? 2.0 : 1.0),
                        ),
                        child: ListTile(
                          onTap: () => _toggleTouch(t.id),
                          leading: Icon(
                              isOverdue
                                  ? Icons.warning
                                  : (t.hasAlarm
                                      ? Icons.alarm
                                      : Icons.assignment_return),
                              color: isOverdue
                                  ? Colors.red
                                  : (t.hasAlarm
                                      ? Colors.deepOrange
                                      : Colors.teal)),
                          title: Row(
                            children: [
                              Expanded(
                                  child: Text(
                                      '${t.itemName} (${_fmtQty(t.qty)} ${t.uom})$srTxt',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13))),
                              if (isOverdue)
                                Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(4)),
                                    child: const Text('OVERDUE',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold))),
                            ],
                          ),
                          subtitle: Text(
                              'JP: ${t.jpName} | Return Due: ${_formatSheetDate(t.returnDueDate)}\nIssued: ${_formatSheetDate(t.date)} ${t.hasAlarm ? "| Alarm Active" : "| Alarm Off"}'),
                          trailing: Wrap(
                            spacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              IconButton(
                                tooltip: 'Update Return Date / Alarm',
                                icon: const Icon(Icons.alarm_add,
                                    size: 18, color: Colors.deepOrange),
                                onPressed: () => _openUpdateReturnAlarmDialog(
                                    t, () => setState(() {})),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: isOverdue
                                        ? Colors.red
                                        : Colors.teal),
                                onPressed: () => _markItemReturned(
                                    t, () => setState(() {})),
                                child: const Text('Return',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 11)),
                              ),
                              IconButton(
                                tooltip: 'Edit',
                                icon: const Icon(Icons.edit,
                                    size: 16, color: Colors.blue),
                                onPressed: () => _editStoreTransaction(
                                    t, () => setState(() {})),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(Icons.delete,
                                    size: 16, color: Colors.red),
                                onPressed: () => _deleteStoreTransaction(
                                    t, () => setState(() {})),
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

  // ===================================================================
  // STORE ITEMS (SEARCH + CATALOG + STOCK BALANCE + ITEM-TO-JP DETAIL)
  // ===================================================================

  Widget _buildStoreItemsScreen() {
    final String q = _storeSearchCtrl.text.trim().toLowerCase();
    final filteredCat = catalog.where((item) {
      if (q.isEmpty) return true;
      return item.name.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.uom.toLowerCase().contains(q);
    }).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Column(
          children: [
            const TabBar(
              labelColor: Color(0xFF0B2545),
              indicatorColor: Color(0xFFF25F22),
              tabs: [
                Tab(text: 'Catalog'),
                Tab(text: 'Stock Balance'),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
              child: TextField(
                controller: _storeSearchCtrl,
                focusNode: _storeSearchFocus,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search, size: 18),
                  hintText:
                      'Search Store Item by Name, Category, or Unit... [Ctrl+F]',
                  suffixIcon: q.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _storeSearchCtrl.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildCatalogScreen(filteredCat),
                  _buildStockBalanceScreen(filteredCat),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCatalogScreen(List<CatalogItem> itemsList) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0B2545),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add Item',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            _shortcutBadge('Ctrl+N', light: true),
          ],
        ),
        onPressed: () => _openCatalogItemDialog(),
      ),
      body: itemsList.isEmpty
          ? const Center(child: Text('No Catalog Items Found.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 80),
              itemCount: itemsList.length,
              itemBuilder: (ctx, idx) {
                final item = itemsList[idx];
                final stock = _getItemCurrentStock(item.id);
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: _cardTouchStyle(item.id),
                  child: ListTile(
                    onTap: () {
                      _toggleTouch(item.id);
                      _openItemDistributionScreen(item);
                    },
                    title: Text(item.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text(
                        '${item.category} | Stock: ${_fmtQty(stock)} ${item.uom} (Tap to view JP distribution)'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            tooltip: 'View JP Distribution',
                            icon: const Icon(Icons.groups,
                                size: 18, color: Colors.teal),
                            onPressed: () => _openItemDistributionScreen(item)),
                        IconButton(
                            tooltip: 'Edit Item',
                            icon: const Icon(Icons.edit,
                                size: 18, color: Colors.blue),
                            onPressed: () =>
                                _openCatalogItemDialog(existingItem: item)),
                        IconButton(
                            tooltip: 'Delete Item',
                            icon: const Icon(Icons.delete,
                                size: 18, color: Colors.red),
                            onPressed: () => _deleteCatalogItem(item)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildStockBalanceScreen(List<CatalogItem> itemsList) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Physical Stock (${itemsList.length} items)',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Row(children: [
                ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green.shade700,
                        foregroundColor: Colors.white),
                    icon: const Icon(Icons.table_chart, size: 14),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Excel', style: TextStyle(fontSize: 11)),
                        _shortcutBadge('Ctrl+E', light: true),
                      ],
                    ),
                    onPressed: () => _exportStockDoc(isPdf: false)),
                const SizedBox(width: 6),
                ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white),
                    icon: const Icon(Icons.picture_as_pdf, size: 14),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('PDF', style: TextStyle(fontSize: 11)),
                        _shortcutBadge('Ctrl+P', light: true),
                      ],
                    ),
                    onPressed: () => _exportStockDoc(isPdf: true)),
              ]),
            ],
          ),
        ),
        Expanded(
          child: itemsList.isEmpty
              ? const Center(child: Text('No Items Found in Stock.'))
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 30),
                  itemCount: itemsList.length,
                  itemBuilder: (ctx, idx) {
                    final item = itemsList[idx];
                    final stock = _getItemCurrentStock(item.id);
                    return Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: _cardTouchStyle(item.id),
                      child: ListTile(
                        onTap: () {
                          _toggleTouch(item.id);
                          _openItemDistributionScreen(item);
                        },
                        title: Text(item.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text(
                            '${item.category} | Balance: ${_fmtQty(stock)} ${item.uom} (Tap to view JP usage)'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${_fmtQty(stock)} ${item.uom}',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: stock > 0
                                        ? Colors.green
                                        : Colors.red)),
                            IconButton(
                                icon: const Icon(Icons.groups,
                                    size: 18, color: Color(0xFF0B2545)),
                                tooltip: 'Who Received This Item (JPs)',
                                onPressed: () =>
                                    _openItemDistributionScreen(item)),
                            IconButton(
                                icon: const Icon(Icons.tune,
                                    size: 18, color: Colors.teal),
                                tooltip: 'Adjust Stock',
                                onPressed: () => _openStockAdjustDialog(item)),
                            IconButton(
                                icon: const Icon(Icons.edit,
                                    size: 18, color: Colors.blue),
                                tooltip: 'Edit Item',
                                onPressed: () =>
                                    _openCatalogItemDialog(existingItem: item)),
                            IconButton(
                                icon: const Icon(Icons.delete,
                                    size: 18, color: Colors.red),
                                tooltip: 'Delete Item',
                                onPressed: () => _deleteCatalogItem(item)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // POINT #13: OPEN ITEM TO SEE JP-WISE DISTRIBUTION & FULL HISTORY
  void _openItemDistributionScreen(CatalogItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (ctx, setItemState) {
            final itemTxs = transactions
                .where((t) =>
                    t.itemId == item.id ||
                    t.itemName.toLowerCase() == item.name.toLowerCase())
                .toList()
              ..sort((a, b) => b.date.compareTo(a.date));

            final double curStock = _getItemCurrentStock(item.id);
            final double totalReceived = itemTxs
                .where((t) => t.type == 'RECEIVE' || (t.type == 'ADJUST' && t.qty > 0))
                .fold(0.0, (sum, t) => sum + t.qty);
            final double totalIssued = itemTxs
                .where((t) => t.type == 'ISSUE')
                .fold(0.0, (sum, t) => sum + t.qty);

            // Group issues by JP
            final Map<String, List<StoreTx>> byJp = {};
            for (var t in itemTxs.where((x) => x.type == 'ISSUE')) {
              final jpKey = t.jpName.isEmpty ? 'General / Unassigned' : t.jpName;
              byJp.putIfAbsent(jpKey, () => []).add(t);
            }
            final sortedJpKeys = byJp.keys.toList()
              ..sort((a, b) {
                final sumA =
                    byJp[a]!.fold(0.0, (s, x) => s + x.qty);
                final sumB =
                    byJp[b]!.fold(0.0, (s, x) => s + x.qty);
                return sumB.compareTo(sumA);
              });

            return Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B2545),
                foregroundColor: Colors.white,
                title: Text(item.name,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                actions: [
                  IconButton(
                    tooltip: 'Export JP Distribution (Excel)',
                    icon:
                        const Icon(Icons.table_chart, color: Colors.greenAccent),
                    onPressed: () async {
                      final nowStr =
                          DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
                      final rows = <List<String>>[];
                      int sr = 1;
                      for (var jk in sortedJpKeys) {
                        final jTxs = byJp[jk]!;
                        final double tot =
                            jTxs.fold(0.0, (s, x) => s + x.qty);
                        final int pendRet = jTxs
                            .where((x) => x.isReturnable && !x.isReturned)
                            .length;
                        rows.add([
                          '${sr++}',
                          _formatSheetDate(jTxs.first.date),
                          jk,
                          '${_fmtQty(tot)} ${item.uom}',
                          '${jTxs.length} Times',
                          pendRet > 0 ? '$pendRet Pending Return' : 'Cleared',
                        ]);
                      }
                      await _exportRowsToExcelAndSave(
                        fileName:
                            'Item_${item.name.replaceAll(RegExp(r'[^\w\-]'), '_')}_$nowStr.xlsx',
                        sheetTitle:
                            'SAARI GENERAL STORE - ITEM DISTRIBUTION: ${item.name}',
                        subtitle:
                            'Current Stock: ${_fmtQty(curStock)} ${item.uom} | Total Issued: ${_fmtQty(totalIssued)} ${item.uom}',
                        headers: [
                          'Sr. No.',
                          'Last Issue Date',
                          'JP Name',
                          'Total Issued Qty',
                          'Frequency',
                          'Status'
                        ],
                        rows: rows,
                      );
                    },
                  ),
                  IconButton(
                    tooltip: 'Export JP Distribution (PDF)',
                    icon: const Icon(Icons.picture_as_pdf,
                        color: Colors.redAccent),
                    onPressed: () async {
                      final nowStr =
                          DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
                      final rows = <List<String>>[];
                      int sr = 1;
                      for (var jk in sortedJpKeys) {
                        final jTxs = byJp[jk]!;
                        final double tot =
                            jTxs.fold(0.0, (s, x) => s + x.qty);
                        final int pendRet = jTxs
                            .where((x) => x.isReturnable && !x.isReturned)
                            .length;
                        rows.add([
                          '${sr++}',
                          _formatSheetDate(jTxs.first.date),
                          jk,
                          '${_fmtQty(tot)} ${item.uom}',
                          '${jTxs.length} Times',
                          pendRet > 0 ? '$pendRet Pending Return' : 'Cleared',
                        ]);
                      }
                      await _exportRowsToPdfAndSave(
                        fileName:
                            'Item_${item.name.replaceAll(RegExp(r'[^\w\-]'), '_')}_$nowStr.pdf',
                        sheetTitle:
                            'SAARI GENERAL STORE - ITEM DISTRIBUTION: ${item.name}',
                        subtitle:
                            'Current Stock: ${_fmtQty(curStock)} ${item.uom} | Total Issued: ${_fmtQty(totalIssued)} ${item.uom}',
                        headers: [
                          'Sr. No.',
                          'Last Issue Date',
                          'JP Name',
                          'Total Issued Qty',
                          'Frequency',
                          'Status'
                        ],
                        rows: rows,
                      );
                    },
                  ),
                ],
              ),
              body: ListView(
                padding: const EdgeInsets.all(10),
                children: [
                  Card(
                    color: const Color(0xFF0B2545),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(children: [
                            const Text('Current Stock',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 11)),
                            Text('${_fmtQty(curStock)} ${item.uom}',
                                style: const TextStyle(
                                    color: Colors.greenAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                          ]),
                          Column(children: [
                            const Text('Total Received',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 11)),
                            Text('${_fmtQty(totalReceived)} ${item.uom}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                          ]),
                          Column(children: [
                            const Text('Total Issued',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 11)),
                            Text('${_fmtQty(totalIssued)} ${item.uom}',
                                style: const TextStyle(
                                    color: Colors.orangeAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15)),
                          ]),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Issued to JPs (${sortedJpKeys.length} JPs):',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF0B2545)),
                  ),
                  const SizedBox(height: 6),
                  if (sortedJpKeys.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: Text('This item has not been issued to any JP yet.'),
                      ),
                    )
                  else
                    ...sortedJpKeys.map((jpName) {
                      final jList = byJp[jpName]!;
                      final double totalToJp =
                          jList.fold(0.0, (s, x) => s + x.qty);
                      final int pendRet = jList
                          .where((x) => x.isReturnable && !x.isReturned)
                          .length;
                      return Card(
                        child: ExpansionTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFF25F22),
                            child: Icon(Icons.engineering,
                                color: Colors.white, size: 18),
                          ),
                          title: Text(jpName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text(
                            'Total Issued: ${_fmtQty(totalToJp)} ${item.uom} (${jList.length} times)${pendRet > 0 ? " | $pendRet Pending Return" : ""}',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: pendRet > 0
                                    ? Colors.red
                                    : const Color(0xFF0B2545)),
                          ),
                          children: jList.map((t) {
                            return ListTile(
                              dense: true,
                              title: Text(
                                  'Date: ${_formatSheetDate(t.date)}  •  Qty: ${_fmtQty(t.qty)} ${t.uom}${t.serialNo.isNotEmpty ? " | Sr: ${t.serialNo}" : ""}'),
                              subtitle: Text(
                                  '${t.remarks.isNotEmpty ? "${t.remarks} | " : ""}${t.isReturnable ? (t.isReturned ? "Returned" : "Due: ${_formatSheetDate(t.returnDueDate)}") : "Consumed"}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        size: 16, color: Colors.blue),
                                    onPressed: () => _editStoreTransaction(
                                        t, () => setItemState(() {})),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        size: 16, color: Colors.red),
                                    onPressed: () => _deleteStoreTransaction(
                                        t, () => setItemState(() {})),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      );
                    }),
                  const SizedBox(height: 12),
                  const Text(
                    'All Store Movements (Receive / Issue / Return / Adjust):',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF0B2545)),
                  ),
                  const SizedBox(height: 4),
                  ...itemTxs.map((t) => Card(
                        child: ListTile(
                          dense: true,
                          leading: Icon(
                            t.type == 'RECEIVE'
                                ? Icons.arrow_downward
                                : (t.type == 'RETURN'
                                    ? Icons.assignment_return
                                    : Icons.arrow_upward),
                            color: t.type == 'RECEIVE'
                                ? Colors.green
                                : (t.type == 'RETURN'
                                    ? Colors.teal
                                    : Colors.orange),
                          ),
                          title: Text(
                              '${t.type}: ${_fmtQty(t.qty)} ${t.uom} on ${_formatSheetDate(t.date)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 12)),
                          subtitle: Text(
                              '${t.jpName.isNotEmpty ? "JP: ${t.jpName} | " : ""}${t.sourceOrPerson.isNotEmpty ? "Store: ${t.sourceOrPerson} | " : ""}${t.remarks}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                  icon: const Icon(Icons.edit,
                                      size: 16, color: Colors.blue),
                                  onPressed: () => _editStoreTransaction(
                                      t, () => setItemState(() {}))),
                              IconButton(
                                  icon: const Icon(Icons.delete,
                                      size: 16, color: Colors.red),
                                  onPressed: () => _deleteStoreTransaction(
                                      t, () => setItemState(() {}))),
                            ],
                          ),
                        ),
                      )),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _openCatalogItemDialog({CatalogItem? existingItem}) async {
    final bool isEdit = existingItem != null;
    if (isEdit && !await _authenticateAction('Edit Catalog Item')) return;
    final nameCtrl =
        TextEditingController(text: isEdit ? existingItem.name : '');
    final openingStockCtrl = TextEditingController(text: '0');
    String cat = isEdit ? existingItem.category : commonCategories.first;
    String uom = isEdit ? existingItem.uom : 'Pcs';
    bool ret = isEdit ? existingItem.isReturnableDefault : false;

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text(isEdit ? 'Edit Item' : 'New Catalog Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: nameCtrl,
                    autofocus: true,
                    decoration:
                        const InputDecoration(labelText: 'Item Name *')),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                    value: commonCategories.contains(cat)
                        ? cat
                        : commonCategories.first,
                    items: commonCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setDState(() => cat = v!)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                    value: commonUoms.contains(uom) ? uom : commonUoms.first,
                    items: commonUoms
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) => setDState(() => uom = v!)),
                if (!isEdit) ...[
                  const SizedBox(height: 6),
                  TextField(
                      controller: openingStockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Opening Stock (Initial Qty)')),
                ],
                CheckboxListTile(
                    title: const Text('Returnable Default',
                        style: TextStyle(fontSize: 12)),
                    value: ret,
                    onChanged: (v) => setDState(() => ret = v ?? false)),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel [Esc]')),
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
                    final newId = const Uuid().v4();
                    catalog.add(CatalogItem(
                        id: newId,
                        name: n,
                        category: cat,
                        uom: uom,
                        isReturnableDefault: ret,
                        updatedAt: DateTime.now().toIso8601String()));
                    double initStock =
                        double.tryParse(openingStockCtrl.text.trim()) ?? 0;
                    if (initStock > 0) {
                      transactions.add(StoreTx(
                        id: const Uuid().v4(),
                        type: 'RECEIVE',
                        itemId: newId,
                        itemName: n,
                        category: cat,
                        uom: uom,
                        qty: initStock,
                        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                        remarks: 'Opening Stock',
                        updatedAt: DateTime.now().toIso8601String(),
                      ));
                    }
                  }
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
              },
              child: const Text('Save [Enter]'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteCatalogItem(CatalogItem item) async {
    if (!await _authenticateAction('Delete Item')) return;
    setState(() {
      catalog.removeWhere((i) => i.id == item.id);
      deletedItemIds.add(item.id);
      recycleBin.insert(
          0,
          TrashItem(
              id: item.id,
              type: 'ITEM',
              title: item.name,
              subtitle: 'Category: ${item.category} | UOM: ${item.uom}',
              deletedAt: DateTime.now().toIso8601String(),
              rawData: item.toMap()));
    });
    _saveData();
    _syncWithCloud(silent: true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item moved to Recycle Bin!')));
    }
  }

  void _openStockAdjustDialog(CatalogItem item) async {
    if (!await _authenticateAction('Adjust Stock')) return;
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
              Text('Current Balance: ${_fmtQty(curStock)} ${item.uom}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Row(children: [
                ChoiceChip(
                    label: const Text('+ Add'),
                    selected: isAdd,
                    onSelected: (_) => setDState(() => isAdd = true)),
                const SizedBox(width: 8),
                ChoiceChip(
                    label: const Text('- Deduct'),
                    selected: !isAdd,
                    onSelected: (_) => setDState(() => isAdd = false)),
              ]),
              TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(labelText: 'Qty (${item.uom})')),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel [Esc]')),
            ElevatedButton(
              onPressed: () {
                double q = double.tryParse(qtyCtrl.text) ?? 0;
                if (q <= 0) return;
                setState(() {
                  transactions.add(StoreTx(
                      id: const Uuid().v4(),
                      type: 'ADJUST',
                      itemId: item.id,
                      itemName: item.name,
                      category: item.category,
                      uom: item.uom,
                      qty: isAdd ? q : -q,
                      date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                      remarks: 'Manual Adjust',
                      updatedAt: DateTime.now().toIso8601String()));
                });
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
              },
              child: const Text('Save [Enter]'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportStockDoc({required bool isPdf}) async {
    final nowStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final headers = [
      'Sr. No.',
      'Date',
      'Item Name',
      'Category',
      'Current Stock',
      'Unit',
      'Status',
    ];
    final List<List<String>> rows = [];
    for (int i = 0; i < catalog.length; i++) {
      final item = catalog[i];
      final stock = _getItemCurrentStock(item.id);
      rows.add([
        '${i + 1}',
        DateFormat('dd-MMM-yyyy').format(DateTime.now()),
        item.name.toUpperCase(),
        item.category,
        _fmtQty(stock),
        item.uom.toUpperCase(),
        stock > 0 ? 'IN STOCK' : 'OUT OF STOCK',
      ]);
    }
    if (isPdf) {
      await _exportRowsToPdfAndSave(
        fileName: 'Stock_Balance_$nowStr.pdf',
        sheetTitle: 'SAARI GENERAL STORE - PHYSICAL STOCK BALANCE',
        subtitle:
            'Total Items: ${catalog.length} | Generated: ${DateFormat('dd-MMM-yyyy').format(DateTime.now())}',
        headers: headers,
        rows: rows,
      );
    } else {
      await _exportRowsToExcelAndSave(
        fileName: 'Stock_Balance_$nowStr.xlsx',
        sheetTitle: 'SAARI GENERAL STORE - PHYSICAL STOCK BALANCE',
        subtitle:
            'Total Items: ${catalog.length} | Generated: ${DateFormat('dd-MMM-yyyy').format(DateTime.now())}',
        headers: headers,
        rows: rows,
      );
    }
  }

  // ===================================================================
  // RECYCLE BIN, DASHBOARD, SETTINGS & MAIN BUILD WITH KEYBOARD SHORTCUTS
  // ===================================================================

  void _openRecycleBinScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (ctx, setTrashState) => Scaffold(
            appBar: AppBar(
                title: const Text('Recycle Bin (Restore / Delete Forever)'),
                backgroundColor: const Color(0xFF0B2545),
                foregroundColor: Colors.white),
            body: recycleBin.isEmpty
                ? const Center(child: Text('Recycle Bin is Empty.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: recycleBin.length,
                    itemBuilder: (ctx, idx) {
                      final item = recycleBin[idx];
                      return Card(
                        child: ListTile(
                          title: Text(item.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                              '${item.subtitle}\nDeleted: ${_formatSheetDate(item.deletedAt)}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green),
                                onPressed: () {
                                  setState(() {
                                    recycleBin
                                        .removeWhere((t) => t.id == item.id);
                                    if (item.type == 'ITEM') {
                                      deletedItemIds.remove(item.id);
                                      final restored =
                                          CatalogItem.fromMap(item.rawData);
                                      restored.updatedAt =
                                          DateTime.now().toIso8601String();
                                      catalog.removeWhere(
                                          (x) => x.id == restored.id);
                                      catalog.add(restored);
                                    }
                                    if (item.type == 'JP') {
                                      deletedJpIds.remove(item.id);
                                      final restored =
                                          JpProfile.fromMap(item.rawData);
                                      restored.updatedAt =
                                          DateTime.now().toIso8601String();
                                      jpList.removeWhere(
                                          (x) => x.id == restored.id);
                                      jpList.add(restored);
                                    }
                                    if (item.type == 'REQUISITION') {
                                      deletedReqIds.remove(item.id);
                                      final restored =
                                          MaterialRequisition.fromMap(
                                              item.rawData);
                                      restored.updatedAt =
                                          DateTime.now().toIso8601String();
                                      requisitions.removeWhere(
                                          (x) => x.id == restored.id);
                                      requisitions.add(restored);
                                    }
                                    if (item.type == 'TX') {
                                      deletedTxIds.remove(item.id);
                                      final restored =
                                          StoreTx.fromMap(item.rawData);
                                      restored.updatedAt =
                                          DateTime.now().toIso8601String();
                                      transactions.removeWhere(
                                          (x) => x.id == restored.id);
                                      transactions.add(restored);
                                    }
                                    if (item.type == 'SENT_TOOL') {
                                      deletedSentToolIds.remove(item.id);
                                      final restored =
                                          SentToolRecord.fromMap(item.rawData);
                                      restored.updatedAt =
                                          DateTime.now().toIso8601String();
                                      sentTools.removeWhere(
                                          (x) => x.id == restored.id);
                                      sentTools.add(restored);
                                    }
                                  });
                                  _saveData();
                                  _syncWithCloud(silent: true);
                                  setTrashState(() {});
                                },
                                child: const Text('Restore',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 11)),
                              ),
                              IconButton(
                                tooltip: 'Delete Permanently',
                                icon: const Icon(Icons.delete_forever,
                                    color: Colors.red),
                                onPressed: () {
                                  setState(() {
                                    recycleBin
                                        .removeWhere((t) => t.id == item.id);
                                    permanentlyDeletedIds.add(item.id);
                                  });
                                  _saveData();
                                  _syncWithCloud(silent: true);
                                  setTrashState(() {});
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

  Widget _buildDashboardScreen() {
    final now = DateTime.now();
    final overdueReturns = transactions
        .where((t) =>
            t.isReturnable &&
            !t.isReturned &&
            t.type == 'ISSUE' &&
            (DateTime.tryParse(t.returnDueDate)?.isBefore(now) ?? false))
        .toList();
    final pendingList = _collectPendingItems();
    final over10Reqs =
        pendingList.where((p) => (p['days'] as int) > 10).toList();
    final int outTools =
        sentTools.where((s) => s.status != 'Returned').length;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (overdueReturns.isNotEmpty)
          Card(
            color: Colors.red.shade50,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: Colors.red, width: 1.5)),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                            '${overdueReturns.length} OVERDUE RETURNABLE ITEMS!',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                                fontSize: 12)),
                        TextButton(
                          onPressed: () => _navigateToTab(4),
                          child: const Text('View / Extend [F5]'),
                        ),
                      ],
                    ),
                    ...overdueReturns.take(3).map((t) => Text(
                        '• ${t.itemName} (${_fmtQty(t.qty)} ${t.uom})${t.serialNo.isNotEmpty ? " [Sr: ${t.serialNo}]" : ""} to ${t.jpName} - Due: ${_formatSheetDate(t.returnDueDate)}',
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold))),
                  ]),
            ),
          ),
        if (over10Reqs.isNotEmpty)
          Card(
            color: Colors.orange.shade50,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.orange.shade700, width: 1.3)),
            child: ListTile(
              leading:
                  Icon(Icons.hourglass_bottom, color: Colors.orange.shade800),
              title: Text(
                  '${over10Reqs.length} Requested Items Pending Over 10 Days',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.orange.shade900)),
              subtitle: const Text(
                  'Tap to open Pending / Not Received Items page'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () => _navigateToTab(2),
            ),
          ),
        Card(
          color: const Color(0xFF0B2545),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 18,
              runSpacing: 10,
              children: [
                Text('Catalog Items: ${catalog.length}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                Text('Active JPs: ${jpList.length}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                Text('Pending Req Items: ${pendingList.length}',
                    style: const TextStyle(
                        color: Colors.orangeAccent,
                        fontWeight: FontWeight.bold)),
                Text('Tools Sent Out: $outTools',
                    style: const TextStyle(
                        color: Colors.lightBlueAccent,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text('Recent Store Transactions',
            style: TextStyle(fontWeight: FontWeight.bold)),
        ...transactions.reversed.take(8).map((t) => Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: _cardTouchStyle(t.id),
              child: ListTile(
                onTap: () => _toggleTouch(t.id),
                leading: Icon(
                    t.type == 'RECEIVE'
                        ? Icons.arrow_downward
                        : (t.type == 'RETURN'
                            ? Icons.assignment_return
                            : Icons.arrow_upward),
                    color: t.type == 'RECEIVE'
                        ? Colors.green
                        : (t.type == 'RETURN' ? Colors.teal : Colors.orange)),
                title: Text(
                    '${t.itemName} - ${_fmtQty(t.qty)} ${t.uom}${t.serialNo.isNotEmpty ? " (Sr: ${t.serialNo})" : ""}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12)),
                subtitle: Text(
                    'Date: ${_formatSheetDate(t.date)} | ${t.type == "ISSUE" ? "JP: ${t.jpName}" : "Store"}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Edit',
                      icon:
                          const Icon(Icons.edit, size: 16, color: Colors.blue),
                      onPressed: () =>
                          _editStoreTransaction(t, () => setState(() {})),
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon:
                          const Icon(Icons.delete, size: 16, color: Colors.red),
                      onPressed: () =>
                          _deleteStoreTransaction(t, () => setState(() {})),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  void _openChangePinDialog() {
    final oCtrl = TextEditingController(), nCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change Master PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: oCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Current PIN')),
            const SizedBox(height: 6),
            TextField(
                controller: nCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'New PIN')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel [Esc]')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0B2545)),
            onPressed: () {
              if (oCtrl.text.trim() == _securityPin.trim() &&
                  nCtrl.text.trim().isNotEmpty) {
                setState(() => _securityPin = nCtrl.text.trim());
                _saveData();
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Master PIN Changed!')));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Incorrect Current PIN!')));
              }
            },
            child: const Text('Save PIN [Enter]',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsScreen() {
    final urlCtrl = TextEditingController(text: _firebaseUrl);
    final keyCtrl = TextEditingController(text: _cloudStoreId);
    final List<List<String>> shortcutsGuide = const [
      ['F1  or  Ctrl + 1', 'Open Dashboard'],
      ['F2  or  Ctrl + 2', 'Open Requisitions & Sent Tools'],
      ['F3  or  Ctrl + 3', 'Open Pending / Not Received Items'],
      ['F4  or  Ctrl + 4', 'Open JP Profiles'],
      ['F5  or  Ctrl + 5', 'Open Returns & Alarms'],
      ['F6  or  Ctrl + 6', 'Open Store Items (Catalog & Stock)'],
      ['F7  or  Ctrl + 7', 'Open Settings (PIN Required)'],
      ['Ctrl + N', 'Create New (Requisition / JP / Catalog Item)'],
      ['Ctrl + F', 'Jump to Search Box on Current Page'],
      ['Ctrl + E', 'Export Excel (.xlsx) on Current Page'],
      ['Ctrl + P', 'Export PDF (.pdf) on Current Page'],
      ['Ctrl + S', 'Sync Data with Cloud Firebase'],
      ['Ctrl + R', 'Open Recycle Bin'],
      ['Tab  /  Shift + Tab', 'Move Focus Between Buttons & Fields'],
      ['Enter', 'Submit / Confirm Dialogs & PIN'],
      ['Esc', 'Close / Cancel Open Popup Dialog'],
    ];

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Settings & Cloud Database',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            IconButton(
                tooltip: 'Lock Settings',
                icon: const Icon(Icons.lock, color: Colors.red),
                onPressed: () => setState(() {
                      _isSettingsUnlocked = false;
                      _navIndex = 0;
                    })),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
            controller: urlCtrl,
            decoration: const InputDecoration(labelText: 'Firebase URL')),
        const SizedBox(height: 6),
        TextField(
            controller: keyCtrl,
            decoration: const InputDecoration(labelText: 'Branch Key')),
        const SizedBox(height: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0B2545)),
          onPressed: () {
            setState(() {
              _firebaseUrl = urlCtrl.text.trim();
              _cloudStoreId = keyCtrl.text.trim();
            });
            _saveData();
            _startAutoSync();
            _syncWithCloud(silent: false);
          },
          child: const Text('Save Firebase Settings',
              style: TextStyle(color: Colors.white)),
        ),
        const Divider(height: 24),
        ListTile(
          title: const Text('Master PIN Security',
              style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('Current PIN: $_securityPin'),
          trailing: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0B2545)),
            onPressed: _openChangePinDialog,
            child: const Text('Change PIN',
                style: TextStyle(color: Colors.white)),
          ),
        ),
        const Divider(height: 24),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Color(0xFF0B2545), width: 1.2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.keyboard, color: Color(0xFFF25F22)),
                    SizedBox(width: 8),
                    Text(
                      'PC Keyboard Shortcuts Guide',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0B2545)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...shortcutsGuide.map((row) => Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: const BoxDecoration(
                          border: Border(
                              bottom: BorderSide(
                                  color: Colors.black12, width: 0.5))),
                      child: Row(
                        children: [
                          Container(
                            width: 145,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0B2545).withOpacity(0.08),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.black26),
                            ),
                            child: Text(row[0],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 11)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(row[1],
                                  style: const TextStyle(fontSize: 12))),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isWide = MediaQuery.of(context).size.width > 720;
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.f1): () =>
            _handleKeyboardAction('NAV_0'),
        const SingleActivator(LogicalKeyboardKey.f2): () =>
            _handleKeyboardAction('NAV_1'),
        const SingleActivator(LogicalKeyboardKey.f3): () =>
            _handleKeyboardAction('NAV_2'),
        const SingleActivator(LogicalKeyboardKey.f4): () =>
            _handleKeyboardAction('NAV_3'),
        const SingleActivator(LogicalKeyboardKey.f5): () =>
            _handleKeyboardAction('NAV_4'),
        const SingleActivator(LogicalKeyboardKey.f6): () =>
            _handleKeyboardAction('NAV_5'),
        const SingleActivator(LogicalKeyboardKey.f7): () =>
            _handleKeyboardAction('NAV_6'),
        const SingleActivator(LogicalKeyboardKey.digit1, control: true): () =>
            _handleKeyboardAction('NAV_0'),
        const SingleActivator(LogicalKeyboardKey.digit2, control: true): () =>
            _handleKeyboardAction('NAV_1'),
        const SingleActivator(LogicalKeyboardKey.digit3, control: true): () =>
            _handleKeyboardAction('NAV_2'),
        const SingleActivator(LogicalKeyboardKey.digit4, control: true): () =>
            _handleKeyboardAction('NAV_3'),
        const SingleActivator(LogicalKeyboardKey.digit5, control: true): () =>
            _handleKeyboardAction('NAV_4'),
        const SingleActivator(LogicalKeyboardKey.digit6, control: true): () =>
            _handleKeyboardAction('NAV_5'),
        const SingleActivator(LogicalKeyboardKey.digit7, control: true): () =>
            _handleKeyboardAction('NAV_6'),
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
            _handleKeyboardAction('NEW'),
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
            _handleKeyboardAction('SEARCH'),
        const SingleActivator(LogicalKeyboardKey.keyE, control: true): () =>
            _handleKeyboardAction('EXPORT_EXCEL'),
        const SingleActivator(LogicalKeyboardKey.keyP, control: true): () =>
            _handleKeyboardAction('EXPORT_PDF'),
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): () =>
            _handleKeyboardAction('SYNC'),
        const SingleActivator(LogicalKeyboardKey.keyR, control: true): () =>
            _handleKeyboardAction('RECYCLE'),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF0B2545),
            foregroundColor: Colors.white,
            title: Row(
              children: [
                const Text('SAARI STORE',
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _firebaseUrl.isNotEmpty
                        ? Colors.green.withOpacity(0.2)
                        : Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: _firebaseUrl.isNotEmpty
                            ? Colors.greenAccent
                            : Colors.redAccent,
                        width: 0.8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                          radius: 3,
                          backgroundColor: _firebaseUrl.isNotEmpty
                              ? Colors.greenAccent
                              : Colors.redAccent),
                      const SizedBox(width: 4),
                      Text(
                          _firebaseUrl.isNotEmpty
                              ? 'Auto Live ($_lastSyncStatus)'
                              : 'Offline',
                          style: const TextStyle(
                              fontSize: 9, color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                  icon: const Icon(Icons.restore_from_trash),
                  tooltip: 'Recycle Bin [Ctrl+R]',
                  onPressed: _openRecycleBinScreen),
              IconButton(
                  icon: const Icon(Icons.cloud_sync),
                  tooltip: 'Sync Cloud [Ctrl+S]',
                  onPressed: () => _syncWithCloud(silent: false)),
            ],
          ),
          body: _buildCurrentScreen(),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _navIndex,
            onDestinationSelected: _navigateToTab,
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.dashboard),
                  tooltip: 'Dashboard [F1 / Ctrl+1]',
                  label: isWide ? 'Dashboard [F1]' : 'Home'),
              NavigationDestination(
                  icon: const Icon(Icons.post_add),
                  tooltip: 'Requisitions [F2 / Ctrl+2]',
                  label: isWide ? 'Requisitions [F2]' : 'Reqs'),
              NavigationDestination(
                  icon: const Icon(Icons.pending_actions),
                  tooltip: 'Pending / Not Received [F3 / Ctrl+3]',
                  label: isWide ? 'Pending [F3]' : 'Pending'),
              NavigationDestination(
                  icon: const Icon(Icons.groups),
                  tooltip: 'JP Profiles [F4 / Ctrl+4]',
                  label: isWide ? 'JPs [F4]' : 'JPs'),
              NavigationDestination(
                  icon: const Icon(Icons.assignment_return),
                  tooltip: 'Returns & Alarms [F5 / Ctrl+5]',
                  label: isWide ? 'Returns [F5]' : 'Returns'),
              NavigationDestination(
                  icon: const Icon(Icons.inventory_2),
                  tooltip: 'Store Items [F6 / Ctrl+6]',
                  label: isWide ? 'Store Items [F6]' : 'Store'),
              NavigationDestination(
                  icon: const Icon(Icons.settings),
                  tooltip: 'Settings & Shortcuts [F7 / Ctrl+7]',
                  label: isWide ? 'Settings [F7]' : 'Settings'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentScreen() {
    if (_navIndex == 0) return _buildDashboardScreen();
    if (_navIndex == 1) return _buildRequisitionsScreen();
    if (_navIndex == 2) return _buildPendingItemsScreen();
    if (_navIndex == 3) return _buildJpScreen();
    if (_navIndex == 4) return _buildReturnsAndAlarmsScreen();
    if (_navIndex == 5) return _buildStoreItemsScreen();
    return _buildSettingsScreen();
  }
}
```
