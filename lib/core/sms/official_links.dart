/// Web sites the banks and wallets themselves print in their receipts.
library;

const _hosts = [
  'cbe.com.et', 'cbe.et', 'combanketh.et', // Commercial Bank of Ethiopia
  'ethiotelecom.et', // telebirr
  'awashbank.com',
  'bankofabyssinia.com',
  'dashensuperapp.com', 'dashenbanksc.com',
];

/// True when [url] is on a bank's own site. A sender name can be faked, so any other link is opened
/// only after a warning.
bool isOfficialLink(String url) {
  final u = Uri.tryParse(url);
  if (u == null || u.scheme != 'https' || u.userInfo.isNotEmpty) return false;
  final h = u.host.toLowerCase();
  return _hosts.any((o) => h == o || h.endsWith('.$o'));
}
