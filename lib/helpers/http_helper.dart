String buildPathFromQueryParameters(Map<String, dynamic> queryParameters) {
  var url = '?';

  // Map the query parameters given
  queryParameters.forEach((key, value) {
    if (value is List) {
      url += "$key=${value.join(",")}";
    } else if (value is String) {
      url += '$key=$value';
    } else {
      throw Exception(
        'Each "value" of the map must be one of the following types: '
        '"string", "list"',
      );
    }
    url += '&';
  });

  // Replacing all whitespaces with the URL encoded version
  // (%20 in case of our backend)
  url = url.replaceAll(' ', '%20');

  // Remove the last &
  url = url.substring(0, url.length - 1);

  return url;
}
