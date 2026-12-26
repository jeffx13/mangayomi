use std::error::Error;

#[derive(Clone, Debug)]
pub enum RhttpProblem {
    CalledOff,
    TimedOut,
    Redirects,
    Certificate,
    Connection,
    Other,
}

/// Why a request got no answer, or only a part of one.
#[derive(Clone, Debug)]
pub struct RhttpError {
    pub problem: RhttpProblem,
    pub detail: String,
}

impl RhttpError {
    pub(crate) fn new(problem: RhttpProblem, detail: impl ToString) -> Self {
        RhttpError {
            problem,
            detail: detail.to_string(),
        }
    }

    pub(crate) fn of(error: reqwest::Error) -> Self {
        // The cause in its debug form: it says more.
        let detail = match error.source() {
            Some(cause) => format!("{cause:?}"),
            None => format!("{error:?}"),
        };
        let problem = if error.is_redirect() {
            RhttpProblem::Redirects
        } else if error.is_timeout() {
            RhttpProblem::TimedOut
        } else if detail.contains("InvalidCertificate") {
            // reqwest tells it apart only by its text.
            RhttpProblem::Certificate
        } else if error.is_connect() {
            RhttpProblem::Connection
        } else {
            RhttpProblem::Other
        };
        RhttpError { problem, detail }
    }
}
