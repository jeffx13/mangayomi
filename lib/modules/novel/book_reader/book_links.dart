/// Whether a link a book or web chapter supplies may be handed to the
/// system: web pages and mail, not another app's scheme.
bool opensOutsideApp(Uri uri) =>
    const {'http', 'https', 'mailto'}.contains(uri.scheme.toLowerCase());
