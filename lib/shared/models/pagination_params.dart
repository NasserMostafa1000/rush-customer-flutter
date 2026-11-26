import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';

/// Shared pagination request parameters.
class PaginationParams extends Equatable {
  const PaginationParams({
    this.page = AppConstants.defaultPage,
    this.pageSize = AppConstants.defaultPageSize,
  });

  final int page;
  final int pageSize;

  PaginationParams copyWith({int? page, int? pageSize}) {
    return PaginationParams(
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }

  Map<String, dynamic> toQuery() => {
        'page': page,
        'page_size': pageSize,
      };

  @override
  List<Object?> get props => [page, pageSize];
}
