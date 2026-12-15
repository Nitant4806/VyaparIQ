import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/errors/app_exceptions.dart';
import '../../core/errors/failure.dart';

abstract class PdfService {
  Future<Result<String>> generateReportPdf({
    required final String reportId,
    required final String businessId,
    required final String businessName,
    required final String reportName,
    required final String periodStart,
    required final String periodEnd,
    required final Map<String, dynamic> reportContent,
    final String? logoPath,
  });
  Future<Result<String>> getSignedPdfUrl(final String pdfPath, {final int expiresIn = 3600});
  Future<Result<void>> downloadPdf(final String pdfPath, final String localPath);
}

class PdfServiceImpl implements PdfService {
  final SupabaseClient _client;

  PdfServiceImpl(this._client);

  @override
  Future<Result<String>> generateReportPdf({
    required final String reportId,
    required final String businessId,
    required final String businessName,
    required final String reportName,
    required final String periodStart,
    required final String periodEnd,
    required final Map<String, dynamic> reportContent,
    final String? logoPath,
  }) async {
    return runCatching(() async {
      final response = await _client.functions.invoke('pdf-generation', body: {
        'report_id': reportId,
        'business_id': businessId,
        'business_name': businessName,
        'report_name': reportName,
        'period_start': periodStart,
        'period_end': periodEnd,
        'report_content': reportContent,
        'business_logo_path': logoPath,
      });

      final payload = response.data;
      if (payload is! Map<String, dynamic> || payload['pdf_path'] is! String) {
        throw const ServerException('PDF service did not return a valid pdf_path');
      }
      return payload['pdf_path'] as String;
    });
  }

  @override
  Future<Result<String>> getSignedPdfUrl(final String pdfPath, {final int expiresIn = 3600}) async {
    return runCatching(() async {
      final signedUrl = await _client.storage
          .from('reports')
          .createSignedUrl(pdfPath, expiresIn);
      return signedUrl;
    });
  }

  @override
  Future<Result<void>> downloadPdf(final String pdfPath, final String localPath) async {
    return runCatching(() async {
      final bytes = await _client.storage
          .from('reports')
          .download(pdfPath);
      if (!kIsWeb && localPath.isNotEmpty) {
        await File(localPath).writeAsBytes(bytes);
      }
    });
  }
}