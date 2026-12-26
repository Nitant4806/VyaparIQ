import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exceptions.dart';
import '../../core/errors/failure.dart';
import '../models/insight_model.dart';
import '../models/report_model.dart';

abstract class ReportRepository {
  Future<Result<List<ReportModel>>> getReports({
    final String? businessId,
    final String? status,
    final String? reportType,
  });
  
  Future<Result<ReportModel>> getReportById(final String id);
  Future<Result<ReportModel>> createReport(final ReportModel report);
  Future<Result<ReportModel>> updateReport(final String id, final Map<String, dynamic> updates);
  Future<Result<void>> deleteReport(final String id);
  Future<Result<ReportModel>> publishReport(final String id);
  Future<Result<ReportModel>> archiveReport(final String id);
  Future<Result<ReportVersionModel>> saveDraftContent({
    required final String reportId,
    required final ReportContentModel content,
  });
  Future<Result<ReportVersionModel>> createVersion(final ReportVersionModel version);
  Future<Result<List<ReportVersionModel>>> getVersions(final String reportId);
  Future<Result<ReportModel>> getLatestPublishedReport(final String businessId);
  Future<Result<List<InsightModel>>> getInsights({
    final String? businessId,
    final String? reportId,
    final String? status,
  });
  Future<Result<InsightModel>> createInsight(final InsightModel insight);
  Future<Result<InsightModel>> updateInsight(final String id, final Map<String, dynamic> updates);
  Future<Result<List<RecommendationModel>>> getRecommendations({
    final String? businessId,
    final String? reportId,
    final String? status,
  });
  Future<Result<RecommendationModel>> createRecommendation(final RecommendationModel recommendation);
  Future<Result<RecommendationModel>> updateRecommendation(final String id, final Map<String, dynamic> updates);
  Future<Result<RecommendationModel>> updateRecommendationAction({
    required final String id,
    required final String status,
    final String? note,
  });
}

class ReportRepositoryImpl implements ReportRepository {
  final SupabaseClient _client;
  
  ReportRepositoryImpl(this._client);
  
@override
  Future<Result<List<ReportModel>>> getReports({
    final String? businessId,
    final String? status,
    final String? reportType,
  }) async {
    return runCatching(() async {
      var query = _client
          .from('reports')
          .select('*, versions:report_versions(*)');
      
      if (businessId != null) {
        query = query.eq('business_id', businessId);
      }

      if (status != null) query = query.eq('status', status);
      if (reportType != null) query = query.eq('report_type', reportType);

      final response = await query.order('created_at', ascending: false);
      return response.map(_mapReportJson).toList();
    });
  }

  @override
  Future<Result<ReportModel>> getReportById(final String id) async {
    return runCatching(() async {
      final response = await _client
          .from('reports')
          .select('*, versions:report_versions(*)')
          .eq('id', id)
          .maybeSingle();

      if (response == null) {
        throw const ReportNotFoundException();
      }

      return _mapReportJson(response);
    });
  }

  @override
  Future<Result<ReportModel>> createReport(final ReportModel report) async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();

      final reportData = _reportToRow(report)
        ..['created_by'] = user.id
        ..['created_at'] = DateTime.now().toIso8601String()
        ..['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('reports')
          .insert(reportData)
          .select()
          .single();

      return _mapReportJson(response);
    });
  }

  @override
  Future<Result<ReportModel>> updateReport(final String id, final Map<String, dynamic> updates) async {
    return runCatching(() async {
      final snakeUpdates = _camelToSnake(updates);
      snakeUpdates['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('reports')
          .update(snakeUpdates)
          .eq('id', id)
          .select()
          .single();

      return _mapReportJson(response);
    });
  }
  
  @override
  Future<Result<void>> deleteReport(final String id) async {
    return runCatching(() async {
      await _client.from('reports').delete().eq('id', id);
    });
  }
  
  @override
  Future<Result<ReportModel>> publishReport(final String id) async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();

      final rpcRes = await _client.rpc('publish_report_rpc', params: {'p_report_id': id});
      if (rpcRes is! Map<String, dynamic>) {
        throw const ServerException('publish_report_rpc returned an unexpected response.');
      }

      await _createReportNotification(rpcRes['business_id'] as String, rpcRes['id'] as String);

      return _mapReportJson(rpcRes);
    });
  }

  @override
  Future<Result<ReportModel>> archiveReport(final String id) async {
    return runCatching(() async {
      final response = await _client
          .from('reports')
          .update({
            'status': 'archived',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id)
          .select()
          .single();

      return _mapReportJson(response);
    });
  }

  @override
  Future<Result<ReportVersionModel>> saveDraftContent({
    required final String reportId,
    required final ReportContentModel content,
  }) async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();

      final contentJson = _normalizeContentJson(jsonDecode(jsonEncode(content.toJson())) as Map<String, dynamic>);

      final existing = await _client
          .from('report_versions')
          .select()
          .eq('report_id', reportId)
          .order('version_number', ascending: false)
          .limit(1)
          .maybeSingle();

      if (existing != null) {
        final updated = await _client
            .from('report_versions')
            .update({'report_content': contentJson})
            .eq('id', existing['id'] as String)
            .select()
            .single();
        return _mapVersionJson(updated);
      }

      final inserted = await _client
          .from('report_versions')
          .insert({
            'report_id': reportId,
            'version_number': 1,
            'report_content': contentJson,
            'revision_reason': 'Initial draft',
            'created_by': user.id,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();
      return _mapVersionJson(inserted);
    });
  }

  @override
  Future<Result<ReportVersionModel>> createVersion(final ReportVersionModel version) async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();

      // Get current version number
      final existingVersions = await _client
          .from('report_versions')
          .select('version_number')
          .eq('report_id', version.reportId)
          .order('version_number', ascending: false)
          .limit(1);

      final nextVersion = (existingVersions.isNotEmpty
          ? (existingVersions.first['version_number'] as int) + 1
          : 1);

      final versionData = _versionToRow(version)
        ..['version_number'] = nextVersion
        ..['created_by'] = user.id
        ..['created_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('report_versions')
          .insert(versionData)
          .select()
          .single();

      // Update report current version
      await _client
          .from('reports')
          .update({'current_version': nextVersion, 'updated_at': DateTime.now().toIso8601String()})
          .eq('id', version.reportId);

      return _mapVersionJson(response);
    });
  }

  @override
  Future<Result<List<ReportVersionModel>>> getVersions(final String reportId) async {
    return runCatching(() async {
      final response = await _client
          .from('report_versions')
          .select()
          .eq('report_id', reportId)
          .order('version_number', ascending: false);

      return response.map(_mapVersionJson).toList();
    });
  }

  @override
  Future<Result<ReportModel>> getLatestPublishedReport(final String businessId) async {
    return runCatching(() async {
      final response = await _client
          .from('reports')
          .select('*, versions:report_versions(*)')
          .eq('business_id', businessId)
          .eq('status', 'published')
          .order('published_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) {
        throw const ReportNotFoundException();
      }

      return _mapReportJson(response);
    });
  }
  
@override
  Future<Result<List<InsightModel>>> getInsights({
    final String? businessId,
    final String? reportId,
    final String? status,
  }) async {
    return runCatching(() async {
      var query = _client
          .from('insights')
          .select();
      
      if (businessId != null) {
        query = query.eq('business_id', businessId);
      }

      if (reportId != null) query = query.eq('report_id', reportId);
      if (status != null) query = query.eq('status', status);

      final response = await query.order('created_at', ascending: false);
      return response.map(_mapInsightJson).toList();
    });
  }

  @override
  Future<Result<InsightModel>> createInsight(final InsightModel insight) async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();

      final insightData = _insightToRow(insight)
        ..['created_by'] = user.id
        ..['created_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('insights')
          .insert(insightData)
          .select()
          .single();

      return _mapInsightJson(response);
    });
  }

  @override
  Future<Result<InsightModel>> updateInsight(final String id, final Map<String, dynamic> updates) async {
    return runCatching(() async {
      final snakeUpdates = _camelToSnake(updates)..remove('updated_at');

      final response = await _client
          .from('insights')
          .update(snakeUpdates)
          .eq('id', id)
          .select()
          .single();

      return _mapInsightJson(response);
    });
  }

  @override
  Future<Result<List<RecommendationModel>>> getRecommendations({
    final String? businessId,
    final String? reportId,
    final String? status,
  }) async {
    return runCatching(() async {
      var query = _client
          .from('recommendations')
          .select();
      
      if (businessId != null) {
        query = query.eq('business_id', businessId);
      }

      if (reportId != null) query = query.eq('report_id', reportId);
      if (status != null) query = query.eq('status', status);

      final response = await query.order('created_at', ascending: false);
      return response.map(_mapRecommendationJson).toList();
    });
  }

  @override
  Future<Result<RecommendationModel>> createRecommendation(final RecommendationModel recommendation) async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();

      final recData = _recommendationToRow(recommendation)
        ..['created_by'] = user.id
        ..['created_at'] = DateTime.now().toIso8601String()
        ..['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('recommendations')
          .insert(recData)
          .select()
          .single();

      return _mapRecommendationJson(response);
    });
  }

  @override
  Future<Result<RecommendationModel>> updateRecommendation(final String id, final Map<String, dynamic> updates) async {
    return runCatching(() async {
      final snakeUpdates = _camelToSnake(updates);
      snakeUpdates['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('recommendations')
          .update(snakeUpdates)
          .eq('id', id)
          .select()
          .single();

      return _mapRecommendationJson(response);
    });
  }

  @override
  Future<Result<RecommendationModel>> updateRecommendationAction({
    required final String id,
    required final String status,
    final String? note,
  }) async {
    return runCatching(() async {
      final user = _client.auth.currentUser;
      if (user == null) throw const SessionExpiredException();

      final rpcRes = await _client.rpc(
        'update_recommendation_action_rpc',
        params: {
          'p_recommendation_id': id,
          'p_new_status': status,
          if (note != null && note.trim().isNotEmpty) 'p_note': note.trim(),
        },
      );

      if (rpcRes is! Map<String, dynamic>) {
        throw const ServerException('Unexpected response updating recommendation action.');
      }

      return _mapRecommendationJson(rpcRes);
    });
  }
  
Future<void> _createReportNotification(final String businessId, final String reportId) async {
    try {
      // Get shopkeeper user for this business
      final membership = await _client
          .from('business_memberships')
          .select('user_id')
          .eq('business_id', businessId)
          .eq('role', 'owner')
          .eq('status', 'active')
          .maybeSingle();

      if (membership != null) {
        await _client.from('notifications').insert({
          'user_id': membership['user_id'],
          'business_id': businessId,
          'title': 'New Report Published',
          'message': 'A new monthly report is available for your business',
          'notification_type': 'report_published',
          'metadata': {'report_id': reportId},
        });
      }
    } catch (_) {
      // Ignore notification errors
    }
  }

  ReportModel _mapReportJson(final Map<String, dynamic> json) {
    final mapped = Map<String, dynamic>.from(json);
    final rawVersions = mapped['versions'] as List<dynamic>?;
    if (rawVersions != null && rawVersions.isNotEmpty) {
      final versionMaps = rawVersions
          .map((final v) => _prepareVersionMap(Map<String, dynamic>.from(v as Map)))
          .toList()
        ..sort((final a, final b) =>
            ((b['version_number'] as num?)?.toInt() ?? 0)
                .compareTo((a['version_number'] as num?)?.toInt() ?? 0));
      mapped['versions'] = versionMaps;

      final currentVer = (mapped['current_version'] as num?)?.toInt();
      final selectedVersion = currentVer != null
          ? versionMaps.firstWhere(
              (final v) => (v['version_number'] as num?)?.toInt() == currentVer,
              orElse: () => versionMaps.first,
            )
          : versionMaps.first;
      if (selectedVersion['report_content'] is Map) {
        mapped['content'] = selectedVersion['report_content'];
      }
    }
    return ReportModel.fromJson(mapped);
  }

  Map<String, dynamic> _prepareVersionMap(final Map<String, dynamic> raw) {
    final versionMap = Map<String, dynamic>.from(raw);
    final rawContent = versionMap['report_content'];
    if (rawContent is Map) {
      versionMap['report_content'] = _normalizeContentJson(Map<String, dynamic>.from(rawContent));
    } else {
      versionMap['report_content'] = _normalizeContentJson(const {});
    }
    return versionMap;
  }

  Map<String, dynamic> _normalizeContentJson(final Map<String, dynamic> rawContent) {
    return <String, dynamic>{
      ...rawContent,
      'kpis': (rawContent['kpis'] as List<dynamic>?) ?? const <dynamic>[],
      'charts': (rawContent['charts'] as List<dynamic>?) ?? const <dynamic>[],
      'insights': (rawContent['insights'] as List<dynamic>?) ?? const <dynamic>[],
      'recommendations': (rawContent['recommendations'] as List<dynamic>?) ?? const <dynamic>[],
    };
  }

  ReportVersionModel _mapVersionJson(final Map<String, dynamic> json) {
    return ReportVersionModel.fromJson(_prepareVersionMap(json));
  }

  InsightModel _mapInsightJson(final Map<String, dynamic> json) {
    return InsightModel.fromJson(json);
  }

  RecommendationModel _mapRecommendationJson(final Map<String, dynamic> json) {
    return RecommendationModel.fromJson(json);
  }

  Map<String, dynamic> _reportToRow(final ReportModel report) {
    return {
      if (report.id.isNotEmpty) 'id': report.id,
      'business_id': report.businessId,
      'report_name': report.reportName,
      'report_type': report.reportType,
      'period_start': report.periodStart.toIso8601String().split('T').first,
      'period_end': report.periodEnd.toIso8601String().split('T').first,
      'status': report.status,
      'current_version': report.currentVersion,
      if (report.publishedAt != null) 'published_at': report.publishedAt!.toIso8601String(),
      'created_by': report.createdBy,
      'created_at': report.createdAt.toIso8601String(),
      'updated_at': report.updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> _versionToRow(final ReportVersionModel version) {
    final encodedContent = _normalizeContentJson(
      jsonDecode(jsonEncode(version.reportContent.toJson())) as Map<String, dynamic>,
    );
    return {
      if (version.id.isNotEmpty) 'id': version.id,
      'report_id': version.reportId,
      'version_number': version.versionNumber,
      'report_content': encodedContent,
      if (version.pdfFilePath != null) 'pdf_file_path': version.pdfFilePath,
      if (version.revisionReason != null) 'revision_reason': version.revisionReason,
      'created_by': version.createdBy,
      'created_at': version.createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> _insightToRow(final InsightModel insight) {
    return {
      if (insight.id.isNotEmpty) 'id': insight.id,
      'business_id': insight.businessId,
      if (insight.reportId != null) 'report_id': insight.reportId,
      'title': insight.title,
      'description': insight.description,
      if (insight.evidence != null) 'evidence': insight.evidence,
      if (insight.confidence != null) 'confidence': insight.confidence,
      'status': insight.status,
      if (insight.createdBy != null) 'created_by': insight.createdBy,
      'created_at': insight.createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> _recommendationToRow(final RecommendationModel rec) {
    return {
      if (rec.id.isNotEmpty) 'id': rec.id,
      'business_id': rec.businessId,
      if (rec.reportId != null) 'report_id': rec.reportId,
      'title': rec.title,
      'description': rec.description,
      if (rec.businessProblem != null) 'business_problem': rec.businessProblem,
      if (rec.proposedAction != null) 'proposed_action': rec.proposedAction,
      if (rec.expectedOutcome != null) 'expected_outcome': rec.expectedOutcome,
      'priority': rec.priority,
      if (rec.successMetric != null) 'success_metric': rec.successMetric,
      if (rec.startDate != null) 'start_date': rec.startDate!.toIso8601String().split('T').first,
      if (rec.endDate != null) 'end_date': rec.endDate!.toIso8601String().split('T').first,
      'status': rec.status,
      if (rec.outcome != null) 'outcome': rec.outcome,
      if (rec.createdBy != null) 'created_by': rec.createdBy,
      'created_at': rec.createdAt.toIso8601String(),
      'updated_at': rec.updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> _camelToSnake(final Map<String, dynamic> input) {
    final result = <String, dynamic>{};
    input.forEach((final key, final value) {
      final snakeKey = key.replaceAllMapped(RegExp('[A-Z]'), (final m) => '_${m.group(0)!.toLowerCase()}');
      result[snakeKey] = value;
    });
    return result;
  }
}