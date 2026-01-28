import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/delivery.dart';
import '../models/client.dart';
import '../models/tour.dart';

class DatabaseService {
  static DatabaseService? _instance;
  static DatabaseService get instance => _instance ??= DatabaseService._();
  DatabaseService._();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'essivi_agent.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    // Table des clients
    await db.execute('''
      CREATE TABLE clients (
        id TEXT PRIMARY KEY,
        business_name TEXT NOT NULL,
        responsible_name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT,
        address TEXT NOT NULL,
        latitude REAL,
        longitude REAL,
        client_type TEXT DEFAULT 'detaillant',
        business_photo TEXT,
        is_active INTEGER DEFAULT 1,
        created_at TEXT NOT NULL,
        is_synced INTEGER DEFAULT 0
      )
    ''');

    // Table des livraisons
    await db.execute('''
      CREATE TABLE deliveries (
        id TEXT PRIMARY KEY,
        agent_id TEXT NOT NULL,
        client_id TEXT NOT NULL,
        client_name TEXT NOT NULL,
        client_phone TEXT NOT NULL,
        delivery_address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        quantities TEXT NOT NULL,
        amount_received REAL NOT NULL,
        deposit_photo TEXT,
        client_signature TEXT,
        delivery_time TEXT NOT NULL,
        status TEXT DEFAULT 'completed',
        is_synced INTEGER DEFAULT 0,
        notes TEXT
      )
    ''');

    // Table des tournées
    await db.execute('''
      CREATE TABLE tours (
        id TEXT PRIMARY KEY,
        agent_id TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT,
        status TEXT DEFAULT 'active',
        start_latitude REAL,
        start_longitude REAL,
        end_latitude REAL,
        end_longitude REAL,
        is_synced INTEGER DEFAULT 0
      )
    ''');

    // Table de synchronisation
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_name TEXT NOT NULL,
        record_id TEXT NOT NULL,
        action TEXT NOT NULL,
        data TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // Gestion des clients
  Future<String> insertClient(Client client) async {
    final db = await database;
    final id = client.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    
    await db.insert('clients', {
      'id': id,
      'business_name': client.businessName,
      'responsible_name': client.responsibleName,
      'phone': client.phone,
      'email': client.email,
      'address': client.address,
      'latitude': client.latitude,
      'longitude': client.longitude,
      'client_type': client.clientType,
      'business_photo': client.businessPhoto,
      'is_active': client.isActive ? 1 : 0,
      'created_at': client.createdAt.toIso8601String(),
      'is_synced': 0,
    });

    // Ajouter à la queue de synchronisation
    await _addToSyncQueue('clients', id, 'INSERT', client.toJson());
    
    return id;
  }

  Future<List<Client>> getClients({String? search}) async {
    final db = await database;
    String query = 'SELECT * FROM clients WHERE is_active = 1';
    List<dynamic> args = [];

    if (search != null && search.isNotEmpty) {
      query += ' AND (business_name LIKE ? OR responsible_name LIKE ? OR phone LIKE ?)';
      args.addAll(['%$search%', '%$search%', '%$search%']);
    }

    query += ' ORDER BY business_name ASC';

    final List<Map<String, dynamic>> maps = await db.rawQuery(query, args);
    return maps.map((map) => Client.fromJson({
      ...map,
      'is_active': map['is_active'] == 1,
    })).toList();
  }

  Future<Client?> getClientById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Client.fromJson({
        ...maps.first,
        'is_active': maps.first['is_active'] == 1,
      });
    }
    return null;
  }

  // Gestion des livraisons
  Future<String> insertDelivery(Delivery delivery) async {
    final db = await database;
    final id = delivery.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    
    await db.insert('deliveries', {
      'id': id,
      'agent_id': delivery.agentId,
      'client_id': delivery.clientId,
      'client_name': delivery.clientName,
      'client_phone': delivery.clientPhone,
      'delivery_address': delivery.deliveryAddress,
      'latitude': delivery.latitude,
      'longitude': delivery.longitude,
      'quantities': jsonEncode(delivery.quantities),
      'amount_received': delivery.amountReceived,
      'deposit_photo': delivery.depositPhoto,
      'client_signature': delivery.clientSignature,
      'delivery_time': delivery.deliveryTime.toIso8601String(),
      'status': delivery.status,
      'is_synced': delivery.isSynced ? 1 : 0,
      'notes': delivery.notes,
    });

    // Ajouter à la queue de synchronisation si pas encore synchronisé
    if (!delivery.isSynced) {
      await _addToSyncQueue('deliveries', id, 'INSERT', delivery.toJson());
    }
    
    return id;
  }

  Future<List<Delivery>> getDeliveries({
    DateTime? startDate,
    DateTime? endDate,
    bool? synced,
  }) async {
    final db = await database;
    String query = 'SELECT * FROM deliveries WHERE 1=1';
    List<dynamic> args = [];

    if (startDate != null) {
      query += ' AND delivery_time >= ?';
      args.add(startDate.toIso8601String());
    }

    if (endDate != null) {
      query += ' AND delivery_time <= ?';
      args.add(endDate.toIso8601String());
    }

    if (synced != null) {
      query += ' AND is_synced = ?';
      args.add(synced ? 1 : 0);
    }

    query += ' ORDER BY delivery_time DESC';

    final List<Map<String, dynamic>> maps = await db.rawQuery(query, args);
    return maps.map((map) => Delivery.fromJson({
      ...map,
      'quantities': jsonDecode(map['quantities']),
      'is_synced': map['is_synced'] == 1,
    })).toList();
  }

  Future<void> markDeliveryAsSynced(String id) async {
    final db = await database;
    await db.update(
      'deliveries',
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Gestion des tournées
  Future<String> insertTour(Tour tour) async {
    final db = await database;
    final id = tour.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    
    await db.insert('tours', {
      'id': id,
      'agent_id': tour.agentId,
      'start_time': tour.startTime.toIso8601String(),
      'end_time': tour.endTime?.toIso8601String(),
      'status': tour.status,
      'start_latitude': tour.startLatitude,
      'start_longitude': tour.startLongitude,
      'end_latitude': tour.endLatitude,
      'end_longitude': tour.endLongitude,
      'is_synced': 0,
    });

    await _addToSyncQueue('tours', id, 'INSERT', tour.toJson());
    return id;
  }

  Future<void> updateTour(Tour tour) async {
    final db = await database;
    await db.update(
      'tours',
      {
        'end_time': tour.endTime?.toIso8601String(),
        'status': tour.status,
        'end_latitude': tour.endLatitude,
        'end_longitude': tour.endLongitude,
        'is_synced': 0,
      },
      where: 'id = ?',
      whereArgs: [tour.id],
    );

    await _addToSyncQueue('tours', tour.id!, 'UPDATE', tour.toJson());
  }

  Future<Tour?> getCurrentTour(String agentId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tours',
      where: 'agent_id = ? AND status = ?',
      whereArgs: [agentId, 'active'],
      orderBy: 'start_time DESC',
      limit: 1,
    );

    if (maps.isNotEmpty) {
      final tourData = maps.first;
      return Tour.fromJson({
        ...tourData,
        'deliveries': [], // Les livraisons seront chargées séparément
      });
    }
    return null;
  }

  // Queue de synchronisation
  Future<void> _addToSyncQueue(
    String tableName,
    String recordId,
    String action,
    Map<String, dynamic> data,
  ) async {
    final db = await database;
    await db.insert('sync_queue', {
      'table_name': tableName,
      'record_id': recordId,
      'action': action,
      'data': jsonEncode(data),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getPendingSyncItems() async {
    final db = await database;
    return await db.query(
      'sync_queue',
      orderBy: 'created_at ASC',
    );
  }

  Future<void> removeSyncItem(int id) async {
    final db = await database;
    await db.delete(
      'sync_queue',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Statistiques locales
  Future<Map<String, dynamic>> getLocalStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    String dateFilter = '';
    List<dynamic> args = [];

    if (startDate != null && endDate != null) {
      dateFilter = ' WHERE delivery_time BETWEEN ? AND ?';
      args = [startDate.toIso8601String(), endDate.toIso8601String()];
    }

    // Nombre total de livraisons
    final deliveryCountResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM deliveries$dateFilter',
      args,
    );
    final deliveryCount = deliveryCountResult.first['count'] as int;

    // Montant total
    final amountResult = await db.rawQuery(
      'SELECT SUM(amount_received) as total FROM deliveries$dateFilter',
      args,
    );
    final totalAmount = (amountResult.first['total'] as double?) ?? 0.0;

    // Quantité totale (approximative)
    final deliveries = await getDeliveries(
      startDate: startDate,
      endDate: endDate,
    );
    final totalQuantity = deliveries.fold(0, (sum, d) => sum + d.totalQuantity);

    return {
      'total_deliveries': deliveryCount,
      'total_amount': totalAmount,
      'total_quantity': totalQuantity,
      'average_amount': deliveryCount > 0 ? totalAmount / deliveryCount : 0.0,
    };
  }

  // Nettoyage de la base de données
  Future<void> clearOldData({int daysToKeep = 30}) async {
    final db = await database;
    final cutoffDate = DateTime.now().subtract(Duration(days: daysToKeep));
    
    await db.delete(
      'deliveries',
      where: 'delivery_time < ? AND is_synced = 1',
      whereArgs: [cutoffDate.toIso8601String()],
    );

    await db.delete(
      'tours',
      where: 'start_time < ? AND is_synced = 1',
      whereArgs: [cutoffDate.toIso8601String()],
    );
  }
}