/// Never another app's scheme, whatever a book or chapter links to.
bool opensOutsideApp(Uri uri) =>
    const {'http', 'https', 'mailto'}.contains(uri.scheme.toLowerCase());
