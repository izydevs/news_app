/// Categories supported by the GNews top-headlines endpoint.
enum NewsCategory {
  general('General'),
  world('World'),
  nation('India'),
  business('Business'),
  technology('Tech'),
  entertainment('Entertainment'),
  sports('Sports'),
  science('Science'),
  health('Health');

  const NewsCategory(this.label);
  final String label;
}
