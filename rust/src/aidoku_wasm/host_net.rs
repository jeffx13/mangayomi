//! `net` imports. Requests go through a Dart callback, so the app's HTTP stack
//! (interceptors, DoH, Cloudflare, proxy) serves them.

use std::collections::{HashMap, VecDeque};
use std::sync::Arc;
use std::time::{Duration, Instant};

use flutter_rust_bridge::DartFnFuture;
use wasmi::{Caller, Linker};

use super::memory;
use super::store::StoredValue;
use super::HostState;

/// Request data handed to the Dart callback.
#[derive(Debug, Clone)]
pub(crate) struct NetRequestData {
    pub method: String,
    pub url: String,
    pub headers: HashMap<String, String>,
    pub body: Option<Vec<u8>>,
    pub timeout_ms: u64,
}

/// Response data returned by the Dart callback.
#[derive(Debug, Clone, Default)]
pub(crate) struct NetResponseData {
    pub status_code: u16,
    pub headers: HashMap<String, String>,
    pub body: Vec<u8>,
    /// Set when the Dart side failed to complete the request (network error,
    /// timeout, etc.); mirrors `NetRequest.responseError` in the Dart engine.
    pub error: Option<String>,
}

/// At most `permits` requests started in any `period`.
pub(crate) struct RateLimit {
    permits: usize,
    period: Duration,
    sent: VecDeque<Instant>,
}

impl RateLimit {
    /// None for numbers that limit nothing. `unit` is Aidoku's TimeUnit.
    fn new(permits: i32, period: i32, unit: i32) -> Option<Self> {
        let unit = match unit {
            1 => 60,
            2 => 3600,
            _ => 1,
        };
        (permits > 0 && period > 0).then(|| Self {
            permits: permits as usize,
            period: Duration::from_secs(period as u64 * unit),
            sent: VecDeque::new(),
        })
    }

    /// How many of `wanted` requests may start now, waiting for at least one.
    fn take(&mut self, wanted: usize) -> usize {
        loop {
            let now = Instant::now();
            while self.sent.front().is_some_and(|t| now - *t >= self.period) {
                self.sent.pop_front();
            }
            let free = (self.permits - self.sent.len()).min(wanted);
            if free > 0 {
                self.sent.extend(std::iter::repeat_n(now, free));
                return free;
            }
            // The source's own thread: nothing else waits on it.
            std::thread::sleep(self.period - (now - self.sent[0]));
        }
    }
}

pub(crate) type RequestHandler =
    Arc<dyn Fn(NetRequestData) -> DartFnFuture<NetResponseData> + Send + Sync>;

#[derive(Debug, Clone, Copy)]
pub(crate) enum NetMethod {
    Get,
    Post,
    Put,
    Head,
    Delete,
}
impl NetMethod {
    fn from_value(v: i32) -> Self {
        match v {
            1 => Self::Post,
            2 => Self::Put,
            3 => Self::Head,
            4 => Self::Delete,
            _ => Self::Get,
        }
    }
    fn as_str(&self) -> &'static str {
        match self {
            Self::Get => "GET",
            Self::Post => "POST",
            Self::Put => "PUT",
            Self::Head => "HEAD",
            Self::Delete => "DELETE",
        }
    }
}

pub(crate) struct NetRequestState {
    pub(crate) method: NetMethod,
    pub(crate) url: Option<String>,
    pub(crate) headers: HashMap<String, String>,
    pub(crate) body: Option<Vec<u8>>,
    pub(crate) timeout: Duration,
    pub(crate) response: Option<NetResponseData>,
}

impl NetRequestState {
    fn new(method: NetMethod) -> Self {
        Self {
            method,
            url: None,
            headers: HashMap::new(),
            body: None,
            timeout: Duration::from_secs(60),
            response: None,
        }
    }
}

pub(crate) fn link(linker: &mut Linker<HostState>) -> anyhow::Result<()> {
    linker.func_wrap(
        "net",
        "init",
        |mut caller: Caller<'_, HostState>, method: i32| -> i32 {
            let req = NetRequestState::new(NetMethod::from_value(method));
            caller.data_mut().store.store(StoredValue::NetRequest(req))
        },
    )?;

    linker.func_wrap(
        "net",
        "set_url",
        |mut caller: Caller<'_, HostState>, desc: i32, ptr: i32, len: i32| -> i32 {
            let url = match memory::read_string(caller.data().memory.unwrap(), &caller, ptr, len) {
                Ok(s) => s,
                Err(_) => return -4,
            };
            match caller.data_mut().store.get_mut(desc) {
                Some(StoredValue::NetRequest(req)) => {
                    req.url = Some(url);
                    0
                }
                _ => -1,
            }
        },
    )?;

    linker.func_wrap(
        "net",
        "set_header",
        |mut caller: Caller<'_, HostState>,
         desc: i32,
         kptr: i32,
         klen: i32,
         vptr: i32,
         vlen: i32|
         -> i32 {
            let mem = caller.data().memory.unwrap();
            let key = match memory::read_string(mem, &caller, kptr, klen) {
                Ok(s) => s,
                Err(_) => return -2,
            };
            let value = match memory::read_string(mem, &caller, vptr, vlen) {
                Ok(s) => s,
                Err(_) => return -2,
            };
            match caller.data_mut().store.get_mut(desc) {
                Some(StoredValue::NetRequest(req)) => {
                    req.headers.insert(key, value);
                    0
                }
                _ => -1,
            }
        },
    )?;

    linker.func_wrap(
        "net",
        "set_body",
        |mut caller: Caller<'_, HostState>, desc: i32, ptr: i32, len: i32| -> i32 {
            let bytes = match memory::read_bytes(caller.data().memory.unwrap(), &caller, ptr, len) {
                Ok(b) => b,
                Err(_) => return -2,
            };
            match caller.data_mut().store.get_mut(desc) {
                Some(StoredValue::NetRequest(req)) => {
                    req.body = Some(bytes);
                    0
                }
                _ => -1,
            }
        },
    )?;

    linker.func_wrap(
        "net",
        "set_timeout",
        |mut caller: Caller<'_, HostState>, desc: i32, seconds: f64| -> i32 {
            match caller.data_mut().store.get_mut(desc) {
                Some(StoredValue::NetRequest(req)) => {
                    req.timeout = Duration::from_millis((seconds * 1000.0) as u64);
                    0
                }
                _ => -1,
            }
        },
    )?;

    linker.func_wrap(
        "net",
        "set_rate_limit",
        |mut caller: Caller<'_, HostState>, permits: i32, period: i32, unit: i32| {
            caller.data_mut().rate_limit = RateLimit::new(permits, period, unit);
        },
    )?;

    linker.func_wrap(
        "net",
        "send",
        |mut caller: Caller<'_, HostState>, desc: i32| -> i32 { send_one(&mut caller, desc) },
    )?;

    linker.func_wrap(
        "net",
        "send_all",
        |mut caller: Caller<'_, HostState>, ptr: i32, len: i32| -> i32 {
            let mem = caller.data().memory.unwrap();
            let count = (len as usize).min(1024);
            let mut descriptors = Vec::with_capacity(count);
            for i in 0..count {
                match memory::read_i32(mem, &caller, ptr.wrapping_add((i as i32) * 4)) {
                    Ok(d) => descriptors.push(d),
                    Err(_) => return -1,
                }
            }
            let mut prepared = Vec::new();
            let mut first_error = 0;
            for d in descriptors {
                match prepare_request(&caller, d) {
                    Ok(request) => prepared.push((d, request)),
                    Err(code) => {
                        if first_error == 0 {
                            first_error = code;
                        }
                    }
                }
            }
            let handler = caller.data().request_handler.clone();
            let handle = caller.data().tokio_handle.clone();
            let mut responses = Vec::with_capacity(prepared.len());
            let mut rest = &prepared[..];
            while !rest.is_empty() {
                let count = match &mut caller.data_mut().rate_limit {
                    Some(limit) => limit.take(rest.len()),
                    None => rest.len(),
                };
                let (now, later) = rest.split_at(count);
                responses.extend(handle.block_on(futures_util::future::join_all(
                    now.iter().map(|(_, request)| handler(request.clone())),
                )));
                rest = later;
            }
            for ((d, _), response) in prepared.iter().zip(responses) {
                let code = store_response(&mut caller, *d, response);
                if code != 0 && first_error == 0 {
                    first_error = code;
                }
            }
            first_error
        },
    )?;

    linker.func_wrap(
        "net",
        "data_len",
        |caller: Caller<'_, HostState>, desc: i32| -> i32 {
            match caller.data().store.get(desc) {
                Some(StoredValue::NetRequest(req)) => req
                    .response
                    .as_ref()
                    .map(|r| r.body.len() as i32)
                    .unwrap_or(-1),
                _ => -1,
            }
        },
    )?;

    linker.func_wrap(
        "net",
        "read_data",
        |mut caller: Caller<'_, HostState>, desc: i32, buf: i32, size: i32| -> i32 {
            let bytes = match caller.data_mut().store.get_mut(desc) {
                Some(StoredValue::NetRequest(req)) => match &mut req.response {
                    Some(r) => std::mem::take(&mut r.body),
                    None => return -1,
                },
                _ => return -1,
            };
            let size = (size as usize).min(bytes.len());
            let mem = caller.data().memory.unwrap();
            let result = memory::write_bytes(mem, &mut caller, buf, &bytes[..size]);
            if let Some(StoredValue::NetRequest(req)) = caller.data_mut().store.get_mut(desc) {
                if let Some(r) = &mut req.response {
                    r.body = bytes;
                }
            }
            match result {
                Ok(()) => 0,
                Err(_) => -3,
            }
        },
    )?;

    linker.func_wrap(
        "net",
        "get_image",
        |mut caller: Caller<'_, HostState>, desc: i32| -> i32 {
            let bytes = match caller.data().store.get(desc) {
                Some(StoredValue::NetRequest(req)) => match &req.response {
                    Some(r) => r.body.clone(),
                    None => return -5,
                },
                _ => return -5,
            };
            caller.data_mut().store.store(StoredValue::Bytes(bytes))
        },
    )?;

    linker.func_wrap(
        "net",
        "get_status_code",
        |caller: Caller<'_, HostState>, desc: i32| -> i32 {
            match caller.data().store.get(desc) {
                Some(StoredValue::NetRequest(req)) => req
                    .response
                    .as_ref()
                    .map(|r| r.status_code as i32)
                    .unwrap_or(-1),
                _ => -1,
            }
        },
    )?;

    linker.func_wrap(
        "net",
        "get_url",
        |mut caller: Caller<'_, HostState>, desc: i32| -> i32 {
            let url = match caller.data().store.get(desc) {
                Some(StoredValue::NetRequest(req)) => req.url.clone(),
                _ => None,
            };
            match url {
                Some(u) => caller
                    .data_mut()
                    .store
                    .store(StoredValue::Bytes(u.into_bytes())),
                None => -5,
            }
        },
    )?;

    linker.func_wrap(
        "net",
        "get_header",
        |mut caller: Caller<'_, HostState>, desc: i32, kptr: i32, klen: i32| -> i32 {
            let key = match memory::read_string(caller.data().memory.unwrap(), &caller, kptr, klen)
            {
                Ok(s) => s,
                Err(_) => return -5,
            };
            let value = match caller.data().store.get(desc) {
                Some(StoredValue::NetRequest(req)) => req
                    .response
                    .as_ref()
                    .and_then(|r| r.headers.iter().find(|(k, _)| k.eq_ignore_ascii_case(&key)))
                    .map(|(_, v)| v.clone()),
                _ => None,
            };
            match value {
                Some(v) => caller
                    .data_mut()
                    .store
                    .store(StoredValue::Bytes(v.into_bytes())),
                None => -5,
            }
        },
    )?;

    linker.func_wrap(
        "net",
        "html",
        |mut caller: Caller<'_, HostState>, desc: i32| -> i32 {
            let (response, base_url) = match caller.data().store.get(desc) {
                Some(StoredValue::NetRequest(req)) => (
                    req.response.as_ref().map(|r| {
                        let content_type = r
                            .headers
                            .iter()
                            .find(|(k, _)| k.eq_ignore_ascii_case("content-type"))
                            .map(|(_, v)| v.clone());
                        (r.body.clone(), content_type)
                    }),
                    req.url.clone(),
                ),
                _ => (None, None),
            };
            let (bytes, content_type) = match response {
                Some(r) => r,
                None => return -5,
            };
            let text = decode_html(&bytes, content_type.as_deref());
            super::host_html::store_document(&mut caller, &text, base_url)
        },
    )?;

    Ok(())
}

fn prepare_request(caller: &Caller<'_, HostState>, desc: i32) -> Result<NetRequestData, i32> {
    match caller.data().store.get(desc) {
        Some(StoredValue::NetRequest(req)) => {
            let url = req.url.clone().ok_or(-9)?;
            Ok(NetRequestData {
                method: req.method.as_str().to_string(),
                url,
                headers: req.headers.clone(),
                body: req.body.clone(),
                timeout_ms: req.timeout.as_millis() as u64,
            })
        }
        _ => Err(-1),
    }
}

fn store_response(caller: &mut Caller<'_, HostState>, desc: i32, response: NetResponseData) -> i32 {
    let cause = response.error.clone();
    let (code, url) = match caller.data_mut().store.get_mut(desc) {
        Some(StoredValue::NetRequest(req)) => {
            let code = if response.error.is_some() { -3 } else { 0 };
            req.response = Some(response);
            (code, req.url.clone())
        }
        _ => return -1,
    };
    if let Some(cause) = cause {
        let host = url
            .as_deref()
            .and_then(|u| url::Url::parse(u).ok())
            .and_then(|u| u.host_str().map(str::to_string));
        caller.data_mut().last_error = Some(match host {
            Some(host) => format!("{host}: {cause}"),
            None => cause,
        });
    }
    code
}

fn send_one(caller: &mut Caller<'_, HostState>, desc: i32) -> i32 {
    let request_data = match prepare_request(caller, desc) {
        Ok(r) => r,
        Err(code) => return code,
    };
    if let Some(limit) = &mut caller.data_mut().rate_limit {
        limit.take(1);
    }
    let handler = caller.data().request_handler.clone();
    let handle = caller.data().tokio_handle.clone();
    let response = handle.block_on(handler(request_data));
    store_response(caller, desc, response)
}

/// Decodes a page by the charset its headers declare, then by a `<meta>` in
/// its first kilobyte, and as UTF-8 when neither names one.
fn decode_html(bytes: &[u8], content_type: Option<&str>) -> String {
    let encoding = content_type
        .and_then(charset_label)
        .or_else(|| charset_label(&String::from_utf8_lossy(&bytes[..bytes.len().min(1024)])))
        .and_then(|label| encoding_rs::Encoding::for_label(label.as_bytes()))
        .unwrap_or(encoding_rs::UTF_8);
    encoding.decode(bytes).0.into_owned()
}

fn charset_label(text: &str) -> Option<String> {
    let lower = text.to_ascii_lowercase();
    let rest = &lower[lower.find("charset")? + "charset".len()..];
    let rest = rest.trim_start().strip_prefix('=')?.trim_start();
    let rest = rest.trim_start_matches(['"', '\'']);
    let end = rest
        .find(|c: char| !(c.is_ascii_alphanumeric() || matches!(c, '-' | '_' | ':' | '.')))
        .unwrap_or(rest.len());
    (end > 0).then(|| rest[..end].to_string())
}

#[cfg(test)]
mod tests {
    use super::{decode_html, RateLimit};

    #[test]
    fn requests_wait_for_their_turn() {
        assert!(RateLimit::new(0, 1, 0).is_none());
        assert_eq!(RateLimit::new(5, 2, 1).unwrap().period.as_secs(), 120);
        let mut limit = RateLimit::new(2, 1, 0).unwrap();
        limit.period = std::time::Duration::from_millis(100);
        let started = std::time::Instant::now();
        assert_eq!(limit.take(5), 2);
        assert_eq!(limit.take(3), 2);
        assert!(started.elapsed() >= limit.period);
    }

    #[test]
    fn header_charset_decodes_gbk() {
        let (bytes, _, _) = encoding_rs::GBK.encode("漫画");
        assert_eq!(decode_html(&bytes, Some("text/html; charset=GBK")), "漫画");
    }

    #[test]
    fn meta_charset_decodes_shift_jis() {
        let (body, _, _) = encoding_rs::SHIFT_JIS.encode("<meta charset=\"shift_jis\">マンガ");
        assert!(decode_html(&body, Some("text/html")).ends_with("マンガ"));
    }

    #[test]
    fn undeclared_charset_is_utf8() {
        assert_eq!(decode_html("é".as_bytes(), None), "é");
    }
}
