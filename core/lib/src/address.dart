/// Turns what a rep typed into the address of the office, or null when it is not
/// one we can use safely.
///
/// `https` works anywhere. Plain `http` sends the sign-in and the sales readable
/// to anyone on the way, so it is accepted only inside a local network.
Uri? officeAddress(String typed) {
  var text = typed.trim();
  if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
  if (!text.contains('://')) text = '${_isLocal(text.split(RegExp('[:/]')).first) ? 'http' : 'https'}://$text';
  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty || uri.userInfo.isNotEmpty || uri.hasQuery || uri.hasFragment) return null;
  if (uri.scheme != 'https' && !(uri.scheme == 'http' && _isLocal(uri.host))) return null;
  final path = uri.path.endsWith('/') ? uri.path.substring(0, uri.path.length - 1) : uri.path;
  return uri.replace(path: path);
}

bool _isLocal(String host) {
  if (host == 'localhost' || host.endsWith('.local')) return true;
  final parts = host.split('.').map(int.tryParse).toList();
  if (parts.length != 4 || parts.any((p) => p == null || p < 0 || p > 255)) return false;
  final [a!, b!, _, _] = parts;
  return a == 10 || a == 127 || (a == 192 && b == 168) || (a == 172 && b >= 16 && b <= 31);
}
