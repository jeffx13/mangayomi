import 'package:http/http.dart' as http;

/// The URL after redirects, which only a streamed response knows.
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
