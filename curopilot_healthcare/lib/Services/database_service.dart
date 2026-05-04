import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../Model/emergency_model.dart';

class DatabaseService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late Database _sqliteDb;
  var isSyncing = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initSQLite();
  }

  Future<void> _initSQLite() async {
    String dbPath = await getDatabasesPath();
    _sqliteDb = await openDatabase(
      join(dbPath, 'curopilot_offline.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE emergencies (
            local_id TEXT PRIMARY KEY, ambulanceId TEXT, hospitalId TEXT, assignedTo TEXT,
            accidentType TEXT, injuryArea TEXT, symptoms TEXT, consciousness TEXT, patientCondition TEXT,
            pupilResponse TEXT, pulse TEXT, bp TEXT, spo2 TEXT, allergies TEXT,
            medications TEXT, medicalHistoryCardiac TEXT, medicalHistoryRespiratory TEXT,
            medicalHistoryMetabolic TEXT, preArrivalMedicationReadiness TEXT, medicalHistory TEXT,
            livePhotoUrl TEXT, triageLevel TEXT, triageReason TEXT, aiExtractionConfidence TEXT,
            detectedLanguage TEXT, status TEXT, createdAt TEXT, closedAt TEXT, sync_status INTEGER DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // 🔧 MIGRATION: Version 1 → 2: Add assignedTo column if missing
        if (oldVersion < 2) {
          try {
            // Check if column exists before adding
            final tableInfo = await db.rawQuery(
              'PRAGMA table_info(emergencies)',
            );
            final columnExists = tableInfo.any(
              (col) => col['name'] == 'assignedTo',
            );

            if (!columnExists) {
              debugPrint("🔧 Migrating database: Adding assignedTo column...");
              await db.execute(
                'ALTER TABLE emergencies ADD COLUMN assignedTo TEXT DEFAULT ""',
              );
              debugPrint("✅ Migration complete: assignedTo column added");
            }
          } catch (e) {
            debugPrint("⚠️ Migration error (will continue): $e");
          }
        }
      },
    );
  }

  Future<void> secureDispatch(EmergencyModel e) async {
    await _sqliteDb.insert('emergencies', {
      ...e.toMap(),
      'local_id': e.id,
      'createdAt': e.createdAt.toIso8601String(),
      'sync_status': 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await tryLiveSync(e);
  }

  Future<void> tryLiveSync(EmergencyModel e) async {
    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) return;

      await _firestore.collection('emergencies').doc(e.id).set(e.toMap());
      await _sqliteDb.update(
        'emergencies',
        {'sync_status': 1},
        where: 'local_id = ?',
        whereArgs: [e.id],
      );
    } catch (error) {
      debugPrint("Live sync failed. Data safe in SQLite.");
    }
  }

  Future<void> runAutoSync() async {
    if (isSyncing.value) return;
    isSyncing.value = true;
    try {
      final List<Map<String, dynamic>> pending = await _sqliteDb.query(
        'emergencies',
        where: 'sync_status = ?',
        whereArgs: [0],
      );
      for (var record in pending) {
        EmergencyModel e = EmergencyModel.fromMap(record, record['local_id']);
        await _firestore.collection('emergencies').doc(e.id).set(e.toMap());
        await _sqliteDb.update(
          'emergencies',
          {'sync_status': 1},
          where: 'local_id = ?',
          whereArgs: [e.id],
        );
      }
    } catch (e) {
      debugPrint("Sync Error: $e");
    } finally {
      isSyncing.value = false;
    }
  }

  // 🔥 CRITICAL NEW METHOD: Updates local SQLite status and forces a cloud sync
  Future<void> updateEmergencyStatus(String caseId, String newStatus) async {
    try {
      // 1. Update the local SQLite Database
      await _sqliteDb.update(
        'emergencies',
        {
          'status': newStatus,
          'sync_status':
              0, // Mark as 0 so the auto-sync knows it needs to push to Firebase
        },
        where: 'local_id = ?',
        whereArgs: [caseId],
      );

      debugPrint("Local Database: Case $caseId updated to $newStatus");

      // 2. Trigger the auto-sync to push this closure to Firebase if online
      runAutoSync();
    } catch (e) {
      debugPrint("Local DB Error updating status: $e");
    }
  }
}
