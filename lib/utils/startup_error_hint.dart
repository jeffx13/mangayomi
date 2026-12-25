/// In English: it shows before the language setting has loaded.
String? startupErrorHint(String error) {
  // libmdbx refuses a volume exported over NFS, where macOS asks every
  // operation for a read flag it does not pass.
  if (error.contains('MdbxError (15)') ||
      error.contains('Block device required')) {
    return 'The disk holding Tabiyomi\'s data is shared over NFS, and its '
        'database cannot open on a shared disk. Stop sharing that disk '
        '(remove it from /etc/exports, or run "sudo nfsd disable" if nothing '
        'else needs it), then open Tabiyomi again.';
  }
  if (error.contains('MdbxError (13)') || error.contains('Permission denied')) {
    return 'Tabiyomi is not allowed to open its data folder. Check that '
        'your user owns that folder and can write to it, then open '
        'Tabiyomi again.';
  }
  return null;
}
