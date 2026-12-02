import '../../../../core/result/result.dart';
import '../entities/member_overview.dart';

/// The whole member list for the Members screen.
abstract interface class MemberDirectoryRepository {
  Future<Result<List<MemberOverview>>> list();
}
