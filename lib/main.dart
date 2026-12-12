// =====================================================================
// PART 1 OF 5: DATA MODELS, APP SETUP & STATE DECLARATION
// =====================================================================

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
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
  CatalogItem({required this.id, required this.name, required this.category, required this.uom, this.isReturnableDefault = false, required this.updatedAt});
  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'category': category, 'uom': uom, 'isReturnableDefault': isReturnableDefault, 'updatedAt': updatedAt};
  factory CatalogItem.fromMap(Map<String, dynamic> m) => CatalogItem(id: m['id'] ?? '', name: m['name'] ?? '', category: m['category'] ?? 'General', uom: m['uom'] ?? 'Pcs', isReturnableDefault: m['isReturnableDefault'] ?? false, updatedAt: m['updatedAt'] ?? '');
}

class RequisitionLine {
  String itemId, itemName, uom;
  double prevStock, reqQty, receivedQty;
  RequisitionLine({required this.itemId, required this.itemName, required this.uom, required this.prevStock, required this.reqQty, this.receivedQty = 0.0});
  Map<String, dynamic> toMap() => {'itemId': itemId, 'itemName': itemName, 'uom': uom, 'prevStock': prevStock, 'reqQty': reqQty, 'receivedQty': receivedQty};
  factory RequisitionLine.fromMap(Map<String, dynamic> m) => RequisitionLine(itemId: m['itemId'] ?? '', itemName: m['itemName'] ?? '', uom: m['uom'] ?? 'Pcs', prevStock: (m['prevStock'] as num?)?.toDouble() ?? 0.0, reqQty: (m['reqQty'] as num?)?.toDouble() ?? 0.0, receivedQty: (m['receivedQty'] as num?)?.toDouble() ?? 0.0);
}

class MaterialRequisition {
  String id, reqNo, date, targetStore, status, remarks, updatedAt;
  List<RequisitionLine> items;
  MaterialRequisition({required this.id, required this.reqNo, required this.date, required this.targetStore, this.status = 'Sent', this.remarks = '', required this.items, required this.updatedAt});
  Map<String, dynamic> toMap() => {'id': id, 'reqNo': reqNo, 'date': date, 'targetStore': targetStore, 'status': status, 'remarks': remarks, 'items': items.map((i) => i.toMap()).toList(), 'updatedAt': updatedAt};
  factory MaterialRequisition.fromMap(Map<String, dynamic> m) => MaterialRequisition(id: m['id'] ?? '', reqNo: m['reqNo'] ?? '', date: m['date'] ?? '', targetStore: m['targetStore'] ?? '', status: m['status'] ?? 'Sent', remarks: m['remarks'] ?? '', items: (m['items'] as List? ?? []).map((i) => RequisitionLine.fromMap(i)).toList(), updatedAt: m['updatedAt'] ?? '');
}

class JpReqLine {
  String itemId, itemName, uom, itemRemarks;
  double reqQty, issuedQty;
  JpReqLine({required this.itemId, required this.itemName, required this.uom, required this.reqQty, this.issuedQty = 0.0, this.itemRemarks = ''});
  Map<String, dynamic> toMap() => {'itemId': itemId, 'itemName': itemName, 'uom': uom, 'reqQty': reqQty, 'issuedQty': issuedQty, 'itemRemarks': itemRemarks};
  factory JpReqLine.fromMap(Map<String, dynamic> m) => JpReqLine(itemId: m['itemId'] ?? '', itemName: m['itemName'] ?? '', uom: m['uom'] ?? 'Pcs', reqQty: (m['reqQty'] as num?)?.toDouble() ?? 0.0, issuedQty: (m['issuedQty'] as num?)?.toDouble() ?? 0.0, itemRemarks: m['itemRemarks'] ?? '');
}

class JpRequisition {
  String id, reqNo, jpName, requestDate, requiredByDate, status, remarks, updatedAt;
  bool isEdited;
  String lastEditedAt;
  List<JpReqLine> items;
  JpRequisition({required this.id, required this.reqNo, required this.jpName, required this.requestDate, required this.requiredByDate, this.status = 'Pending', this.remarks = '', this.isEdited = false, this.lastEditedAt = '', required this.items, required this.updatedAt});
  Map<String, dynamic> toMap() => {'id': id, 'reqNo': reqNo, 'jpName': jpName, 'requestDate': requestDate, 'requiredByDate': requiredByDate, 'status': status, 'remarks': remarks, 'isEdited': isEdited, 'lastEditedAt': lastEditedAt, 'items': items.map((i) => i.toMap()).toList(), 'updatedAt': updatedAt};
  factory JpRequisition.fromMap(Map<String, dynamic> m) => JpRequisition(id: m['id'] ?? '', reqNo: m['reqNo'] ?? '', jpName: m['jpName'] ?? '', requestDate: m['requestDate'] ?? '', requiredByDate: m['requiredByDate'] ?? '', status: m['status'] ?? 'Pending', remarks: m['remarks'] ?? '', isEdited: m['isEdited'] ?? false, lastEditedAt: m['lastEditedAt'] ?? '', items: (m['items'] as List? ?? []).map((i) => JpReqLine.fromMap(i)).toList(), updatedAt: m['updatedAt'] ?? '');
}

class StoreTx {
  String id, type, itemId, itemName, category, uom, date, jpName, sourceOrPerson, returnDueDate, remarks, requisitionId, serialNo, updatedAt;
  double qty;
  bool isReturnable, isReturned, hasAlarm;
  StoreTx({required this.id, required this.type, required this.itemId, required this.itemName, required this.category, required this.uom, required this.qty, required this.date, this.jpName = '', this.sourceOrPerson = '', this.isReturnable = false, this.returnDueDate = '', this.isReturned = false, this.hasAlarm = false, this.remarks = '', this.requisitionId = '', this.serialNo = '', required this.updatedAt});
  Map<String, dynamic> toMap() => {'id': id, 'type': type, 'itemId': itemId, 'itemName': itemName, 'category': category, 'uom': uom, 'qty': qty, 'date': date, 'jpName': jpName, 'sourceOrPerson': sourceOrPerson, 'isReturnable': isReturnable, 'returnDueDate': returnDueDate, 'isReturned': isReturned, 'hasAlarm': hasAlarm, 'remarks': remarks, 'requisitionId': requisitionId, 'serialNo': serialNo, 'updatedAt': updatedAt};
  factory StoreTx.fromMap(Map<String, dynamic> m) => StoreTx(id: m['id'] ?? '', type: m['type'] ?? 'RECEIVE', itemId: m['itemId'] ?? '', itemName: m['itemName'] ?? '', category: m['category'] ?? '', uom: m['uom'] ?? 'Pcs', qty: (m['qty'] as num?)?.toDouble() ?? 0.0, date: m['date'] ?? '', jpName: m['jpName'] ?? '', sourceOrPerson: m['sourceOrPerson'] ?? '', isReturnable: m['isReturnable'] ?? false, returnDueDate: m['returnDueDate'] ?? '', isReturned: m['isReturned'] ?? false, hasAlarm: m['hasAlarm'] ?? false, remarks: m['remarks'] ?? '', requisitionId: m['requisitionId'] ?? '', serialNo: m['serialNo'] ?? '', updatedAt: m['updatedAt'] ?? '');
}

class JpProfile {
  String id, name, location, username, password, updatedAt;
  JpProfile({required this.id, required this.name, this.location = '', this.username = '', this.password = '1234', required this.updatedAt});
  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'location': location, 'username': username, 'password': password, 'updatedAt': updatedAt};
  factory JpProfile.fromMap(Map<String, dynamic> m) => JpProfile(id: m['id'] ?? '', name: m['name'] ?? '', location: m['location'] ?? '', username: m['username'] ?? '', password: m['password'] ?? '1234', updatedAt: m['updatedAt'] ?? '');
}

class TrashItem {
  String id, type, title, subtitle, deletedAt;
  Map<String, dynamic> rawData;
  TrashItem({required this.id, required this.type, required this.title, required this.subtitle, required this.deletedAt, required this.rawData});
  Map<String, dynamic> toMap() => {'id': id, 'type': type, 'title': title, 'subtitle': subtitle, 'deletedAt': deletedAt, 'rawData': rawData};
  factory TrashItem.fromMap(Map<String, dynamic> m) => TrashItem(id: m['id'] ?? '', type: m['type'] ?? '', title: m['title'] ?? '', subtitle: m['subtitle'] ?? '', deletedAt: m['deletedAt'] ?? '', rawData: m['rawData'] ?? {});
}

class MainStoreScreen extends StatefulWidget {
  const MainStoreScreen({super.key});
  @override
  State<MainStoreScreen> createState() => _MainStoreScreenState();
}

class _MainStoreScreenState extends State<MainStoreScreen> {
  String _activeRole = 'NONE'; // 'NONE' (Gatekeeper), 'STORE', 'JP', 'MANAGEMENT'
  String _loggedJpName = '';
  int _navIndex = 0;
  Timer? _autoSyncTimer;

  List<CatalogItem> catalog = [];
  List<JpProfile> jpList = [];
  List<StoreTx> transactions = [];
  List<MaterialRequisition> requisitions = [];
  List<JpRequisition> jpRequisitions = [];
  List<TrashItem> recycleBin = [];

  List<String> deletedItemIds = [], deletedJpIds = [], deletedTxIds = [], deletedReqIds = [], deletedJpReqIds = [];
  String? touchedId;

  final List<String> commonUoms = ['Pcs', 'Mtr', 'Kg', 'Ltr', 'Box', 'Roll', 'Set', 'Pair', 'Drum', 'Can', 'Pkt', 'Bundle', 'Bag', 'Sheet'];
  final List<String> commonCategories = ['General', 'Tools & Tackles', 'Safety & PPE', 'Electrical', 'Mechanical Spares', 'Welding Consumables', 'Chemical & Paint', 'Civil Material'];

  final List<Color> dateBgPalette = const [Color(0xFFEBF5FF), Color(0xFFFEF3C7), Color(0xFFE8F5E9), Color(0xFFF3E8FF), Color(0xFFFFEDD5), Color(0xFFFCE7F3)];
  final List<Color> dateBorderPalette = const [Color(0xFF3B82F6), Color(0xFFD97706), Color(0xFF10B981), Color(0xFF8B5CF6), Color(0xFFF97316), Color(0xFFEC4899)];

  String _storePassword = '1234';
  String _managementPin = '5555';
  String _firebaseUrl = '';
  String _cloudStoreId = 'saari_general_store';
  String _lastSyncStatus = 'Not Synced';
  bool _isSyncing = false;
```

---

### PART 2 OF 5 (Part 1 ke neechay yahan se paste karein)

```dart
// =====================================================================
// PART 2 OF 5: STATE PERSISTENCE, CLOUD SYNC & LOGIN GATEWAY
// =====================================================================

  @override
  void initState() {
    super.initState();
    _loadData().then((_) {
      if (_firebaseUrl.isNotEmpty) _syncWithCloud(silent: true);
      _autoSyncTimer = Timer.periodic(const Duration(seconds: 12), (_) {
        if (_firebaseUrl.isNotEmpty && !_isSyncing) _syncWithCloud(silent: true);
      });
    });
  }

  @override
  void dispose() {
    _autoSyncTimer?.cancel();
    super.dispose();
  }

  void _toggleTouch(String id) {
    setState(() { touchedId = (touchedId == id) ? null : id; });
  }

  BoxDecoration _cardTouchStyle(String id, {Color? defaultBg, Color? defaultBorder}) {
    final isT = (touchedId == id);
    return BoxDecoration(
      color: isT ? const Color(0xFFFEF3C7) : (defaultBg ?? Colors.white),
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: isT ? const Color(0xFFF25F22) : (defaultBorder ?? Colors.black12), width: isT ? 2.2 : 1.0),
    );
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
          catalog = (data['catalog'] as List? ?? []).map((x) => CatalogItem.fromMap(x)).toList();
          jpList = (data['jpList'] as List? ?? []).map((x) => JpProfile.fromMap(x)).toList();
          transactions = (data['transactions'] as List? ?? []).map((x) => StoreTx.fromMap(x)).toList();
          requisitions = (data['requisitions'] as List? ?? []).map((x) => MaterialRequisition.fromMap(x)).toList();
          jpRequisitions = (data['jpRequisitions'] as List? ?? []).map((x) => JpRequisition.fromMap(x)).toList();
          recycleBin = (data['recycleBin'] as List? ?? []).map((x) => TrashItem.fromMap(x)).toList();
          if (data['deletedItemIds'] != null) deletedItemIds = List<String>.from(data['deletedItemIds']);
          if (data['deletedJpIds'] != null) deletedJpIds = List<String>.from(data['deletedJpIds']);
          if (data['deletedTxIds'] != null) deletedTxIds = List<String>.from(data['deletedTxIds']);
          if (data['deletedReqIds'] != null) deletedReqIds = List<String>.from(data['deletedReqIds']);
          if (data['deletedJpReqIds'] != null) deletedJpReqIds = List<String>.from(data['deletedJpReqIds']);
          if (data['storePassword'] != null) _storePassword = data['storePassword'].toString();
          if (data['managementPin'] != null) _managementPin = data['managementPin'].toString();
          if (data['firebaseUrl'] != null) _firebaseUrl = data['firebaseUrl'].toString();
          if (data['cloudStoreId'] != null) _cloudStoreId = data['cloudStoreId'].toString();
          catalog.removeWhere((i) => deletedItemIds.contains(i.id));
          jpList.removeWhere((j) => deletedJpIds.contains(j.id));
          transactions.removeWhere((t) => deletedTxIds.contains(t.id));
          requisitions.removeWhere((r) => deletedReqIds.contains(r.id));
          jpRequisitions.removeWhere((q) => deletedJpReqIds.contains(q.id));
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
        'storePassword': _storePassword,
        'managementPin': _managementPin,
        'firebaseUrl': _firebaseUrl,
        'cloudStoreId': _cloudStoreId,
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

  Future<Directory?> _promptFolderSelection() async {
    final docsDir = await getApplicationDocumentsDirectory();
    Directory? dlDir;
    try { dlDir = await getDownloadsDirectory(); } catch (_) {}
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
            if (dlDir != null) ListTile(leading: const Icon(Icons.download, color: Colors.blue), title: const Text('Downloads Folder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), subtitle: Text(dlDir.path, style: const TextStyle(fontSize: 10)), onTap: () => Navigator.pop(ctx, dlDir!.path)),
            ListTile(leading: const Icon(Icons.folder, color: Colors.amber), title: const Text('Documents Folder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), subtitle: Text(docsDir.path, style: const TextStyle(fontSize: 10)), onTap: () => Navigator.pop(ctx, docsDir.path)),
            const Divider(),
            TextField(controller: pathCtrl, style: const TextStyle(fontSize: 11), decoration: const InputDecoration(labelText: 'Custom Folder Path')),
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

  Future<void> _syncWithCloud({bool silent = false}) async {
    if (_isSyncing || _firebaseUrl.trim().isEmpty) return;
    setState(() => _isSyncing = true);
    try {
      String baseUrl = _firebaseUrl.trim();
      if (!baseUrl.startsWith('http')) baseUrl = 'https://$baseUrl';
      if (baseUrl.endsWith('/')) baseUrl = baseUrl.substring(0, baseUrl.length - 1);
      final syncUri = Uri.parse('$baseUrl/$_cloudStoreId.json');
      final res = await http.get(syncUri).timeout(const Duration(seconds: 10));

      if (res.statusCode == 200 && res.body != 'null' && res.body.isNotEmpty) {
        final remote = jsonDecode(res.body);
        if (remote is Map) {
          deletedItemIds = {...deletedItemIds, ...List<String>.from(remote['deletedItemIds'] ?? [])}.toList();
          deletedJpIds = {...deletedJpIds, ...List<String>.from(remote['deletedJpIds'] ?? [])}.toList();
          deletedTxIds = {...deletedTxIds, ...List<String>.from(remote['deletedTxIds'] ?? [])}.toList();
          deletedReqIds = {...deletedReqIds, ...List<String>.from(remote['deletedReqIds'] ?? [])}.toList();
          deletedJpReqIds = {...deletedJpReqIds, ...List<String>.from(remote['deletedJpReqIds'] ?? [])}.toList();

          final localCat = {for (var i in catalog) i.id: i}..removeWhere((id, _) => deletedItemIds.contains(id));
          for (var r in (remote['catalog'] as List? ?? [])) {
            final item = CatalogItem.fromMap(r);
            if (!deletedItemIds.contains(item.id)) localCat[item.id] = item;
          }
          final localJp = {for (var j in jpList) j.id: j}..removeWhere((id, _) => deletedJpIds.contains(id));
          for (var r in (remote['jpList'] as List? ?? [])) {
            final jp = JpProfile.fromMap(r);
            if (!deletedJpIds.contains(jp.id)) localJp[jp.id] = jp;
          }
          final localTx = {for (var t in transactions) t.id: t}..removeWhere((id, _) => deletedTxIds.contains(id));
          for (var r in (remote['transactions'] as List? ?? [])) {
            final tx = StoreTx.fromMap(r);
            if (!deletedTxIds.contains(tx.id)) localTx[tx.id] = tx;
          }
          final localReq = {for (var q in requisitions) q.id: q}..removeWhere((id, _) => deletedReqIds.contains(id));
          for (var r in (remote['requisitions'] as List? ?? [])) {
            final req = MaterialRequisition.fromMap(r);
            if (!deletedReqIds.contains(req.id)) localReq[req.id] = req;
          }

          final localJpReq = {for (var q in jpRequisitions) q.id: q}..removeWhere((id, _) => deletedJpReqIds.contains(id));
          bool hasEditedOrNew = false;
          for (var r in (remote['jpRequisitions'] as List? ?? [])) {
            final jReq = JpRequisition.fromMap(r);
            if (!deletedJpReqIds.contains(jReq.id)) {
              if (!localJpReq.containsKey(jReq.id)) {
                hasEditedOrNew = true;
              } else if (jReq.isEdited && jReq.lastEditedAt != localJpReq[jReq.id]!.lastEditedAt) {
                hasEditedOrNew = true;
              }
              localJpReq[jReq.id] = jReq;
            }
          }

          if (hasEditedOrNew && _activeRole == 'STORE') {
            SystemSound.play(SystemSoundType.alert);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(backgroundColor: Color(0xFFF25F22), content: Text('Alert: A JP Requisition has been submitted or updated!')),
            );
          }

          if (mounted) {
            setState(() {
              catalog = localCat.values.toList();
              jpList = localJp.values.toList();
              transactions = localTx.values.toList();
              requisitions = localReq.values.toList();
              jpRequisitions = localJpReq.values.toList();
            });
          }
        }
      }

      await http.put(syncUri, headers: {'Content-Type': 'application/json'}, body: jsonEncode({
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
      })).timeout(const Duration(seconds: 10));

      await _saveData();
      if (mounted) setState(() => _lastSyncStatus = 'Synced at ${DateFormat('hh:mm a').format(DateTime.now())}');
    } catch (_) {
      if (mounted) setState(() => _lastSyncStatus = 'Sync Error');
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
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
              const SizedBox(height: 32),
              _buildRoleCard(title: 'Store Keeper Admin', subtitle: 'Full store inventory, dispatch & accounts', icon: Icons.admin_panel_settings, color: Colors.blueAccent, onTap: () async {
                if (await _authenticateStoreKeeper()) setState(() { _activeRole = 'STORE'; _navIndex = 0; });
              }),
              const SizedBox(height: 12),
              _buildRoleCard(title: 'JP / Site Operator', subtitle: 'Create site requisitions & request material', icon: Icons.engineering, color: const Color(0xFFF25F22), onTap: _openJpLoginDialog),
              const SizedBox(height: 12),
              _buildRoleCard(title: 'Management Audit', subtitle: 'View requisitions vs issued material report', icon: Icons.assessment, color: Colors.teal, onTap: _openManagementLoginDialog),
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

  Future<bool> _authenticateStoreKeeper() async {
    final pinCtrl = TextEditingController();
    String err = '';
    final res = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('Store Keeper Password', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          content: TextField(
            controller: pinCtrl,
            obscureText: true,
            decoration: InputDecoration(labelText: 'Password', errorText: err.isNotEmpty ? err : null),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (pinCtrl.text.trim() == _storePassword.trim()) Navigator.pop(ctx, true);
                else setDState(() => err = 'Incorrect Password!');
              },
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
    return res ?? false;
  }

  void _openJpLoginDialog() async {
    if (_firebaseUrl.isNotEmpty) await _syncWithCloud(silent: true);
    final userCtrl = TextEditingController(), passCtrl = TextEditingController();
    String err = '';
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('JP Site Operator Login', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: userCtrl, decoration: const InputDecoration(labelText: 'Username')),
              const SizedBox(height: 8),
              TextField(controller: passCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Password', errorText: err.isNotEmpty ? err : null)),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final u = userCtrl.text.trim().toLowerCase();
                final p = passCtrl.text.trim();
                final match = jpList.where((j) => j.username.trim().toLowerCase() == u && j.password.trim() == p);
                if (match.isNotEmpty) {
                  setState(() {
                    _activeRole = 'JP';
                    _loggedJpName = match.first.name;
                    _navIndex = 0;
                  });
                  Navigator.pop(ctx);
                } else {
                  setDState(() => err = 'Invalid Username or Password!');
                }
              },
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }

  void _openManagementLoginDialog() {
    final pinCtrl = TextEditingController();
    String err = '';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('Management PIN Access', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          content: TextField(controller: pinCtrl, obscureText: true, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Management PIN', errorText: err.isNotEmpty ? err : null)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (pinCtrl.text.trim() == _managementPin.trim()) {
                  setState(() { _activeRole = 'MANAGEMENT'; _navIndex = 0; });
                  Navigator.pop(ctx);
                } else {
                  setDState(() => err = 'Incorrect Management PIN!');
                }
              },
              child: const Text('Authorize'),
            ),
          ],
        ),
      ),
    );
  }

  void _openCloudSetupDialog() {
    final urlCtrl = TextEditingController(text: _firebaseUrl);
    final keyCtrl = TextEditingController(text: _cloudStoreId);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Firebase Cloud Configuration', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'Firebase Database URL', hintText: 'https://...firebaseio.com')),
            const SizedBox(height: 8),
            TextField(controller: keyCtrl, decoration: const InputDecoration(labelText: 'Store Branch Key')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _firebaseUrl = urlCtrl.text.trim();
                _cloudStoreId = keyCtrl.text.trim();
              });
              _saveData();
              _syncWithCloud(silent: false);
              Navigator.pop(ctx);
            },
            child: const Text('Connect & Sync'),
          ),
        ],
      ),
    );
  }
```

---

### PART 3 OF 5 (Part 2 ke neechay yahan se paste karein)

```dart
// =====================================================================
// PART 3 OF 5: STORE REQUISITIONS & STORE ITEMS / STOCK BALANCE
// =====================================================================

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
                    subtitle: Text('Date: ${req.date} | Target: ${req.targetStore}\nItems: ${req.items.length} | Req: $totalReq | Rec: $totalRec', style: const TextStyle(fontSize: 11)),
                    children: [
                      const Divider(height: 1),
                      ...req.items.map((line) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(line.itemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  Text('Previous Balance: ${line.prevStock} ${line.uom}', style: const TextStyle(fontSize: 10, color: Colors.blueGrey)),
                                ])),
                                Text('Req: ${line.reqQty} ${line.uom}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Color(0xFF0B2545))),
                                const SizedBox(width: 8),
                                Text('Rec: ${line.receivedQty} ${line.uom}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: line.receivedQty >= line.reqQty ? Colors.green : Colors.orange.shade800)),
                              ],
                            ),
                          )),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Wrap(
                          spacing: 6,
                          alignment: WrapAlignment.end,
                          children: [
                            OutlinedButton.icon(icon: const Icon(Icons.table_chart, size: 14, color: Colors.green), label: const Text('Excel', style: TextStyle(fontSize: 11, color: Colors.green)), onPressed: () => _exportRequisitionDoc(req, isPdf: false)),
                            OutlinedButton.icon(icon: const Icon(Icons.picture_as_pdf, size: 14, color: Colors.red), label: const Text('PDF', style: TextStyle(fontSize: 11, color: Colors.red)), onPressed: () => _exportRequisitionDoc(req, isPdf: true)),
                            ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545)), icon: const Icon(Icons.check, size: 14, color: Colors.white), label: const Text('Receive Goods', style: TextStyle(fontSize: 11, color: Colors.white)), onPressed: () => _openRequisitionReceiveDialog(req)),
                            IconButton(icon: const Icon(Icons.edit, size: 16, color: Colors.blue), onPressed: () => _openRequisitionDialog(existingReq: req, isDesktop: isDesktop)),
                            IconButton(icon: const Icon(Icons.delete, size: 16, color: Colors.red), onPressed: () => _deleteRequisition(req)),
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

  void _openRequisitionDialog({MaterialRequisition? existingReq, required bool isDesktop}) async {
    final bool isEdit = existingReq != null;
    if (isEdit && !await _authenticateStoreKeeper()) return;

    final targetCtrl = TextEditingController(text: isEdit ? existingReq.targetStore : 'Main Central Warehouse');
    final remarksCtrl = TextEditingController(text: isEdit ? existingReq.remarks : '');
    String reqDate = isEdit ? existingReq.date : DateFormat('yyyy-MM-dd').format(DateTime.now());

    final Map<String, bool> checkedMap = {};
    final Map<String, TextEditingController> reqQtyCtrls = {};
    final Map<String, TextEditingController> prevStockCtrls = {};
    final Map<String, String> uomMap = {};

    for (var catItem in catalog) {
      checkedMap[catItem.id] = false;
      reqQtyCtrls[catItem.id] = TextEditingController(text: '1');
      prevStockCtrls[catItem.id] = TextEditingController(text: _getItemCurrentStock(catItem.id).toString());
      uomMap[catItem.id] = catItem.uom;
    }

    if (isEdit) {
      for (var line in existingReq.items) {
        checkedMap[line.itemId] = true;
        reqQtyCtrls.putIfAbsent(line.itemId, () => TextEditingController()).text = line.reqQty.toString();
        prevStockCtrls.putIfAbsent(line.itemId, () => TextEditingController()).text = line.prevStock.toString();
        uomMap[line.itemId] = line.uom;
      }
    }

    String qSearch = '';
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) {
          final displayList = catalog.where((i) => i.name.toLowerCase().contains(qSearch.toLowerCase())).toList();
          return AlertDialog(
            title: Text(isEdit ? 'Edit Central Requisition' : 'New Central Store Requisition', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            content: SizedBox(
              width: isDesktop ? 900 : 550,
              height: isDesktop ? 600 : 480,
              child: Column(
                children: [
                  TextField(controller: targetCtrl, decoration: const InputDecoration(labelText: 'Target Central Store *')),
                  const SizedBox(height: 6),
                  TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search, size: 16), hintText: 'Search items...'), onChanged: (v) => setDState(() => qSearch = v.trim())),
                  const SizedBox(height: 6),
                  Expanded(
                    child: ListView.separated(
                      itemCount: displayList.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (ctx, idx) {
                        final item = displayList[idx];
                        final isChecked = checkedMap[item.id] ?? false;
                        final reqCtrl = reqQtyCtrls[item.id]!;
                        final prevCtrl = prevStockCtrls[item.id]!;
                        final selectedUom = uomMap[item.id] ?? item.uom;

                        return Container(
                          color: isChecked ? const Color(0xFFFFF7ED) : Colors.transparent,
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Checkbox(value: isChecked, onChanged: (v) => setDState(() => checkedMap[item.id] = v ?? false)),
                                  Expanded(child: Text(item.name, style: TextStyle(fontWeight: isChecked ? FontWeight.bold : FontWeight.normal, fontSize: 12))),
                                  if (isChecked) ...[
                                    IconButton(icon: const Icon(Icons.remove_circle, size: 18, color: Colors.red), onPressed: () {
                                      double q = double.tryParse(reqCtrl.text) ?? 1;
                                      if (q > 1) { reqCtrl.text = (q - 1).toStringAsFixed(0); setDState(() {}); }
                                    }),
                                    SizedBox(width: 45, child: TextField(controller: reqCtrl, keyboardType: TextInputType.number, textAlign: TextAlign.center)),
                                    IconButton(icon: const Icon(Icons.add_circle, size: 18, color: Colors.green), onPressed: () {
                                      double q = double.tryParse(reqCtrl.text) ?? 0;
                                      reqCtrl.text = (q + 1).toStringAsFixed(0); setDState(() {});
                                    }),
                                    const SizedBox(width: 6),
                                    DropdownButton<String>(
                                      value: commonUoms.contains(selectedUom) ? selectedUom : commonUoms.first,
                                      items: commonUoms.map((u) => DropdownMenuItem(value: u, child: Text(u, style: const TextStyle(fontSize: 11)))).toList(),
                                      onChanged: (v) => setDState(() => uomMap[item.id] = v!),
                                    ),
                                  ],
                                ],
                              ),
                              if (isChecked)
                                Padding(
                                  padding: const EdgeInsets.only(left: 45, bottom: 4),
                                  child: Row(
                                    children: [
                                      const Text('Previous Store Balance: ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                      SizedBox(width: 55, child: TextField(controller: prevCtrl, keyboardType: TextInputType.number, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.blue))),
                                      const SizedBox(width: 4),
                                      Text(selectedUom, style: const TextStyle(fontSize: 10)),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  TextField(controller: remarksCtrl, decoration: const InputDecoration(labelText: 'General Remarks')),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  final List<RequisitionLine> lines = [];
                  for (var item in catalog) {
                    if (checkedMap[item.id] == true) {
                      double q = double.tryParse(reqQtyCtrls[item.id]?.text ?? '0') ?? 0;
                      double pStock = double.tryParse(prevStockCtrls[item.id]?.text ?? '0') ?? 0;
                      if (q > 0) {
                        double existingRec = isEdit ? (existingReq.items.where((x) => x.itemId == item.id).firstOrNull?.receivedQty ?? 0.0) : 0.0;
                        lines.add(RequisitionLine(itemId: item.id, itemName: item.name, uom: uomMap[item.id] ?? item.uom, prevStock: pStock, reqQty: q, receivedQty: existingRec));
                      }
                    }
                  }
                  if (lines.isEmpty) return;
                  setState(() {
                    if (isEdit) {
                      existingReq.targetStore = targetCtrl.text.trim();
                      existingReq.remarks = remarksCtrl.text.trim();
                      existingReq.items = lines;
                      existingReq.updatedAt = DateTime.now().toIso8601String();
                    } else {
                      requisitions.add(MaterialRequisition(
                        id: const Uuid().v4(),
                        reqNo: 'REQ-${DateFormat('yyMMdd').format(DateTime.now())}-${requisitions.length + 1}',
                        date: reqDate,
                        targetStore: targetCtrl.text.trim(),
                        remarks: remarksCtrl.text.trim(),
                        items: lines,
                        updatedAt: DateTime.now().toIso8601String(),
                      ));
                    }
                  });
                  _saveData();
                  _syncWithCloud(silent: true);
                  Navigator.pop(ctx);
                },
                child: Text(isEdit ? 'Update Requisition' : 'Submit Requisition'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _openRequisitionReceiveDialog(MaterialRequisition req) {
    final Map<String, TextEditingController> recCtrls = {for (var l in req.items) l.itemId: TextEditingController(text: l.receivedQty > 0 ? l.receivedQty.toString() : l.reqQty.toString())};
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text('Receive Goods - ${req.reqNo}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          content: SizedBox(
            width: 480,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: req.items.length,
              itemBuilder: (ctx, idx) {
                final line = req.items[idx];
                final ctrl = recCtrls[line.itemId]!;
                return Row(
                  children: [
                    Expanded(child: Text('${line.itemName} (Req: ${line.reqQty})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                    IconButton(icon: const Icon(Icons.remove_circle, size: 18, color: Colors.red), onPressed: () {
                      double cur = double.tryParse(ctrl.text) ?? 0;
                      if (cur > 0) { ctrl.text = (cur - 1).toStringAsFixed(0); setDState(() {}); }
                    }),
                    SizedBox(width: 45, child: TextField(controller: ctrl, keyboardType: TextInputType.number, textAlign: TextAlign.center)),
                    IconButton(icon: const Icon(Icons.add_circle, size: 18, color: Colors.green), onPressed: () {
                      double cur = double.tryParse(ctrl.text) ?? 0;
                      ctrl.text = (cur + 1).toStringAsFixed(0); setDState(() {});
                    }),
                    Text(line.uom, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  ],
                );
              },
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                bool allFull = true, anyRec = false;
                setState(() {
                  for (var line in req.items) {
                    double rec = double.tryParse(recCtrls[line.itemId]?.text ?? '0') ?? 0.0;
                    double delta = rec - line.receivedQty;
                    if (delta > 0) {
                      transactions.add(StoreTx(id: const Uuid().v4(), type: 'RECEIVE', itemId: line.itemId, itemName: line.itemName, category: '', uom: line.uom, qty: delta, date: DateFormat('yyyy-MM-dd').format(DateTime.now()), sourceOrPerson: req.targetStore, remarks: 'Received ${req.reqNo}', requisitionId: req.id, updatedAt: DateTime.now().toIso8601String()));
                    }
                    line.receivedQty = rec;
                    if (rec < line.reqQty) allFull = false;
                    if (rec > 0) anyRec = true;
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
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Requisition moved to Recycle Bin.')));
  }

  Future<void> _exportRequisitionDoc(MaterialRequisition req, {required bool isPdf}) async {
    final dir = await _promptFolderSelection();
    if (dir == null) return;
    final nowStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    if (!isPdf) {
      final StringBuffer csv = StringBuffer()..writeln('\uFEFFSAARI OIL FIELD SERVICES - CENTRAL REQUISITION ${req.reqNo}')..writeln('Date: ${req.date} | Target: ${req.targetStore}')..writeln('Item,Unit,Previous Balance,Requested,Received');
      for (var l in req.items) { csv.writeln('"${l.itemName}","${l.uom}",${l.prevStock},${l.reqQty},${l.receivedQty}'); }
      final file = File('${dir.path}/Req_${req.reqNo}_$nowStr.csv');
      await file.writeAsString(csv.toString());
      if (mounted) showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('Excel Exported Successfully'), content: SelectableText(file.path), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))]));
    } else {
      final StringBuffer html = StringBuffer()..writeln('<html><head><meta charset="utf-8"></head><body style="font-family:sans-serif;padding:20px;"><h2>SAARI GENERAL STORE - CENTRAL REQUISITION</h2><p><b>Req No:</b> ${req.reqNo} | <b>Date:</b> ${req.date} | <b>Target:</b> ${req.targetStore}</p><table border="1" cellpadding="6" style="border-collapse:collapse;width:100%;"><tr><th>Item</th><th>Unit</th><th>Previous Balance</th><th>Requested</th><th>Received</th></tr>');
      for (var l in req.items) { html.writeln('<tr><td>${l.itemName}</td><td>${l.uom}</td><td>${l.prevStock}</td><td>${l.reqQty}</td><td>${l.receivedQty}</td></tr>'); }
      html.writeln('</table><br><button onclick="window.print()">Print / Save PDF</button></body></html>');
      final file = File('${dir.path}/Req_${req.reqNo}_$nowStr.html');
      await file.writeAsString(html.toString());
      if (mounted) showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('PDF Exported Successfully'), content: SelectableText(file.path), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))]));
    }
  }

  Widget _buildCatalogScreen() {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0B2545),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Catalog Item', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _openCatalogItemDialog(),
      ),
      body: catalog.isEmpty
          ? const Center(child: Text('Catalog is empty.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 80),
              itemCount: catalog.length,
              itemBuilder: (ctx, idx) {
                final item = catalog[idx];
                final stock = _getItemCurrentStock(item.id);
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: _cardTouchStyle(item.id),
                  child: ListTile(
                    onTap: () => _toggleTouch(item.id),
                    title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('${item.category} | In-Stock: $stock ${item.uom}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit, size: 18, color: Colors.blue), onPressed: () => _openCatalogItemDialog(existingItem: item)),
                        IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), onPressed: () => _deleteCatalogItem(item)),
                      ],
                    ),
                  ),
                );
              },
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
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Item Name *')),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(value: commonCategories.contains(cat) ? cat : commonCategories.first, items: commonCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => setDState(() => cat = v!)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(value: commonUoms.contains(uom) ? uom : commonUoms.first, items: commonUoms.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(), onChanged: (v) => setDState(() => uom = v!)),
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
                  if (isEdit) { existingItem.name = n; existingItem.category = cat; existingItem.uom = uom; existingItem.isReturnableDefault = ret; existingItem.updatedAt = DateTime.now().toIso8601String(); }
                  else { catalog.add(CatalogItem(id: const Uuid().v4(), name: n, category: cat, uom: uom, isReturnableDefault: ret, updatedAt: DateTime.now().toIso8601String())); }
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
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Item moved to Recycle Bin.')));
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
              Text('Current Physical Balance: $curStock ${item.uom}', style: const TextStyle(fontWeight: FontWeight.bold)),
              Row(children: [
                ChoiceChip(label: const Text('+ Add'), selected: isAdd, onSelected: (_) => setDState(() => isAdd = true)),
                const SizedBox(width: 8),
                ChoiceChip(label: const Text('- Deduct'), selected: !isAdd, onSelected: (_) => setDState(() => isAdd = false)),
              ]),
              TextField(controller: qtyCtrl, keyboardType: TextInputType.number, textAlign: TextAlign.center, decoration: InputDecoration(labelText: 'Quantity (${item.uom})')),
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Physical Stock Balance', style: TextStyle(fontWeight: FontWeight.bold)),
              Row(children: [
                ElevatedButton.icon(icon: const Icon(Icons.table_chart, size: 14), label: const Text('Excel'), onPressed: () => _exportStockDoc(isPdf: false)),
                const SizedBox(width: 6),
                ElevatedButton.icon(icon: const Icon(Icons.picture_as_pdf, size: 14), label: const Text('PDF'), onPressed: () => _exportStockDoc(isPdf: true)),
              ]),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: catalog.length,
            itemBuilder: (ctx, idx) {
              final item = catalog[idx];
              final stock = _getItemCurrentStock(item.id);
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: _cardTouchStyle(item.id),
                child: ListTile(
                  onTap: () => _toggleTouch(item.id),
                  title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  subtitle: Text(item.category),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$stock ${item.uom}', style: TextStyle(fontWeight: FontWeight.bold, color: stock > 0 ? Colors.green : Colors.red)),
                      IconButton(icon: const Icon(Icons.tune, size: 18), onPressed: () => _openStockAdjustDialog(item)),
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

  Future<void> _exportStockDoc({required bool isPdf}) async {
    final dir = await _promptFolderSelection();
    if (dir == null) return;
    final nowStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    if (!isPdf) {
      final StringBuffer csv = StringBuffer()..writeln('\uFEFFSAARI GENERAL STORE - STOCK BALANCE')..writeln('Item,Category,Stock,UOM');
      for (var i in catalog) { csv.writeln('"${i.name}","${i.category}",${_getItemCurrentStock(i.id)},"${i.uom}"'); }
      final file = File('${dir.path}/Stock_$nowStr.csv');
      await file.writeAsString(csv.toString());
      if (mounted) showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('Excel Exported'), content: SelectableText(file.path), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))]));
    } else {
      final StringBuffer html = StringBuffer()..writeln('<html><body style="font-family:sans-serif;padding:20px;"><h2>SAARI GENERAL STORE - STOCK BALANCE</h2><table border="1" cellpadding="6" style="border-collapse:collapse;width:100%;"><tr><th>Item</th><th>Category</th><th>Stock Balance</th><th>UOM</th></tr>');
      for (var i in catalog) { html.writeln('<tr><td>${i.name}</td><td>${i.category}</td><td>${_getItemCurrentStock(i.id)}</td><td>${i.uom}</td></tr>'); }
      html.writeln('</table><br><button onclick="window.print()">Print / Save PDF</button></body></html>');
      final file = File('${dir.path}/Stock_$nowStr.html');
      await file.writeAsString(html.toString());
      if (mounted) showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('PDF Exported'), content: SelectableText(file.path), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))]));
    }
  }
```

---

### PART 4 OF 5 (Part 3 ke neechay yahan se paste karein)

```dart
// =====================================================================
// PART 4 OF 5: JP APPROVAL, DIRECT ISSUE & PROFILE LEDGER WITH DATES
// =====================================================================

  Widget _buildJpRequisitionsApprovalScreen() {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0B2545),
        icon: const Icon(Icons.send_to_mobile, color: Colors.white),
        label: const Text('Direct Issue to JP (No Request)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: _openDirectIssueDialog,
      ),
      body: jpRequisitions.isEmpty
          ? const Center(child: Text('No Site Requisitions received from JPs.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 80),
              itemCount: jpRequisitions.length,
              itemBuilder: (ctx, idx) {
                final req = jpRequisitions[jpRequisitions.length - 1 - idx];
                Color stColor = req.status == 'Issued' ? Colors.green : (req.status == 'Partial' ? Colors.blue : Colors.orange);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: _cardTouchStyle(req.id),
                  child: ExpansionTile(
                    onExpansionChanged: (_) => _toggleTouch(req.id),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${req.jpName} - ${req.reqNo}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Row(
                          children: [
                            if (req.isEdited) ...[
                              Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: Colors.amber.shade200, borderRadius: BorderRadius.circular(4)), child: const Text('EDITED BY JP', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.brown))),
                              const SizedBox(width: 4),
                            ],
                            Chip(label: Text(req.status, style: TextStyle(color: stColor, fontSize: 10, fontWeight: FontWeight.bold)), backgroundColor: stColor.withOpacity(0.12)),
                          ],
                        ),
                      ],
                    ),
                    subtitle: Text('Requested: ${req.requestDate} | Required By: ${req.requiredByDate}\nItems: ${req.items.length}${req.isEdited ? " | Last Modified: ${req.lastEditedAt}" : ""}', style: const TextStyle(fontSize: 11)),
                    children: [
                      const Divider(height: 1),
                      ...req.items.map((line) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(line.itemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  if (line.itemRemarks.isNotEmpty) Text('Note: ${line.itemRemarks}', style: const TextStyle(fontSize: 10, color: Colors.blueGrey)),
                                ])),
                                Text('Req: ${line.reqQty} ${line.uom}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                                const SizedBox(width: 8),
                                Text('Issued: ${line.issuedQty} ${line.uom}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: line.issuedQty >= line.reqQty ? Colors.green : Colors.orange.shade800)),
                              ],
                            ),
                          )),
                      if (req.status != 'Issued')
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF25F22)),
                              icon: const Icon(Icons.check, size: 14, color: Colors.white),
                              label: const Text('Review, Adjust & Issue Material', style: TextStyle(color: Colors.white, fontSize: 11)),
                              onPressed: () => _openReviewAndIssueDialog(req),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _openDirectIssueDialog() {
    if (jpList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one JP first.')));
      return;
    }
    String selJp = jpList.first.name;
    final Map<String, bool> chk = {for (var i in catalog) i.id: false};
    final Map<String, TextEditingController> qCtrls = {for (var i in catalog) i.id: TextEditingController(text: '1')};
    final Map<String, bool> retMap = {for (var i in catalog) i.id: false};
    final Map<String, TextEditingController> srCtrls = {for (var i in catalog) i.id: TextEditingController()};

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: const Text('Direct Issue to JP (No Request)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          content: SizedBox(
            width: 580,
            height: 480,
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: selJp,
                  items: jpList.map((j) => DropdownMenuItem(value: j.name, child: Text(j.name))).toList(),
                  onChanged: (v) => setDState(() => selJp = v!),
                  decoration: const InputDecoration(labelText: 'Select Destination JP *'),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: catalog.length,
                    itemBuilder: (ctx, idx) {
                      final item = catalog[idx];
                      final isChecked = chk[item.id] ?? false;
                      final ctrl = qCtrls[item.id]!;
                      final curStock = _getItemCurrentStock(item.id);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.all(4),
                        color: isChecked ? const Color(0xFFFFF7ED) : Colors.transparent,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Checkbox(value: isChecked, onChanged: (v) => setDState(() => chk[item.id] = v ?? false)),
                                Expanded(child: Text('${item.name} (Stock: $curStock ${item.uom})', style: TextStyle(fontWeight: isChecked ? FontWeight.bold : FontWeight.normal, fontSize: 12))),
                                if (isChecked) ...[
                                  IconButton(icon: const Icon(Icons.remove_circle, size: 18, color: Colors.red), onPressed: () {
                                    double q = double.tryParse(ctrl.text) ?? 1;
                                    if (q > 1) { ctrl.text = (q - 1).toStringAsFixed(0); setDState(() {}); }
                                  }),
                                  SizedBox(width: 40, child: TextField(controller: ctrl, keyboardType: TextInputType.number, textAlign: TextAlign.center)),
                                  IconButton(icon: const Icon(Icons.add_circle, size: 18, color: Colors.green), onPressed: () {
                                    double q = double.tryParse(ctrl.text) ?? 0;
                                    ctrl.text = (q + 1).toStringAsFixed(0); setDState(() {});
                                  }),
                                ],
                              ],
                            ),
                            if (isChecked)
                              Row(
                                children: [
                                  Checkbox(value: retMap[item.id] ?? false, onChanged: (v) => setDState(() => retMap[item.id] = v ?? false)),
                                  const Text('Returnable', style: TextStyle(fontSize: 10, color: Colors.teal)),
                                  const SizedBox(width: 8),
                                  Expanded(child: TextField(controller: srCtrls[item.id], style: const TextStyle(fontSize: 10), decoration: const InputDecoration(labelText: 'Serial No (Optional)'))),
                                ],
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
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2545)),
              onPressed: () {
                final List<StoreTx> issues = [];
                for (var item in catalog) {
                  if (chk[item.id] == true) {
                    double q = double.tryParse(qCtrls[item.id]?.text ?? '0') ?? 0;
                    if (q > 0) {
                      issues.add(StoreTx(
                        id: const Uuid().v4(),
                        type: 'ISSUE',
                        itemId: item.id,
                        itemName: item.name,
                        category: item.category,
                        uom: item.uom,
                        qty: q,
                        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                        jpName: selJp,
                        serialNo: srCtrls[item.id]?.text.trim() ?? '',
                        isReturnable: retMap[item.id] ?? false,
                        returnDueDate: retMap[item.id] == true ? DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 7))) : '',
                        remarks: 'Direct Issue without Request',
                        updatedAt: DateTime.now().toIso8601String(),
                      ));
                    }
                  }
                }
                if (issues.isEmpty) return;
                setState(() => transactions.addAll(issues));
                _saveData();
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${issues.length} Items Issued to $selJp Directly!')));
              },
              child: const Text('Confirm Direct Issue'),
            ),
          ],
        ),
      ),
    );
  }

  void _openReviewAndIssueDialog(JpRequisition req) {
    final Map<String, TextEditingController> issueCtrls = {for (var l in req.items) l.itemId: TextEditingController(text: (l.reqQty - l.issuedQty).clamp(0.0, double.infinity).toString())};
    final Map<String, bool> retMap = {for (var l in req.items) l.itemId: false};
    final Map<String, TextEditingController> srCtrls = {for (var l in req.items) l.itemId: TextEditingController()};

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text('Approve & Issue to ${req.jpName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          content: SizedBox(
            width: 580,
            height: 480,
            child: ListView.builder(
              itemCount: req.items.length,
              itemBuilder: (ctx, idx) {
                final line = req.items[idx];
                final ctrl = issueCtrls[line.itemId]!;
                final curStock = _getItemCurrentStock(line.itemId);

                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(6), border: Border.all(color: Colors.black12)),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(line.itemName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            Text('Requested: ${line.reqQty} ${line.uom} | In-Stock: $curStock', style: TextStyle(fontSize: 10, color: curStock > 0 ? Colors.green : Colors.red)),
                            if (line.itemRemarks.isNotEmpty) Text('JP Note: ${line.itemRemarks}', style: const TextStyle(fontSize: 10, color: Colors.blueGrey)),
                          ])),
                          const Text('Issue Qty: ', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          IconButton(icon: const Icon(Icons.remove_circle, size: 18, color: Colors.red), onPressed: () {
                            double q = double.tryParse(ctrl.text) ?? 0;
                            if (q > 0) { ctrl.text = (q - 1).toStringAsFixed(0); setDState(() {}); }
                          }),
                          SizedBox(width: 45, child: TextField(controller: ctrl, keyboardType: TextInputType.number, textAlign: TextAlign.center)),
                          IconButton(icon: const Icon(Icons.add_circle, size: 18, color: Colors.green), onPressed: () {
                            double q = double.tryParse(ctrl.text) ?? 0;
                            ctrl.text = (q + 1).toStringAsFixed(0); setDState(() {});
                          }),
                        ],
                      ),
                      Row(
                        children: [
                          Checkbox(value: retMap[line.itemId] ?? false, onChanged: (v) => setDState(() => retMap[line.itemId] = v ?? false)),
                          const Text('Returnable Item', style: TextStyle(fontSize: 10, color: Colors.teal)),
                          const SizedBox(width: 8),
                          Expanded(child: TextField(controller: srCtrls[line.itemId], style: const TextStyle(fontSize: 11), decoration: const InputDecoration(labelText: 'Serial No (Optional)'))),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF25F22)),
              onPressed: () {
                bool allFull = true, anyIssued = false;
                setState(() {
                  for (var line in req.items) {
                    double issueQ = double.tryParse(issueCtrls[line.itemId]?.text ?? '0') ?? 0;
                    if (issueQ > 0) {
                      anyIssued = true;
                      transactions.add(StoreTx(
                        id: const Uuid().v4(),
                        type: 'ISSUE',
                        itemId: line.itemId,
                        itemName: line.itemName,
                        category: '',
                        uom: line.uom,
                        qty: issueQ,
                        date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                        jpName: req.jpName,
                        serialNo: srCtrls[line.itemId]?.text.trim() ?? '',
                        isReturnable: retMap[line.itemId] ?? false,
                        returnDueDate: retMap[line.itemId] == true ? DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 7))) : '',
                        remarks: 'Issued against JP Req #${req.reqNo}',
                        requisitionId: req.id,
                        updatedAt: DateTime.now().toIso8601String(),
                      ));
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
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Material Issued to JP and Stock Deducted!')));
              },
              child: const Text('Confirm & Issue Material'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJpScreen() {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0B2545),
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Add New JP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        onPressed: () => _openJpDialog(),
      ),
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
                    onTap: () { _toggleTouch(jp.id); _openJpDetailProfileScreen(jp); },
                    leading: const CircleAvatar(backgroundColor: Color(0xFF0B2545), child: Icon(Icons.engineering, color: Colors.white, size: 18)),
                    title: Text(jp.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('Location: ${jp.location} | User: ${jp.username} | Total Issues: $totalIssues'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit, size: 16, color: Colors.blue), onPressed: () => _openJpDialog(existingJp: jp)),
                        IconButton(icon: const Icon(Icons.delete, size: 16, color: Colors.red), onPressed: () => _deleteJpProfile(jp)),
                      ],
                    ),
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

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'Edit JP Account' : 'New JP Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'JP Name *')),
            const SizedBox(height: 6),
            TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'Location / Line')),
            const SizedBox(height: 6),
            TextField(controller: userCtrl, decoration: const InputDecoration(labelText: 'Login Username *')),
            const SizedBox(height: 6),
            TextField(controller: passCtrl, decoration: const InputDecoration(labelText: 'Login Password / PIN *')),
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
                  final old = existingJp.name;
                  existingJp.name = n;
                  existingJp.location = locCtrl.text.trim();
                  existingJp.username = userCtrl.text.trim();
                  existingJp.password = passCtrl.text.trim();
                  existingJp.updatedAt = DateTime.now().toIso8601String();
                  for (var t in transactions) { if (t.jpName == old) t.jpName = n; }
                } else {
                  jpList.add(JpProfile(id: const Uuid().v4(), name: n, location: locCtrl.text.trim(), username: userCtrl.text.trim(), password: passCtrl.text.trim(), updatedAt: DateTime.now().toIso8601String()));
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
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatefulBuilder(
          builder: (ctx, setPState) {
            final filteredTx = transactions.where((t) => t.jpName == jp.name).toList();
            final uniqueDates = <String>[];
            for (var t in filteredTx) { if (!uniqueDates.contains(t.date)) uniqueDates.add(t.date); }

            return Scaffold(
              appBar: AppBar(
                backgroundColor: const Color(0xFF0B2545),
                foregroundColor: Colors.white,
                title: Text('${jp.name} - Ledger', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              body: filteredTx.isEmpty
                  ? const Center(child: Text('No material records found for this JP.'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: filteredTx.length,
                      itemBuilder: (ctx, idx) {
                        final t = filteredTx[filteredTx.length - 1 - idx];
                        int dateIdx = uniqueDates.indexOf(t.date);
                        Color dateBg = dateBgPalette[dateIdx % dateBgPalette.length];
                        Color dateBorder = dateBorderPalette[dateIdx % dateBorderPalette.length];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: _cardTouchStyle(t.id, defaultBg: dateBg, defaultBorder: dateBorder),
                          child: ListTile(
                            onTap: () => _toggleTouch(t.id),
                            title: Text('${t.itemName} - ${t.qty} ${t.uom}${t.serialNo.isNotEmpty ? " (Sr: ${t.serialNo})" : ""}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            subtitle: Text('Date: ${t.date} | ${t.type} ${t.isReturnable ? (t.isReturned ? "[Returned]" : "[Due: ${t.returnDueDate}]") : ""}'),
                            trailing: t.isReturnable && !t.isReturned
                                ? ElevatedButton(onPressed: () => _markItemReturned(t, () => setPState(() {})), child: const Text('Return', style: TextStyle(fontSize: 10)))
                                : null,
                          ),
                        );
                      },
                    ),
            );
          },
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
                    title: Text('${t.itemName} (${t.qty} ${t.uom})${t.serialNo.isNotEmpty ? " [Sr: ${t.serialNo}]" : ""}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    subtitle: Text('JP: ${t.jpName} | Due: ${t.returnDueDate}${t.hasAlarm ? " | ⏰ Alarm Set" : ""}'),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: isOverdue ? Colors.red : Colors.teal),
                      onPressed: () => _markItemReturned(t, () => setState(() {})),
                      child: const Text('Return', style: TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                  ),
                );
              },
            ),
    );
  }
```

---

### PART 5 OF 5 (Part 4 ke neechay yahan se paste karein - Aakhri Hissa)

```dart
// =====================================================================
// PART 5 OF 5: JP PORTAL, MANAGEMENT AUDIT, RECYCLE BIN & SETTINGS
// =====================================================================

  Widget _buildJpPortalScreen() {
    final myReqs = jpRequisitions.where((q) => q.jpName == _loggedJpName).toList();
    return Scaffold(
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
                Color stColor = req.status == 'Issued' ? Colors.green : (req.status == 'Partial' ? Colors.blue : Colors.orange);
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
                    subtitle: Text('Date: ${req.requestDate} | Needed By: ${req.requiredByDate}\nItems: ${req.items.length}', style: const TextStyle(fontSize: 11)),
                    children: [
                      ...req.items.map((i) => ListTile(
                            dense: true,
                            title: Text('${i.itemName} - ${i.reqQty} ${i.uom}'),
                            subtitle: Text('Issued: ${i.issuedQty} ${i.uom}${i.itemRemarks.isNotEmpty ? " | Note: ${i.itemRemarks}" : ""}'),
                          )),
                      if (req.status == 'Pending')
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.edit, size: 14),
                              label: const Text('Edit / Adjust Request'),
                              onPressed: () => _openJpCreateOrEditRequestDialog(existingReq: req),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void _openJpCreateOrEditRequestDialog({JpRequisition? existingReq}) {
    final bool isEdit = existingReq != null;
    final remarksCtrl = TextEditingController(text: isEdit ? existingReq.remarks : '');
    String reqDate = isEdit ? existingReq.requestDate : DateFormat('yyyy-MM-dd').format(DateTime.now());
    String needDate = isEdit ? existingReq.requiredByDate : DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 2)));

    final Map<String, bool> chk = {};
    final Map<String, TextEditingController> qCtrls = {};
    final Map<String, TextEditingController> remCtrls = {};
    final Map<String, String> uomMap = {};

    for (var catItem in catalog) {
      chk[catItem.id] = false;
      qCtrls[catItem.id] = TextEditingController(text: '1');
      remCtrls[catItem.id] = TextEditingController();
      uomMap[catItem.id] = catItem.uom;
    }

    if (isEdit) {
      for (var line in existingReq.items) {
        chk[line.itemId] = true;
        qCtrls.putIfAbsent(line.itemId, () => TextEditingController()).text = line.reqQty.toString();
        remCtrls.putIfAbsent(line.itemId, () => TextEditingController()).text = line.itemRemarks;
        uomMap[line.itemId] = line.uom;
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDState) => AlertDialog(
          title: Text(isEdit ? 'Edit Material Request' : 'New Material Request', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          content: SizedBox(
            width: 600,
            height: 500,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Request Date: $reqDate', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    TextButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 13),
                      label: Text('Needed By: $needDate', style: const TextStyle(fontSize: 11)),
                      onPressed: () async {
                        final d = await showDatePicker(context: context, initialDate: DateTime.now().add(const Duration(days: 2)), firstDate: DateTime.now(), lastDate: DateTime(2035));
                        if (d != null) setDState(() => needDate = DateFormat('yyyy-MM-dd').format(d));
                      },
                    ),
                  ],
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: catalog.length,
                    itemBuilder: (ctx, idx) {
                      final item = catalog[idx];
                      final isChecked = chk[item.id] ?? false;
                      final ctrl = qCtrls[item.id]!;
                      final remCtrl = remCtrls[item.id]!;
                      final selectedUom = uomMap[item.id] ?? item.uom;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.all(4),
                        color: isChecked ? const Color(0xFFFFF7ED) : Colors.transparent,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Checkbox(value: isChecked, onChanged: (v) => setDState(() => chk[item.id] = v ?? false)),
                                Expanded(child: Text(item.name, style: TextStyle(fontWeight: isChecked ? FontWeight.bold : FontWeight.normal, fontSize: 12))),
                                if (isChecked) ...[
                                  IconButton(icon: const Icon(Icons.remove_circle, size: 18, color: Colors.red), onPressed: () {
                                    double q = double.tryParse(ctrl.text) ?? 1;
                                    if (q > 1) { ctrl.text = (q - 1).toStringAsFixed(0); setDState(() {}); }
                                  }),
                                  SizedBox(width: 40, child: TextField(controller: ctrl, keyboardType: TextInputType.number, textAlign: TextAlign.center)),
                                  IconButton(icon: const Icon(Icons.add_circle, size: 18, color: Colors.green), onPressed: () {
                                    double q = double.tryParse(ctrl.text) ?? 0;
                                    ctrl.text = (q + 1).toStringAsFixed(0); setDState(() {});
                                  }),
                                  const SizedBox(width: 4),
                                  DropdownButton<String>(
                                    value: commonUoms.contains(selectedUom) ? selectedUom : commonUoms.first,
                                    items: commonUoms.map((u) => DropdownMenuItem(value: u, child: Text(u, style: const TextStyle(fontSize: 10)))).toList(),
                                    onChanged: (v) => setDState(() => uomMap[item.id] = v!),
                                  ),
                                ],
                              ],
                            ),
                            if (isChecked)
                              TextField(controller: remCtrl, style: const TextStyle(fontSize: 10), decoration: const InputDecoration(labelText: 'Item Note / Why Needed More (Optional)', contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 2))),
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
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final List<JpReqLine> lines = [];
                for (var item in catalog) {
                  if (chk[item.id] == true) {
                    double q = double.tryParse(qCtrls[item.id]?.text ?? '0') ?? 0;
                    if (q > 0) lines.add(JpReqLine(itemId: item.id, itemName: item.name, uom: uomMap[item.id] ?? item.uom, reqQty: q, itemRemarks: remCtrls[item.id]?.text.trim() ?? ''));
                  }
                }
                if (lines.isEmpty) return;
                setState(() {
                  if (isEdit) {
                    existingReq.requiredByDate = needDate;
                    existingReq.items = lines;
                    existingReq.isEdited = true;
                    existingReq.lastEditedAt = DateFormat('hh:mm a').format(DateTime.now());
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
                _syncWithCloud(silent: true);
                Navigator.pop(ctx);
              },
              child: Text(isEdit ? 'Save Adjustments' : 'Send to Store'),
            ),
          ],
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
          IconButton(icon: const Icon(Icons.file_download), tooltip: 'Export Report', onPressed: () => _exportManagementAuditDoc()),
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
                    subtitle: Text('Requested Date: ${req.requestDate} | Needed By: ${req.requiredByDate}\nStatus: ${req.status}'),
                    children: req.items.map((line) {
                      double pending = (line.reqQty - line.issuedQty).clamp(0.0, double.infinity);
                      return ListTile(
                        dense: true,
                        title: Text(line.itemName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Requested: ${line.reqQty} ${line.uom} | Issued: ${line.issuedQty} ${line.uom}'),
                        trailing: Text('Pending: $pending', style: TextStyle(color: pending > 0 ? Colors.red : Colors.green, fontWeight: FontWeight.bold)),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _exportManagementAuditDoc() async {
    final dir = await _promptFolderSelection();
    if (dir == null) return;
    final StringBuffer csv = StringBuffer()..writeln('\uFEFFSAARI STORE - MANAGEMENT AUDIT (REQUESTED VS ISSUED)')..writeln('JP Name,Req No,Date,Needed By,Item,Requested Qty,Issued Qty,Pending Qty,UOM,Status');
    for (var r in jpRequisitions) {
      for (var l in r.items) {
        double pend = (l.reqQty - l.issuedQty).clamp(0.0, double.infinity);
        csv.writeln('"${r.jpName}","${r.reqNo}","${r.requestDate}","${r.requiredByDate}","${l.itemName}",${l.reqQty},${l.issuedQty},$pend,"${l.uom}","${r.status}"');
      }
    }
    final file = File('${dir.path}/Management_Audit_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.csv');
    await file.writeAsString(csv.toString());
    if (mounted) showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('Report Exported'), content: SelectableText(file.path), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))]));
  }

  void _openRecycleBinScreen() {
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
                                    if (item.type == 'ITEM') { deletedItemIds.remove(item.id); catalog.add(CatalogItem.fromMap(item.rawData)); }
                                    if (item.type == 'JP') { deletedJpIds.remove(item.id); jpList.add(JpProfile.fromMap(item.rawData)); }
                                    if (item.type == 'REQUISITION') { deletedReqIds.remove(item.id); requisitions.add(MaterialRequisition.fromMap(item.rawData)); }
                                  });
                                  _saveData();
                                  _syncWithCloud(silent: true);
                                  setTrashState(() {});
                                },
                                child: const Text('Restore', style: TextStyle(color: Colors.white, fontSize: 11)),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_forever, color: Colors.red),
                                onPressed: () {
                                  setState(() => recycleBin.removeWhere((t) => t.id == item.id));
                                  _saveData();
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

  @override
  Widget build(BuildContext context) {
    if (_activeRole == 'NONE') {
      return _buildGatewayScreen();
    }

    if (_activeRole == 'JP') {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0B2545),
          foregroundColor: Colors.white,
          title: Text('Site Portal - $_loggedJpName', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          actions: [
            IconButton(icon: const Icon(Icons.logout), tooltip: 'Logout', onPressed: () => setState(() => _activeRole = 'NONE')),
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

    // Default STORE KEEPER role
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2545),
        foregroundColor: Colors.white,
        title: const Text('SAARI STORE (ADMIN)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.logout), tooltip: 'Logout / Lock', onPressed: () => setState(() => _activeRole = 'NONE')),
          IconButton(icon: const Icon(Icons.restore_from_trash), tooltip: 'Recycle Bin', onPressed: _openRecycleBinScreen),
          IconButton(icon: const Icon(Icons.cloud_sync), tooltip: 'Sync Cloud', onPressed: () => _syncWithCloud(silent: false)),
        ],
      ),
      body: _buildCurrentStoreScreen(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.notification_important), label: 'JP Requests'),
          NavigationDestination(icon: Icon(Icons.post_add), label: 'Central Req'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'JPs'),
          NavigationDestination(icon: Icon(Icons.assignment_return), label: 'Returns'),
          NavigationDestination(icon: Icon(Icons.inventory_2), label: 'Store Items'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildCurrentStoreScreen() {
    if (_navIndex == 0) return _buildDashboardScreen();
    if (_navIndex == 1) return _buildJpRequisitionsApprovalScreen();
    if (_navIndex == 2) return _buildRequisitionsScreen();
    if (_navIndex == 3) return _buildJpScreen();
    if (_navIndex == 4) return _buildReturnsAndAlarmsScreen();
    if (_navIndex == 5) return DefaultTabController(length: 2, child: Scaffold(appBar: const TabBar(labelColor: Color(0xFF0B2545), tabs: [Tab(text: 'Catalog'), Tab(text: 'Stock Balance')]), body: TabBarView(children: [_buildCatalogScreen(), _buildStockBalanceScreen()])));
    return _buildSettingsScreen();
  }

  Widget _buildDashboardScreen() {
    final now = DateTime.now();
    final overdue = transactions.where((t) => t.isReturnable && !t.isReturned && t.type == 'ISSUE' && (DateTime.tryParse(t.returnDueDate)?.isBefore(now) ?? false)).toList();
    final pendingJpCount = jpRequisitions.where((q) => q.status == 'Pending').length;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (pendingJpCount > 0)
          Card(
            color: Colors.orange.shade100,
            child: ListTile(
              leading: const Icon(Icons.notifications_active, color: Colors.deepOrange),
              title: Text('$pendingJpCount New Site Requisition(s) Pending Review!', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: const Text('Tap "JP Requests" tab to review and issue material.'),
              onTap: () => setState(() => _navIndex = 1),
            ),
          ),
        if (overdue.isNotEmpty)
          Card(
            color: Colors.red.shade50,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${overdue.length} Returnable Items OVERDUE!', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 12)),
                ...overdue.take(3).map((t) => Text('• ${t.itemName} (${t.qty} ${t.uom}) to ${t.jpName} - Due: ${t.returnDueDate}', style: const TextStyle(fontSize: 11))),
              ]),
            ),
          ),
        Card(
          color: const Color(0xFF0B2545),
          child: Padding(padding: const EdgeInsets.all(14), child: Text('Total Catalog Items: ${catalog.length}\nTotal JPs Active: ${jpList.length}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
        ),
      ],
    );
  }

  Widget _buildSettingsScreen() {
    final urlCtrl = TextEditingController(text: _firebaseUrl);
    final keyCtrl = TextEditingController(text: _cloudStoreId);
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        const Text('Store & Cloud Settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'Firebase URL')),
        const SizedBox(height: 6),
        TextField(controller: keyCtrl, decoration: const InputDecoration(labelText: 'Branch Key')),
        const SizedBox(height: 8),
        ElevatedButton(onPressed: () { setState(() { _firebaseUrl = urlCtrl.text.trim(); _cloudStoreId = keyCtrl.text.trim(); }); _saveData(); _syncWithCloud(silent: false); }, child: const Text('Save Firebase')),
        const Divider(height: 24),
        ListTile(
          title: const Text('Store Keeper Password', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('Click to change your admin password'),
          trailing: ElevatedButton(
            onPressed: () {
              final nCtrl = TextEditingController();
              showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('Change Store Password'), content: TextField(controller: nCtrl), actions: [ElevatedButton(onPressed: () { if (nCtrl.text.isNotEmpty) { setState(() => _storePassword = nCtrl.text.trim()); _saveData(); Navigator.pop(ctx); } }, child: const Text('Save'))]));
            },
            child: const Text('Change'),
          ),
        ),
        ListTile(
          title: const Text('Management PIN', style: TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('Current: $_managementPin'),
          trailing: ElevatedButton(
            onPressed: () {
              final nCtrl = TextEditingController();
              showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('Change Management PIN'), content: TextField(controller: nCtrl, keyboardType: TextInputType.number), actions: [ElevatedButton(onPressed: () { if (nCtrl.text.isNotEmpty) { setState(() => _managementPin = nCtrl.text.trim()); _saveData(); Navigator.pop(ctx); } }, child: const Text('Save'))]));
            },
            child: const Text('Change'),
          ),
        ),
      ],
    );
  }
}
