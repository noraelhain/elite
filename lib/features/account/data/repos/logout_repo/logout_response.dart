// A rejected token already represents a signed-out session.
bool sessionEnded(int? code, Object? body) {
  if (code == 401 || code == 204) return true;
  if (code == null || code < 200 || code >= 300) return false;
  if (body == null || (body is String && body.trim().isEmpty)) return true;
  return body is Map && body['status'] == true;
}
