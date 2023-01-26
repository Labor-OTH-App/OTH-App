String buildPathFromQueryParameters(Map<String, dynamic> queryParameters) {
  var url = '?';

  // Map the query parameters given
  queryParameters.forEach((key, value) {
    if (value is List) {
      url += "$key=${value.join(",")}";
    } else {
      url += "$key=$value";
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
