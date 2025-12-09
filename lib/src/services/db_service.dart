// lib/src/services/db_service.dart
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import '../models/user_model.dart';

class DbService {
  static Database? _database;

  // Singleton pattern
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ereferral.db');
    return _database!;
  }

  /// Initialize SQLite Database
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final dbFilePath = path.join(dbPath, filePath);

    return await openDatabase(
      dbFilePath,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  /// Create all database tables
  Future<void> _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT,
        email TEXT UNIQUE,
        password TEXT,
        role TEXT
      )
    ''');

    // Patients table
    await db.execute('''
      CREATE TABLE patients (
        id TEXT PRIMARY KEY,
        fullName TEXT NOT NULL,
        age INTEGER NOT NULL,
        gender TEXT NOT NULL,
        phoneNumber TEXT,
        email TEXT,
        address TEXT,
        emergencyContact TEXT,
        emergencyPhone TEXT,
        medicalHistory TEXT,
        allergies TEXT,
        currentMedications TEXT,
        bloodType TEXT,
        dateOfBirth TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        isActive INTEGER DEFAULT 1
      )
    ''');

    // Facilities table
    await db.execute('''
      CREATE TABLE facilities (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        location TEXT NOT NULL,
        contactNumber TEXT,
        email TEXT,
        status TEXT DEFAULT 'open',
        bedCount INTEGER,
        capacityUtilization REAL,
        departments TEXT,
        services TEXT,
        notes TEXT,
        attachments TEXT,
        history TEXT,
        createdAt TEXT NOT NULL,
        lastUpdated TEXT NOT NULL
      )
    ''');

    // Referrals table
    await db.execute('''
      CREATE TABLE referrals (
        id TEXT PRIMARY KEY,
        patientId TEXT NOT NULL,
        patientName TEXT NOT NULL,
        fromFacilityId TEXT NOT NULL,
        fromFacilityName TEXT NOT NULL,
        toFacilityId TEXT NOT NULL,
        toFacilityName TEXT NOT NULL,
        status TEXT NOT NULL,
        reason TEXT,
        priority TEXT,
        referralType TEXT,
        diagnosis TEXT,
        treatmentHistory TEXT,
        notes TEXT,
        symptoms TEXT,
        medicationList TEXT,
        department TEXT,
        referredBy TEXT NOT NULL,
        referredByRole TEXT NOT NULL,
        scheduledDate TEXT,
        appointmentNote TEXT,
        attachments TEXT,
        history TEXT,
        isUrgent INTEGER DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        FOREIGN KEY (patientId) REFERENCES patients(id),
        FOREIGN KEY (fromFacilityId) REFERENCES facilities(id),
        FOREIGN KEY (toFacilityId) REFERENCES facilities(id)
      )
    ''');

    // Healthcare Professionals table
    await db.execute('''
      CREATE TABLE healthcare_professionals (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        role TEXT NOT NULL,
        email TEXT NOT NULL,
        phoneNumber TEXT,
        facilityId TEXT NOT NULL,
        department TEXT,
        specialization TEXT,
        licenseNumber TEXT,
        isActive INTEGER DEFAULT 1,
        lastActive TEXT,
        experienceYears INTEGER DEFAULT 0,
        avatarUrl TEXT,
        permissions TEXT,
        createdAt TEXT,
        updatedAt TEXT,
        FOREIGN KEY (facilityId) REFERENCES facilities(id)
      )
    ''');

    // Notifications table
    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        timestamp TEXT,
        isRead INTEGER DEFAULT 0,
        referralData TEXT
      )
    ''');

    // Create indexes for better query performance
    await db.execute('CREATE INDEX idx_referrals_patient ON referrals(patientId)');
    await db.execute('CREATE INDEX idx_referrals_from_facility ON referrals(fromFacilityId)');
    await db.execute('CREATE INDEX idx_referrals_to_facility ON referrals(toFacilityId)');
    await db.execute('CREATE INDEX idx_referrals_status ON referrals(status)');
    await db.execute('CREATE INDEX idx_healthcare_facility ON healthcare_professionals(facilityId)');
    await db.execute('CREATE INDEX idx_notifications_read ON notifications(isRead)');
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add new tables for version 2
      await db.execute('''
        CREATE TABLE IF NOT EXISTS patients (
          id TEXT PRIMARY KEY,
          fullName TEXT NOT NULL,
          age INTEGER NOT NULL,
          gender TEXT NOT NULL,
          phoneNumber TEXT,
          email TEXT,
          address TEXT,
          emergencyContact TEXT,
          emergencyPhone TEXT,
          medicalHistory TEXT,
          allergies TEXT,
          currentMedications TEXT,
          bloodType TEXT,
          dateOfBirth TEXT,
          createdAt TEXT NOT NULL,
          updatedAt TEXT,
          isActive INTEGER DEFAULT 1
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS facilities (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          type TEXT NOT NULL,
          location TEXT NOT NULL,
          contactNumber TEXT,
          email TEXT,
          status TEXT DEFAULT 'open',
          bedCount INTEGER,
          capacityUtilization REAL,
          departments TEXT,
          services TEXT,
          notes TEXT,
          attachments TEXT,
          history TEXT,
          createdAt TEXT NOT NULL,
          lastUpdated TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS referrals (
          id TEXT PRIMARY KEY,
          patientId TEXT NOT NULL,
          patientName TEXT NOT NULL,
          fromFacilityId TEXT NOT NULL,
          fromFacilityName TEXT NOT NULL,
          toFacilityId TEXT NOT NULL,
          toFacilityName TEXT NOT NULL,
          status TEXT NOT NULL,
          reason TEXT,
          priority TEXT,
          referralType TEXT,
          diagnosis TEXT,
          treatmentHistory TEXT,
          notes TEXT,
          symptoms TEXT,
          medicationList TEXT,
          department TEXT,
          referredBy TEXT NOT NULL,
          referredByRole TEXT NOT NULL,
          scheduledDate TEXT,
          appointmentNote TEXT,
          attachments TEXT,
          history TEXT,
          isUrgent INTEGER DEFAULT 0,
          createdAt TEXT NOT NULL,
          updatedAt TEXT,
          FOREIGN KEY (patientId) REFERENCES patients(id),
          FOREIGN KEY (fromFacilityId) REFERENCES facilities(id),
          FOREIGN KEY (toFacilityId) REFERENCES facilities(id)
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS healthcare_professionals (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          role TEXT NOT NULL,
          email TEXT NOT NULL,
          phoneNumber TEXT,
          facilityId TEXT NOT NULL,
          department TEXT,
          specialization TEXT,
          licenseNumber TEXT,
          isActive INTEGER DEFAULT 1,
          lastActive TEXT,
          experienceYears INTEGER DEFAULT 0,
          avatarUrl TEXT,
          permissions TEXT,
          createdAt TEXT,
          updatedAt TEXT,
          FOREIGN KEY (facilityId) REFERENCES facilities(id)
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS notifications (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          message TEXT NOT NULL,
          timestamp TEXT,
          isRead INTEGER DEFAULT 0,
          referralData TEXT
        )
      ''');

      // Create indexes
      await db.execute('CREATE INDEX IF NOT EXISTS idx_referrals_patient ON referrals(patientId)');
      await db.execute('CREATE INDEX IF NOT EXISTS idx_referrals_from_facility ON referrals(fromFacilityId)');
      await db.execute('CREATE INDEX IF NOT EXISTS idx_referrals_to_facility ON referrals(toFacilityId)');
      await db.execute('CREATE INDEX IF NOT EXISTS idx_referrals_status ON referrals(status)');
      await db.execute('CREATE INDEX IF NOT EXISTS idx_healthcare_facility ON healthcare_professionals(facilityId)');
      await db.execute('CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications(isRead)');
    }
  }

  /// Insert new user
  Future<void> insertUser(User user) async {
    final db = await database;
    await db.insert(
      'users',
      user.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Insert or update user (needed by AuthService)
  Future<void> insertOrUpdateUser(User user) async {
    final db = await database;
    final existing = await getUserById(user.id);
    if (existing != null) {
      await updateUser(user);
    } else {
      await insertUser(user);
    }
  }

  /// Get user by ID
  Future<User?> getUserById(String id) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return User.fromJson(maps.first);
    }
    return null;
  }

  /// Get user by email
  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isNotEmpty) {
      return User.fromJson(maps.first);
    }
    return null;
  }

  /// Update user info
  Future<void> updateUser(User user) async {
    final db = await database;
    await db.update(
      'users',
      user.toJson(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  /// Delete all users (for debugging / admin)
  Future<void> clearUsers() async {
    final db = await database;
    await db.delete('users');
  }

  /// Get database file path (for viewing in device explorer)
  Future<String> getDatabasePath() async {
    final dbPath = await getDatabasesPath();
    return path.join(dbPath, 'ereferral.db');
  }

  /// Export database to Downloads folder (easier to access)
  /// Returns the path where the database was copied
  Future<String?> exportDatabaseToDownloads() async {
    try {
      final dbPath = await getDatabasePath();
      final sourceFile = File(dbPath);

      if (!await sourceFile.exists()) {
        throw Exception('Database file not found at: $dbPath');
      }

      // Get directory for export
      Directory? exportDir;
      
      if (Platform.isAndroid) {
        // Try to use app's external files directory first (no permissions needed)
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          // Use the app's external files directory
          exportDir = Directory(path.join(externalDir.path, 'exports'));
        }
        
        // Fallback to application documents directory
        if (exportDir == null) {
          exportDir = await getApplicationDocumentsDirectory();
        }
      } else {
        exportDir = await getApplicationDocumentsDirectory();
      }

      if (exportDir == null) {
        throw Exception('Could not access export directory');
      }

      // Create directory if it doesn't exist
      if (!await exportDir.exists()) {
        await exportDir.create(recursive: true);
      }

      // Create filename with timestamp
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final fileName = 'ereferral_backup_$timestamp.db';
      final destPath = path.join(exportDir.path, fileName);

      // Copy database file
      await sourceFile.copy(destPath);

      print('✅ Database exported to: $destPath');
      return destPath;
    } catch (e) {
      print('❌ Error exporting database: $e');
      // Try fallback to application documents directory
      try {
        final dbPath = await getDatabasePath();
        final sourceFile = File(dbPath);
        final docsDir = await getApplicationDocumentsDirectory();
        if (docsDir != null) {
          final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
          final fileName = 'ereferral_backup_$timestamp.db';
          final destPath = path.join(docsDir.path, fileName);
          await sourceFile.copy(destPath);
          print('✅ Database exported to (fallback): $destPath');
          return destPath;
        }
      } catch (e2) {
        print('❌ Fallback export also failed: $e2');
      }
      return null;
    }
  }

  /// Export database to a specific directory
  Future<String?> exportDatabaseTo(String directoryPath) async {
    try {
      final dbPath = await getDatabasePath();
      final sourceFile = File(dbPath);

      if (!await sourceFile.exists()) {
        throw Exception('Database file not found');
      }

      final destDir = Directory(directoryPath);
      if (!await destDir.exists()) {
        await destDir.create(recursive: true);
      }

      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final fileName = 'ereferral_backup_$timestamp.db';
      final destPath = path.join(directoryPath, fileName);

      await sourceFile.copy(destPath);
      return destPath;
    } catch (e) {
      print('❌ Error exporting database: $e');
      return null;
    }
  }

  /// Get all table names in the database
  Future<List<String>> getAllTableNames() async {
    final db = await database;
    final result = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name",
    );
    return result.map((row) => row['name'] as String).toList();
  }

  /// Get table schema information
  Future<Map<String, List<String>>> getTableSchemas() async {
    final db = await database;
    final tables = await getAllTableNames();
    final schemas = <String, List<String>>{};

    for (final table in tables) {
      final result = await db.rawQuery('PRAGMA table_info($table)');
      schemas[table] = result.map((row) => row['name'] as String).toList();
    }

    return schemas;
  }
}
