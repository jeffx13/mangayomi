use crate::api::rhttp::client::RequestClient;
use crate::api::rhttp::error::{RhttpError, RhttpProblem};
use crate::frb_generated::StreamSink;
use flutter_rust_bridge::{frb, DartFnFuture};
use futures_util::StreamExt;
use reqwest::Method;
use tokio_util::sync::CancellationToken;

/// The head of an answer.
pub struct HttpResponse {
    pub status_code: u16,
    pub headers: Vec<(String, String)>,
}

/// What calls one request of `client` off; closing the client does it too.
#[frb(sync)]
pub fn new_cancel_token(client: &RequestClient) -> CancellationToken {
    client.closed.child_token()
}

#[frb(sync)]
pub fn cancel_request(token: &CancellationToken) {
    token.cancel();
}

fn called_off() -> RhttpError {
    RhttpError::new(RhttpProblem::CalledOff, "Request called off")
}

/// Sends a request: `on_response` gets the head of its answer and `body_sink`
/// the rest, `on_error` why there is none or no more of it.
pub async fn send_request(
    client: &RequestClient,
    cancel: &CancellationToken,
    method: String,
    url: String,
    headers: Vec<(String, String)>,
    body: Vec<u8>,
    body_sink: StreamSink<Vec<u8>>,
    on_response: impl Fn(HttpResponse) -> DartFnFuture<()>,
    on_error: impl Fn(RhttpError) -> DartFnFuture<()>,
) {
    let method = match Method::from_bytes(method.as_bytes()) {
        Ok(method) => method,
        Err(e) => return on_error(RhttpError::new(RhttpProblem::Other, e)).await,
    };
    let mut request = client.client.request(method, url).body(body);
    for (name, value) in headers {
        request = request.header(name, value);
    }
    let response = tokio::select! {
        biased;
        _ = cancel.cancelled() => Err(called_off()),
        response = request.send() => response.map_err(RhttpError::of),
    };
    let response = match response {
        Ok(response) => response,
        Err(error) => return on_error(error).await,
    };
    on_response(HttpResponse {
        status_code: response.status().as_u16(),
        headers: response
            .headers()
            .iter()
            .map(|(name, value)| {
                let value = String::from_utf8_lossy(value.as_bytes());
                (name.to_string(), value.into_owned())
            })
            .collect(),
    })
    .await;

    let mut chunks = response.bytes_stream();
    loop {
        let chunk = tokio::select! {
            biased;
            _ = cancel.cancelled() => Some(Err(called_off())),
            chunk = chunks.next() => chunk.map(|chunk| chunk.map_err(RhttpError::of)),
        };
        match chunk {
            // Fails where nobody listens any more.
            Some(Ok(chunk)) => {
                if body_sink.add(chunk.to_vec()).is_err() {
                    return;
                }
            }
            Some(Err(error)) => return on_error(error).await,
            None => return,
        }
    }
}
