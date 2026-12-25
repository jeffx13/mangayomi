//! `std` WASM host imports (buffer/descriptor management, dates, print, sleep).

use chrono::{DateTime, FixedOffset, NaiveDate, NaiveDateTime, TimeZone, Utc};
use wasmi::{Caller, Linker};

use super::memory;
use super::store::StoredValue;
use super::HostState;

pub(crate) fn print(mut caller: Caller<'_, HostState>, offset: i32, length: i32) {
    if offset < 0 || length < 0 {
        return;
    }
    let Some(mem) = caller.data().memory else { return };
    if let Ok(s) = memory::read_string(mem, &caller, offset, length) {
        if let Some(handler) = &caller.data().print_handler {
            handler(s.clone());
        }
        caller.data_mut().last_print = Some(s);
    }
}

/// Traps like Aidoku's host, carrying the source's last printed line.
pub(crate) fn abort(caller: Caller<'_, HostState>) -> Result<(), wasmi::Error> {
    Err(wasmi::Error::new(
        caller
            .data()
            .last_print
            .clone()
            .unwrap_or_else(|| "source aborted".to_string()),
    ))
}

pub(crate) fn link(linker: &mut Linker<HostState>) -> anyhow::Result<()> {
    linker.func_wrap(
        "std",
        "destroy",
        |mut caller: Caller<'_, HostState>, desc: i32| {
            let was_js = matches!(caller.data().store.get(desc), Some(StoredValue::JsContext));
            let was_webview = matches!(
                caller.data().store.get(desc),
                Some(StoredValue::WebviewContext)
            );
            if was_js || was_webview {
                if let Some(js_h) = caller.data().js_handler.clone() {
                    let tokio_handle = caller.data().tokio_handle.clone();
                    let action = if was_webview {
                        super::host_js::AidokuJsAction::WebviewDestroy
                    } else {
                        super::host_js::AidokuJsAction::DestroyContext
                    };
                    let fut = js_h(super::host_js::AidokuJsRequest {
                        context_id: desc,
                        action,
                        script: String::new(),
                        extra: None,
                    });
                    let _ = tokio_handle.block_on(fut);
                }
            }
            caller.data_mut().store.remove(desc);
        },
    )?;

    linker.func_wrap(
        "std",
        "buffer_len",
        |caller: Caller<'_, HostState>, desc: i32| -> i32 {
            caller
                .data()
                .store
                .as_bytes(desc)
                .map(|b| b.len() as i32)
                .unwrap_or(-1)
        },
    )?;

    linker.func_wrap(
        "std",
        "read_buffer",
        |mut caller: Caller<'_, HostState>, desc: i32, buffer: i32, size: i32| -> i32 {
            let bytes = match caller.data().store.as_bytes(desc) {
                Some(b) => b,
                None => return -1,
            };
            if size as usize > bytes.len() {
                return -2;
            }
            let mem = caller.data().memory.unwrap();
            match memory::write_bytes(mem, &mut caller, buffer, &bytes[..size as usize]) {
                Ok(()) => 0,
                Err(_) => -3,
            }
        },
    )?;

    linker.func_wrap("std", "current_date", |_: Caller<'_, HostState>| -> f64 {
        Utc::now().timestamp_millis() as f64 / 1000.0
    })?;

    linker.func_wrap("std", "utc_offset", |_: Caller<'_, HostState>| -> i32 {
        chrono::Local::now().offset().local_minus_utc()
    })?;

    linker.func_wrap(
        "std",
        "parse_date",
        |caller: Caller<'_, HostState>,
         sptr: i32,
         slen: i32,
         fptr: i32,
         flen: i32,
         _lptr: i32,
         _llen: i32,
         tzptr: i32,
         tzlen: i32|
         -> f64 {
            let mem = caller.data().memory.unwrap();
            let string = match memory::read_string(mem, &caller, sptr, slen) {
                Ok(s) => s,
                Err(_) => return -5.0,
            };
            let format = match memory::read_string(mem, &caller, fptr, flen) {
                Ok(s) => s,
                Err(_) => return -5.0,
            };
            let timezone = if tzptr >= 0 && tzlen > 0 {
                memory::read_string(mem, &caller, tzptr, tzlen).ok()
            } else {
                None
            };
            parse_date(&string, &format, timezone.as_deref()).unwrap_or(-5.0)
        },
    )?;

    linker.func_wrap("std", "print", print)?;
    linker.func_wrap("std", "abort", abort)?;

    linker.func_wrap("std", "sleep", sleep)?;

    linker.func_wrap(
        "std",
        "send_partial_result",
        |caller: Caller<'_, HostState>, value_ptr: i32| {
            send_partial_result(&caller, value_ptr);
        },
    )?;

    Ok(())
}

/// Longest pause one `sleep` call may take, so a source cannot park its thread.
const MAX_SLEEP_SECONDS: i32 = 5;

pub(crate) fn sleep(caller: Caller<'_, HostState>, seconds: i32) {
    let handle = caller.data().tokio_handle.clone();
    handle.block_on(tokio::time::sleep(std::time::Duration::from_secs(
        seconds.clamp(0, MAX_SLEEP_SECONDS) as u64,
    )));
}

pub(crate) fn send_partial_result(caller: &Caller<'_, HostState>, value_ptr: i32) {
    if value_ptr < 0 {
        return;
    }
    let mem = match caller.data().memory {
        Some(m) => m,
        None => return,
    };
    let Ok(length) = memory::read_u32(mem, caller, value_ptr) else {
        return;
    };
    let Ok(data) = memory::read_bytes(mem, caller, value_ptr.wrapping_add(8), (length as i32).wrapping_sub(8)) else {
        return;
    };
    if let Some(handler) = &caller.data().partial_result_handler {
        handler(data);
    }
}

pub(crate) fn store_bytes(caller: &mut Caller<'_, HostState>, bytes: Vec<u8>) -> i32 {
    caller.data_mut().store.store(StoredValue::Bytes(bytes))
}

/// Translates an ICU/Swift date pattern (`yyyy-MM-dd'T'HH:mm`, `d MMM yyyy`)
/// into chrono's strftime syntax.
fn icu_to_chrono(pattern: &str) -> String {
    let chars: Vec<char> = pattern.chars().collect();
    let mut out = String::new();
    let mut i = 0;
    while i < chars.len() {
        let c = chars[i];
        if c == '\'' {
            if chars.get(i + 1) == Some(&'\'') {
                out.push('\'');
                i += 2;
                continue;
            }
            i += 1;
            while i < chars.len() {
                if chars[i] == '\'' {
                    if chars.get(i + 1) == Some(&'\'') {
                        out.push('\'');
                        i += 2;
                        continue;
                    }
                    break;
                }
                if chars[i] == '%' {
                    out.push('%');
                }
                out.push(chars[i]);
                i += 1;
            }
            i += 1;
        } else if c.is_ascii_alphabetic() {
            let n = chars[i..].iter().take_while(|&&x| x == c).count();
            let piece = match (c, n) {
                ('y' | 'u', 2) => "%y",
                ('y' | 'u', _) => "%Y",
                ('M' | 'L', 1 | 2) => "%m",
                ('M' | 'L', 3) => "%b",
                ('M' | 'L', _) => "%B",
                ('d', _) => "%d",
                ('D', _) => "%j",
                ('H', _) => "%H",
                ('h', _) => "%I",
                ('m', _) => "%M",
                ('s', _) => "%S",
                ('S', 3) => "%3f",
                ('S', 6) => "%6f",
                ('S', _) => "%f",
                ('a', _) => "%p",
                ('E', 1..=3) => "%a",
                ('E', _) => "%A",
                ('Z' | 'X' | 'x', 1..=2) => "%z",
                ('Z' | 'X' | 'x', _) => "%:z",
                ('z', _) => "%Z",
                ('G', _) => "",
                _ => {
                    out.extend(std::iter::repeat(c).take(n));
                    ""
                }
            };
            out.push_str(piece);
            i += n;
        } else {
            if c == '%' {
                out.push('%');
            }
            out.push(c);
            i += 1;
        }
    }
    out
}

/// A fixed offset from `UTC`, `GMT+8`, `+0800` or `+08:00`; zone names such as
/// `Asia/Tokyo` need a tz database and read as UTC.
fn parse_offset(tz: &str) -> Option<FixedOffset> {
    let rest = tz.trim().trim_start_matches("UTC").trim_start_matches("GMT");
    let sign = match rest.chars().next()? {
        '+' => 1,
        '-' => -1,
        _ => return None,
    };
    let digits: String = rest[1..].chars().filter(|c| c.is_ascii_digit()).collect();
    let (h, m) = match digits.len() {
        1 | 2 => (digits.parse::<i32>().ok()?, 0),
        4 => (digits[..2].parse::<i32>().ok()?, digits[2..].parse::<i32>().ok()?),
        _ => return None,
    };
    FixedOffset::east_opt(sign * (h * 3600 + m * 60))
}

/// Seconds since the epoch, or None when `string` does not fit `format`. A
/// date without a time reads as midnight, in `timezone` when it names one.
fn parse_date(string: &str, format: &str, timezone: Option<&str>) -> Option<f64> {
    let offset = timezone.and_then(parse_offset).unwrap_or_else(|| FixedOffset::east_opt(0).unwrap());
    let local = |dt: NaiveDateTime| {
        offset
            .from_local_datetime(&dt)
            .single()
            .map(|d| d.timestamp_millis() as f64 / 1000.0)
    };
    let formats = [icu_to_chrono(format), format.to_string()];
    for f in &formats {
        if let Ok(dt) = DateTime::parse_from_str(string, f) {
            return Some(dt.timestamp_millis() as f64 / 1000.0);
        }
        if let Ok(dt) = NaiveDateTime::parse_from_str(string, f) {
            return local(dt);
        }
        if let Ok(d) = NaiveDate::parse_from_str(string, f) {
            return local(d.and_hms_opt(0, 0, 0)?);
        }
    }
    DateTime::parse_from_rfc3339(string)
        .ok()
        .map(|dt| dt.timestamp_millis() as f64 / 1000.0)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn translates_icu_patterns() {
        assert_eq!(icu_to_chrono("yyyy-MM-dd'T'HH:mm:ss"), "%Y-%m-%dT%H:%M:%S");
        assert_eq!(icu_to_chrono("d MMM yyyy"), "%d %b %Y");
        assert_eq!(icu_to_chrono("MMMM d, yyyy 'at' h:mm a"), "%B %d, %Y at %I:%M %p");
    }

    #[test]
    fn date_only_formats_read_as_midnight() {
        assert_eq!(parse_date("2024-03-05", "yyyy-MM-dd", None), Some(1709596800.0));
        assert_eq!(parse_date("5 Mar 2024", "d MMM yyyy", None), Some(1709596800.0));
    }

    #[test]
    fn applies_the_timezone() {
        assert_eq!(
            parse_date("2024-03-05", "yyyy-MM-dd", Some("GMT+8")),
            Some(1709596800.0 - 8.0 * 3600.0)
        );
    }

    #[test]
    fn unreadable_dates_fail() {
        assert_eq!(parse_date("soon", "yyyy-MM-dd", None), None);
    }
}
