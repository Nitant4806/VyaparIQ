import '../../core/errors/failure.dart';
import '../../data/models/analytics_model.dart';
import '../../data/repositories/analytics_repository.dart';

abstract class AnalyticsService {
  Future<Result<SalesAnalyticsModel>> calculateSalesAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    final DateTime? previousStartDate,
    final DateTime? previousEndDate,
  });
  
  Future<Result<ProductAnalyticsModel>> calculateProductAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    final int? limit,
  });
  
  Future<Result<ProfitabilityAnalyticsModel>> calculateProfitability({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  });
  
  Future<Result<BusinessHighlightsModel>> generateHighlights({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  });
  
  Future<Result<List<TimeComparisonModel>>> generateTimeComparisons({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  });
  
  Future<Result<DashboardDataModel>> generateDashboardData(final String businessId);
}

class AnalyticsServiceImpl implements AnalyticsService {
  final AnalyticsRepository _repository;
  
  AnalyticsServiceImpl(this._repository);
  
  @override
  Future<Result<SalesAnalyticsModel>> calculateSalesAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    final DateTime? previousStartDate,
    final DateTime? previousEndDate,
  }) async {
    return _repository.getSalesAnalytics(
      businessId: businessId,
      startDate: startDate,
      endDate: endDate,
      previousStartDate: previousStartDate,
      previousEndDate: previousEndDate,
    );
  }
  
  @override
  Future<Result<ProductAnalyticsModel>> calculateProductAnalytics({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
    final int? limit,
  }) async {
    return _repository.getProductAnalytics(
      businessId: businessId,
      startDate: startDate,
      endDate: endDate,
      limit: limit,
    );
  }
  
  @override
  Future<Result<ProfitabilityAnalyticsModel>> calculateProfitability({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async {
    return _repository.getProfitabilityAnalytics(
      businessId: businessId,
      startDate: startDate,
      endDate: endDate,
    );
  }
  
  @override
  Future<Result<BusinessHighlightsModel>> generateHighlights({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async {
    return _repository.getBusinessHighlights(
      businessId: businessId,
      startDate: startDate,
      endDate: endDate,
    );
  }
  
  @override
  Future<Result<List<TimeComparisonModel>>> generateTimeComparisons({
    required final String businessId,
    required final DateTime startDate,
    required final DateTime endDate,
  }) async {
    return _repository.getTimeComparisons(
      businessId: businessId,
      startDate: startDate,
      endDate: endDate,
    );
  }
  
  @override
  Future<Result<DashboardDataModel>> generateDashboardData(final String businessId) async {
    return _repository.getDashboardData(businessId);
  }
}