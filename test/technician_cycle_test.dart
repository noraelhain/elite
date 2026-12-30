import 'package:elite/features/technical/requests/data/models/assigned_requests_model.dart';
import 'package:elite/features/technical/requests/data/models/technical_request_history.dart';
import 'package:flutter_test/flutter_test.dart';

TechnicalHistoryEntry entry(String? status, TechnicalRequestSource source) =>
    TechnicalHistoryEntry(
      AssignedRequest.fromJson({'id': 9, 'status': status}),
      source,
    );

void main() {
  test('Receipt is distinct from assignment and starting work', () {
    expect(
      entry('assigned_to_technician', TechnicalRequestSource.all).canStart,
      isFalse,
    );
    expect(entry(null, TechnicalRequestSource.received).canStart, isTrue);
    expect(
      entry('started_by_technical', TechnicalRequestSource.started).canStart,
      isFalse,
    );
    expect(
      entry('started_by_technical', TechnicalRequestSource.started).started,
      isTrue,
    );
  });
  test('Suspension does not allow a fresh start or a payment request', () {
    final paused = entry(null, TechnicalRequestSource.suspended);
    expect(paused.suspended, isTrue);
    expect(paused.canStart, isFalse);
    expect(paused.unpaid, isFalse);
    expect(entry('suspended', TechnicalRequestSource.all).suspended, isTrue);
  });
  test(
    'Only unpaid work offers payment and a paid update supersedes stale data',
    () {
      final unpaid = entry('completed_unpaid', TechnicalRequestSource.unpaid);
      expect(unpaid.unpaid, isTrue);
      final paid = entry('completed_paid', TechnicalRequestSource.all);
      final merged = mergeTechnicalHistory({
        unpaid.source: AssignedRequestsModel(requests: [unpaid.request]),
        paid.source: AssignedRequestsModel(requests: [paid.request]),
      });
      expect(merged.single.unpaid, isFalse);
      expect(merged.single.canStart, isFalse);
      expect(merged.single.tab, TechnicalRequestTab.completed);
    },
  );
}
