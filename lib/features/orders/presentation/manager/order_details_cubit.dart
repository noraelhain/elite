import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repos/order_details_repo.dart';
import 'order_details_state.dart';

class OrderDetailsCubit extends Cubit<OrderDetailsState> {
  final OrderDetailsRepo repo;
  OrderDetailsCubit({required this.repo}) : super(OrderDetailsInitial());
  bool _fetching = false;

  Future<void> load(int orderId, {bool silent = false}) async {
    if (_fetching || isClosed) return;
    _fetching = true;
    try {
      if (!silent) emit(OrderDetailsLoading());
      final result = await repo.getDetails(orderId);
      if (isClosed) return;
      result.fold((failure) {
        if (!silent) emit(OrderDetailsFailure(failure));
      }, (model) => emit(OrderDetailsSuccess(model)));
    } finally {
      _fetching = false;
    }
  }
}
