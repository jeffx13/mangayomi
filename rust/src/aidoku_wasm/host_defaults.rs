//! `defaults` imports: each source's settings, kept under "sourceKey.key".

use std::collections::HashMap;
use std::sync::Mutex;

use once_cell::sync::Lazy;
use wasmi::{Caller, Linker};

use super::memory;
use super::postcard::{PostcardReader, PostcardWriter};
use super::store::StoredValue;
use super::HostState;

#[derive(Debug, Clone)]
pub(crate) enum DefaultValue {
    Bool(bool),
    Int(i32),
    Float(f32),
    Str(String),
    StrList(Vec<String>),
    Bytes(Vec<u8>),
}

static SETTINGS: Lazy<Mutex<HashMap<String, DefaultValue>>> = Lazy::new(|| Mutex::new(HashMap::new()));

pub(crate) fn set_value(key: &str, value: Option<DefaultValue>) {
    let mut map = SETTINGS.lock().unwrap();
    match value {
        Some(v) => {
            map.insert(key.to_string(), v);
        }
        None => {
            map.remove(key);
        }
    }
}

/// Separates the items of a list value sent from Dart (type 5).
pub(crate) const LIST_SEPARATOR: char = '\u{1f}';

/// Begins the message that tells Dart of a `defaults.set`; no source's print
/// reaches Dart, so none can be taken for one.
const SAVED: &str = "\u{1}defaults";

/// `marker RS type RS key RS value`, in the types of [set_setting_from_string].
fn saved_message(key: &str, value: Option<&DefaultValue>) -> String {
    let (value_type, text) = match value {
        None => (0, String::new()),
        Some(DefaultValue::Bool(b)) => (1, b.to_string()),
        Some(DefaultValue::Int(i)) => (2, i.to_string()),
        Some(DefaultValue::Float(f)) => (3, f.to_string()),
        Some(DefaultValue::Str(s)) => (4, s.clone()),
        Some(DefaultValue::StrList(list)) => (5, list.join(&LIST_SEPARATOR.to_string())),
        Some(DefaultValue::Bytes(bytes)) => (6, bytes.iter().map(|b| format!("{b:02x}")).collect()),
    };
    format!("{SAVED}\u{1e}{value_type}\u{1e}{key}\u{1e}{text}")
}

/// Type 0 removes the key; a value that does not parse for its type leaves
/// the stored one alone.
pub(crate) fn set_setting_from_string(key: &str, value_type: i32, value: &str) {
    let val = match value_type {
        0 => None,
        1 => Some(DefaultValue::Bool(value == "true" || value == "1")),
        2 => match value.parse::<i64>() {
            Ok(n) => Some(DefaultValue::Int(n.clamp(i32::MIN as i64, i32::MAX as i64) as i32)),
            Err(_) => return,
        },
        3 => match value.parse::<f32>() {
            Ok(f) => Some(DefaultValue::Float(f)),
            Err(_) => return,
        },
        4 => Some(DefaultValue::Str(value.to_string())),
        5 => Some(DefaultValue::StrList(
            value
                .split(LIST_SEPARATOR)
                .filter(|item| !item.is_empty())
                .map(str::to_string)
                .collect(),
        )),
        6 => match (0..value.len())
            .step_by(2)
            .map(|i| value.get(i..i + 2).and_then(|pair| u8::from_str_radix(pair, 16).ok()))
            .collect()
        {
            Some(bytes) => Some(DefaultValue::Bytes(bytes)),
            None => return,
        },
        _ => return,
    };
    set_value(key, val);
}

fn get_value(namespace: &str, key: &str) -> Option<DefaultValue> {
    let map = SETTINGS.lock().unwrap();
    map.get(&format!("{namespace}.{key}")).cloned()
}

pub(crate) fn link(linker: &mut Linker<HostState>) -> anyhow::Result<()> {
    linker.func_wrap(
        "defaults",
        "get",
        |mut caller: Caller<'_, HostState>, key_ptr: i32, len: i32| -> i32 {
            if key_ptr < 0 || len < 0 {
                return -1;
            }
            let mem = caller.data().memory.unwrap();
            let key = match memory::read_string(mem, &caller, key_ptr, len) {
                Ok(s) => s,
                Err(_) => return -1,
            };
            let ns = caller.data().source_key.clone();
            let value = match get_value(&ns, &key) {
                Some(v) => v,
                None => return -2,
            };
            let mut w = PostcardWriter::new();
            match value {
                DefaultValue::Bool(b) => w.write_bool(b),
                DefaultValue::Int(i) => w.write_i32(i),
                DefaultValue::Float(f) => w.write_f32(f),
                DefaultValue::Str(s) => w.write_string(&s),
                DefaultValue::StrList(list) => w.write_list(&list, |w, s| w.write_string(s)),
                DefaultValue::Bytes(bytes) => {
                    return caller.data_mut().store.store(StoredValue::Bytes(bytes));
                }
            }
            caller.data_mut().store.store(StoredValue::Bytes(w.into_bytes()))
        },
    )?;

    linker.func_wrap(
        "defaults",
        "set",
        |caller: Caller<'_, HostState>, key_ptr: i32, len: i32, value_kind: i32, value_ptr: i32| -> i32 {
            if key_ptr < 0 || len < 0 {
                return -1;
            }
            let mem = caller.data().memory.unwrap();
            let key = match memory::read_string(mem, &caller, key_ptr, len) {
                Ok(s) => s,
                Err(_) => return -1,
            };
            let get_data = || -> anyhow::Result<Vec<u8>> {
                let len = memory::read_u32(mem, &caller, value_ptr)?;
                Ok(memory::read_bytes(mem, &caller, value_ptr.wrapping_add(8), (len as i32).wrapping_sub(8))?)
            };
            let value = match value_kind {
                0 => get_data().ok().map(DefaultValue::Bytes),
                1 => get_data()
                    .ok()
                    .and_then(|d| PostcardReader::new(&d).read_bool().ok().map(DefaultValue::Bool)),
                2 => get_data()
                    .ok()
                    .and_then(|d| PostcardReader::new(&d).read_i32().ok().map(DefaultValue::Int)),
                3 => get_data()
                    .ok()
                    .and_then(|d| PostcardReader::new(&d).read_f32().ok().map(DefaultValue::Float)),
                4 => get_data().ok().and_then(|d| {
                    let mut r = PostcardReader::new(&d);
                    r.read_string().ok().map(DefaultValue::Str)
                }),
                5 => get_data().ok().and_then(|d| {
                    let mut r = PostcardReader::new(&d);
                    r.read_list(|r| r.read_string()).ok().map(DefaultValue::StrList)
                }),
                _ => None,
            };
            let full = format!("{}.{key}", caller.data().source_key);
            let message = saved_message(&full, value.as_ref());
            set_value(&full, value);
            if let Some(saved) = &caller.data().defaults_handler {
                saved(message);
            }
            0
        },
    )?;

    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn lists_keep_commas_and_big_ints_clamp() {
        let sep = LIST_SEPARATOR;
        set_setting_from_string("t.genres", 5, &format!("Action, Adventure{sep}Drama"));
        set_setting_from_string("t.big", 2, "3000000000");
        set_setting_from_string("t.keep", 2, "7");
        set_setting_from_string("t.keep", 2, "not a number");
        let map = SETTINGS.lock().unwrap();
        match &map["t.genres"] {
            DefaultValue::StrList(v) => assert_eq!(v, &["Action, Adventure", "Drama"]),
            other => panic!("{other:?}"),
        }
        assert!(matches!(map["t.big"], DefaultValue::Int(i32::MAX)));
        assert!(matches!(map["t.keep"], DefaultValue::Int(7)));
    }

    #[test]
    fn a_saved_value_reads_back_as_it_was() {
        let message = saved_message("t.blob", Some(&DefaultValue::Bytes(vec![0, 255, 16])));
        assert_eq!(message, "\u{1}defaults\u{1e}6\u{1e}t.blob\u{1e}00ff10");
        set_setting_from_string("t.blob", 6, "00ff10");
        assert!(matches!(&SETTINGS.lock().unwrap()["t.blob"], DefaultValue::Bytes(b) if *b == [0, 255, 16]));
    }
}
