use std::{
    collections::HashMap,
    net::{IpAddr, SocketAddr},
    sync::Arc,
};

use crate::api::rhttp::error::{RhttpError, RhttpProblem};
use chrono::Duration;
use flutter_rust_bridge::{frb, DartFnFuture};
use reqwest::dns::{Addrs, Name, Resolve, Resolving};
use reqwest::redirect::Policy;
pub use tokio_util::sync::CancellationToken;

pub struct ClientSettings {
    /// For the whole request, connecting included.
    pub timeout: Option<Duration>,
    pub connect_timeout: Option<Duration>,
    /// Goes past the system's proxy too.
    pub no_proxy: bool,
    pub max_redirects: u32,
    /// False takes any certificate.
    pub verify_certificates: bool,
    pub dns: Option<DnsSettings>,
}

type Resolver = Arc<dyn Fn(String) -> DartFnFuture<Vec<String>> + Send + Sync>;

/// How names become addresses.
#[frb(opaque)]
pub enum DnsSettings {
    /// These hosts as given, the others by the system.
    Addresses(HashMap<String, Vec<String>>),
    Resolver(Resolver),
}

#[frb(sync)]
pub fn dns_of_addresses(addresses: HashMap<String, Vec<String>>) -> DnsSettings {
    DnsSettings::Addresses(addresses)
}

#[frb(sync)]
pub fn dns_of_resolver(
    resolver: impl Fn(String) -> DartFnFuture<Vec<String>> + 'static + Send + Sync,
) -> DnsSettings {
    DnsSettings::Resolver(Arc::new(resolver))
}

/// Port 0 stands for the scheme's own.
fn socket_addresses(ips: Vec<String>) -> Vec<SocketAddr> {
    ips.iter()
        .filter_map(|ip| ip.parse::<IpAddr>().ok())
        .map(|ip| SocketAddr::new(ip, 0))
        .collect()
}

struct DartResolver(Resolver);

impl Resolve for DartResolver {
    fn resolve(&self, name: Name) -> Resolving {
        let found = (self.0)(name.as_str().to_owned());
        Box::pin(async move {
            let addresses: Addrs = Box::new(socket_addresses(found.await).into_iter());
            Ok(addresses)
        })
    }
}

#[frb(opaque)]
pub struct RequestClient {
    pub(crate) client: reqwest::Client,

    /// Calls off what this client has open.
    pub(crate) closed: CancellationToken,
}

/// Bundled Mozilla roots: the platform verifier needs an Android `Context` Flutter
/// never gives Rust, and the first request panics.
fn webpki_tls_config() -> Result<rustls::ClientConfig, RhttpError> {
    let mut roots = rustls::RootCertStore::empty();
    roots.extend(webpki_roots::TLS_SERVER_ROOTS.iter().cloned());

    // Reuse whichever provider is already installed rather than installing a
    // second one; fall back to the one compiled in when nothing has yet.
    let provider = rustls::crypto::CryptoProvider::get_default()
        .cloned()
        .unwrap_or_else(|| std::sync::Arc::new(rustls::crypto::aws_lc_rs::default_provider()));

    let mut config = rustls::ClientConfig::builder_with_provider(provider)
        .with_safe_default_protocol_versions()
        .map_err(|e| RhttpError::new(RhttpProblem::Other, format!("TLS setup failed: {e:?}")))?
        .with_root_certificates(roots)
        .with_no_client_auth();
    // reqwest offers no protocols for a config made outside it, so no HTTP/2.
    config.alpn_protocols = vec![b"h2".to_vec(), b"http/1.1".to_vec()];
    Ok(config)
}

#[frb(sync)]
pub fn create_client(settings: ClientSettings) -> Result<RequestClient, RhttpError> {
    let mut client = reqwest::Client::builder()
        // One HTTP/2 connection carries all of a site's requests, and the pool
        // keeps a dead one for as long as they keep coming: only a ping ends it.
        .http2_keep_alive_interval(std::time::Duration::from_secs(15))
        .redirect(match settings.max_redirects {
            0 => Policy::none(),
            max => Policy::limited(max as usize),
        });
    client = if settings.verify_certificates {
        client.use_preconfigured_tls(webpki_tls_config()?)
    } else {
        client.danger_accept_invalid_certs(true)
    };
    if settings.no_proxy {
        client = client.no_proxy();
    }
    if let Some(timeout) = settings.timeout.and_then(|timeout| timeout.to_std().ok()) {
        client = client.timeout(timeout);
    }
    if let Some(timeout) = settings
        .connect_timeout
        .and_then(|timeout| timeout.to_std().ok())
    {
        client = client.connect_timeout(timeout);
    }
    match settings.dns {
        Some(DnsSettings::Addresses(addresses)) => {
            for (host, ips) in addresses {
                client = client.resolve_to_addrs(&host, &socket_addresses(ips));
            }
        }
        Some(DnsSettings::Resolver(resolver)) => {
            client = client.dns_resolver(Arc::new(DartResolver(resolver)));
        }
        None => {}
    }
    Ok(RequestClient {
        client: client.build().map_err(RhttpError::of)?,
        closed: CancellationToken::new(),
    })
}

#[frb(sync)]
pub fn close_client(client: &RequestClient) {
    client.closed.cancel();
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Read;

    fn settings() -> ClientSettings {
        ClientSettings {
            timeout: None,
            connect_timeout: None,
            no_proxy: true,
            max_redirects: 5,
            verify_certificates: true,
            dns: None,
        }
    }

    #[test]
    fn the_bundled_root_store_is_not_empty() {
        // If webpki-roots ever ships an empty set, every HTTPS request fails
        // closed and this is the cheapest place to notice.
        let config = webpki_tls_config().expect("config should build");
        assert!(config.crypto_provider().cipher_suites.len() > 0);
        assert!(!webpki_roots::TLS_SERVER_ROOTS.is_empty());
    }

    #[test]
    fn both_kinds_of_address_are_read() {
        let ips = ["1.1.1.1", "2620:fe::fe", "not one"].map(String::from);
        let read: Vec<_> = socket_addresses(ips.to_vec())
            .iter()
            .map(|address| address.to_string())
            .collect();
        assert_eq!(read, ["1.1.1.1:0", "[2620:fe::fe]:0"]);
    }

    /// Needs the network: `cargo test -- --ignored https`.
    #[tokio::test]
    #[ignore]
    async fn a_real_https_request_succeeds() {
        let client = create_client(settings()).unwrap().client;
        let response = client.get("https://github.com").send().await;
        assert!(response.is_ok(), "request failed: {:?}", response.err());
    }

    #[tokio::test]
    async fn the_hello_offers_http2() {
        let server = std::net::TcpListener::bind("127.0.0.1:0").unwrap();
        let url = format!("https://{}/", server.local_addr().unwrap());
        let hello = std::thread::spawn(move || {
            let mut bytes = vec![0; 16384];
            let read = server.accept().unwrap().0.read(&mut bytes).unwrap();
            bytes.truncate(read);
            bytes
        });
        let client = create_client(settings()).unwrap().client;
        let _ = client.get(url).send().await;
        let hello = hello.join().unwrap();
        let offered = b"\x02h2\x08http/1.1";
        assert!(hello.windows(offered.len()).any(|w| w == offered));
    }
}
