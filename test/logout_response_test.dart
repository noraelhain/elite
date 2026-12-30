import 'package:elite/features/account/data/repos/logout_repo/logout_response.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Expired sessions and successful logout allow local cleanup', () {
    expect(sessionEnded(401, {'status': false}), isTrue);
    expect(sessionEnded(204, null), isTrue);
    expect(sessionEnded(200, ''), isTrue);
    expect(sessionEnded(200, {'status': true}), isTrue);
  });
  test('Redirects, HTML, rejected requests and outages are not success', () {
    expect(sessionEnded(302, ''), isFalse);
    expect(sessionEnded(200, '<html>Login</html>'), isFalse);
    expect(sessionEnded(200, {'status': false}), isFalse);
    expect(sessionEnded(500, null), isFalse);
    expect(sessionEnded(null, null), isFalse);
  });
}
