import 'package:http/http.dart' as http;

/// The URL a response was served from after redirects. A buffered
/// [http.Response] only carries the request as sent, so read this from the
/// streamed response.
Uri responseUrl(http.BaseResponse response) => switch (response) {
  http.BaseResponseWithUrl(:final url) => url,
  _ => response.request!.url,
};

/// Sends [request] and returns the buffered response with the URL it ended on.
Future<(http.Response, Uri)> sendFollowing(
  http.Client client,
  http.BaseRequest request,
) async {
  final streamed = await client.send(request);
  final url = responseUrl(streamed);
  return (await http.Response.fromStream(streamed), url);
}
