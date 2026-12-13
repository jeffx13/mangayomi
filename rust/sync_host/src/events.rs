//! What the host tells its owner about devices it turned away, on standard
//! error: a phone that cannot sync leaves no other trace on the host.
//!
//! One line per address and reason a minute, so a device that keeps
//! retrying does not fill a log.

use std::collections::HashMap;
use std::net::IpAddr;
use std::sync::Mutex;
use std::time::{Duration, Instant};

const REPEAT_AFTER: Duration = Duration::from_secs(60);
const MAX_TRACKED: usize = 256;

#[derive(Default)]
pub(crate) struct Refusals {
    last: Mutex<HashMap<(IpAddr, &'static str), Instant>>,
}

impl Refusals {
    /// Reports [reason] for [peer], unless it did a minute ago or less.
    pub(crate) fn note(&self, peer: IpAddr, reason: &'static str) {
        if self.should_report(peer, reason, Instant::now()) {
            eprintln!("sync host: turned away {}: {reason}", peer.to_canonical());
        }
    }

    fn should_report(&self, peer: IpAddr, reason: &'static str, now: Instant) -> bool {
        let mut last = self.last.lock().unwrap();
        if last.len() >= MAX_TRACKED {
            last.retain(|_, at| now.duration_since(*at) < REPEAT_AFTER);
        }
        match last.get(&(peer, reason)) {
            Some(at) if now.duration_since(*at) < REPEAT_AFTER => false,
            _ => {
                last.insert((peer, reason), now);
                true
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_reason_is_reported_once_a_minute_per_address() {
        let refusals = Refusals::default();
        let a: IpAddr = "192.168.1.5".parse().unwrap();
        let b: IpAddr = "192.168.1.6".parse().unwrap();
        let start = Instant::now();

        assert!(refusals.should_report(a, "no", start));
        assert!(!refusals.should_report(a, "no", start + Duration::from_secs(30)));
        assert!(refusals.should_report(a, "other", start));
        assert!(refusals.should_report(b, "no", start));
        assert!(refusals.should_report(a, "no", start + Duration::from_secs(61)));
    }
}
