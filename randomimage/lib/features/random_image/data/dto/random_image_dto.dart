class RandomImageDto {
  final String url;
  const RandomImageDto({required this.url});

  factory RandomImageDto.fromJson(Map<String, dynamic> json) =>
      RandomImageDto(url: json['url'] as String);

  Map<String, dynamic> toJson() => {'url': url};
}
