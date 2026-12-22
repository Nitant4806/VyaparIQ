import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exceptions.dart';
import '../../core/errors/failure.dart';
import '../models/import_model.dart';

abstract class ImportService {
  Future<Result<PlatformFile>> pickFile();
  Future<Result<String>> uploadFile(final PlatformFile file, final String businessId, final String importType);
  Future<Result<DataImportModel>> createImportRecord({
    required final String businessId,
    required final String fileName,
    required final String filePath,
    required final String importType,
    final Map<String, dynamic>? metadata,
  });
  Future<Result<DataImportModel>> startImport(final String importId, final Map<String, String> columnMapping);
  Future<Result<DataImportModel>> getImportStatus(final String importId);
  Future<Result<List<DataImportModel>>> getImportHistory(final String businessId, {final int? limit});
  Future<Result<Map<String, dynamic>>> previewFile(final String filePath, {final int rows = 20});
  Future<Result<List<String>>> getColumnHeaders(final String filePath);
}

class ImportServiceImpl implements ImportService {
  final SupabaseClient _client;

  ImportServiceImpl(this._client);

  @override
  Future<Result<PlatformFile>> pickFile() async {
    return runCatching(() async {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: AppConstants.allowedFileExtensions,
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        throw const FilePickerCancelledException();
      }

      final file = result.files.first;
      if (file.size > AppConstants.maxFileSizeBytes) {
        throw FileTooLargeException(AppConstants.maxFileSizeBytes ~/ (1024 * 1024));
      }

      return file;
    });
  }

  @override
  Future<Result<String>> uploadFile(final PlatformFile file, final String businessId, final String importType) async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = file.extension ?? 'csv';
      final fileName = '${importType}_$timestamp.$extension';
      final path = '$businessId/$fileName';

      final fileBytes = file.bytes ?? (!kIsWeb && file.path != null ? await File(file.path!).readAsBytes() : null);
      if (fileBytes == null) {
        throw const FileUploadException('Could not read file bytes');
      }

      await _client.storage
          .from('business-data')
          .uploadBinary(path, fileBytes, fileOptions: const FileOptions(upsert: true));

      return path;
    });
  }

  @override
  Future<Result<DataImportModel>> createImportRecord({
    required final String businessId,
    required final String fileName,
    required final String filePath,
    required final String importType,
    final Map<String, dynamic>? metadata,
  }) async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();

      final importData = {
        'business_id': businessId,
        'uploaded_by': user.id,
        'file_name': fileName,
        'file_path': filePath,
        'import_type': importType,
        'status': 'pending',
        'import_metadata': metadata ?? {},
      };

      final response = await _client.from('data_imports').insert(importData).select().single();

      return _mapImportJson(response);
    });
  }

  @override
  Future<Result<DataImportModel>> startImport(final String importId, final Map<String, String> columnMapping) async {
    return runCatching(() async {
      // Update import status to processing
      await _client.from('data_imports').update({
        'status': 'processing',
        'import_metadata': {'column_mapping': columnMapping},
      }).eq('id', importId);

      // Invoke Edge Function for processing
      await _client.functions.invoke('data-import', body: {
        'import_id': importId,
        'column_mapping': columnMapping,
      });

      // Get updated import record
      final importResponse = await _client.from('data_imports').select().eq('id', importId).single();
      return _mapImportJson(importResponse);
    });
  }

  @override
  Future<Result<DataImportModel>> getImportStatus(final String importId) async {
    return runCatching(() async {
      final response = await _client.from('data_imports').select().eq('id', importId).single();
      return _mapImportJson(response);
    });
  }

  @override
  Future<Result<List<DataImportModel>>> getImportHistory(final String businessId, {final int? limit}) async {
    return runCatching(() async {
      var query = _client
          .from('data_imports')
          .select()
          .eq('business_id', businessId)
          .order('created_at', ascending: false) as dynamic;

      if (limit != null) {
        query = query.limit(limit) as dynamic;
      }

      final response = await query as List<dynamic>;
      return response
          .map((final row) => _mapImportJson(Map<String, dynamic>.from(row as Map)))
          .toList();
    });
  }

  DataImportModel _mapImportJson(final Map<String, dynamic> row) {
    return DataImportModel(
      id: row['id'] as String,
      businessId: row['business_id'] as String,
      uploadedBy: row['uploaded_by'] as String? ?? '',
      fileName: row['file_name'] as String? ?? '',
      filePath: row['file_path'] as String? ?? '',
      importType: row['import_type'] as String? ?? 'sales_transactions',
      rowCount: row['row_count'] as int? ?? 0,
      successCount: row['success_count'] as int? ?? 0,
      errorCount: row['error_count'] as int? ?? 0,
      warningCount: row['warning_count'] as int? ?? 0,
      status: row['status'] as String? ?? 'pending',
      importMetadata: row['import_metadata'] as Map<String, dynamic>?,
      createdAt: row['created_at'] != null
          ? DateTime.parse(row['created_at'] as String)
          : DateTime.now(),
      completedAt: row['completed_at'] != null
          ? DateTime.parse(row['completed_at'] as String)
          : null,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> previewFile(final String filePath, {final int rows = 20}) async {
    return runCatching(() async {
      final response = await _client.functions.invoke('data-import', body: {
        'action': 'preview',
        'file_path': filePath,
        'rows': rows,
      });

      final payload = response.data;
      if (payload is! Map<String, dynamic>) {
        throw const FileUploadException('Unexpected response from data-import preview');
      }
      return payload;
    });
  }

  @override
  Future<Result<List<String>>> getColumnHeaders(final String filePath) async {
    return runCatching(() async {
      final response = await _client.functions.invoke('data-import', body: {
        'action': 'headers',
        'file_path': filePath,
      });

      final payload = response.data;
      if (payload is! Map<String, dynamic>) {
        throw const FileUploadException('Unexpected response from data-import headers');
      }
      return List<String>.from(payload['headers'] as List<dynamic>? ?? []);
    });
  }
}