/// For a provider whose screen shows its failure with a "Try again".
///
/// Riverpod re-runs a failed provider ten times by itself, and reports it as
/// loading until the last one: the customer would watch a spinner for over
/// half a minute before the message.
Duration? noAutoRetry(int retryCount, Object error) => null;
