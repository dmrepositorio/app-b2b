class ConnectCheckout {
  ConnectCheckout({
    required this.url,
    required this.apiKey,
    this.itsDevelopment = false,
  });

  final String url;
  final String apiKey;
  final bool itsDevelopment;
}
