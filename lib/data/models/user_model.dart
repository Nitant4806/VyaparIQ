import 'package:freezed_annotation/freezed_annotation.dart';
import '../../core/constants/app_constants.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required final String id,
    required final String fullName,
    required final DateTime createdAt, required final DateTime updatedAt, final String? email,
    final String? phone,
    @Default(AppConstants.roleShopkeeper) final String role,
    @Default('active') final String accountStatus,
  }) = _UserModel;
  
  factory UserModel.fromJson(final Map<String, dynamic> json) => _$UserModelFromJson(json);
}

extension UserModelX on UserModel {
  bool get isAdmin => role == AppConstants.roleAdmin;
  bool get isShopkeeper => role == AppConstants.roleShopkeeper;
  bool get isActive => accountStatus == 'active';
  
  String get displayName => fullName;
  
  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return parts.first[0].toUpperCase();
  }
}