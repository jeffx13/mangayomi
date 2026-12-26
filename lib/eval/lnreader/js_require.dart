import 'package:flutter_qjs/flutter_qjs.dart';

/// The modules an LNReader plugin asks `require` for.
class JsRequire {
  final JavascriptRuntime runtime;
  JsRequire(this.runtime);

  /// [pluginId] keeps the storage of one plugin apart from the others'.
  void init(String pluginId) {
    runtime.evaluate('''
const require = (package) => {
  switch (package) {
    case "htmlparser2":
        return {Parser: Parser};
    case "cheerio":
        return {load: load};
    case "dayjs":
        return module.exports.dayjs;
    case "urlencode":
        return {encode: urlencode, decode: urldecode};
    case "@libs/fetch":
        return {fetchApi: fetchApi, fetchText: fetchText};
    case "@libs/novelStatus":
        return {NovelStatus: NovelStatus};
    case "@libs/isAbsoluteUrl":
        return {isUrlAbsolute: isUrlAbsolute};
    case "@libs/filterInputs":
        return {
          FilterTypes: FilterTypes,
          isPickerValue: isPickerValue,
          isCheckboxValue: isCheckboxValue,
          isSwitchValue: isSwitchValue,
          isTextValue: isTextValue,
          isXCheckboxValue: isXCheckboxValue
        };
    case "@libs/pluginError":
        // Plugins bundle their own copy and fall back to it when this is empty.
        return undefined;
    case "@libs/defaultCover":
        return {defaultCover: 'https://raw.githubusercontent.com/LNReader/lnreader-plugins/refs/heads/master/public/static/coverNotAvailable.webp'};
    case "@libs/storage":
        if (!globalThis._lnStorage) globalThis._lnStorage = {};
        const pId = "$pluginId";
        const getStoreKey = (k) => pId + "_DB_" + k;
        const kept = (key) =>
          sendMessage("ln_storage_get", JSON.stringify([key])) ?? undefined;
        return {
          storage: {
            get: (key, raw) => {
              const fullKey = getStoreKey(key);
              const item = globalThis._lnStorage[fullKey];
              if (item !== undefined) {
                if (item.expires && Date.now() > item.expires) {
                  delete globalThis._lnStorage[fullKey];
                  return undefined;
                }
                return raw ? item : item.value;
              }
              try {
                const fromDart = sendMessage("ln_storage_get", JSON.stringify([key]));
                if (fromDart !== undefined && fromDart !== null) {
                  return raw ? { created: new Date(), value: fromDart } : fromDart;
                }
              } catch (_) {}
              if (typeof extension !== "undefined" && extension && extension.pluginSettings && extension.pluginSettings[key]) {
                const defVal = extension.pluginSettings[key].value;
                if (defVal !== undefined) {
                  return raw ? { created: new Date(), value: defVal } : defVal;
                }
              }
              return undefined;
            },
            set: (key, value, expires) => {
              const fullKey = getStoreKey(key);
              let exp = expires;
              if (exp instanceof Date) exp = exp.getTime();
              globalThis._lnStorage[fullKey] = {
                created: new Date(),
                value: value,
                expires: exp
              };
              try {
                sendMessage("ln_storage_set", JSON.stringify([key, value, typeof exp === "number" ? exp : null]));
              } catch (_) {}
            },
            delete: (key) => {
              delete globalThis._lnStorage[getStoreKey(key)];
              try {
                sendMessage("ln_storage_delete", JSON.stringify([key]));
              } catch (_) {}
            },
            clearAll: () => {
              const prefix = pId + "_DB_";
              Object.keys(globalThis._lnStorage).forEach(k => {
                if (k.startsWith(prefix)) delete globalThis._lnStorage[k];
              });
              try {
                sendMessage("ln_storage_clear", "[]");
              } catch (_) {}
            },
            getAllKeys: () => {
              const prefix = pId + "_DB_";
              const keys = Object.keys(globalThis._lnStorage)
                .filter(k => k.startsWith(prefix))
                .map(k => k.replace(prefix, ''));
              return [...new Set(
                keys.concat(sendMessage("ln_storage_keys", "[]") ?? []))];
            }
          },
          localStorage: { get: () => kept("_LocalStorage") },
          sessionStorage: { get: () => kept("_SessionStorage") }
        };
    default:
        return new Proxy({}, {
          get: (_, key) => {
            if (typeof key !== "string" || key === "then" || key === "__esModule") return undefined;
            throw new Error("Unsupported module " + package);
          }
        });
  }
};
''');
  }
}
