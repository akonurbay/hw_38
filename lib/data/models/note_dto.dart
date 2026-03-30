class NoteDto {
  final String? id;
  final String? title;
  final String? content;

  NoteDto({this.id, this.title, this.content});

  factory NoteDto.fromMap(Map<String, dynamic> map) {
    return NoteDto(
      id: map['id'] as String?,
      title: map['title'] as String?,
      content: map['content'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'content': content,
  };
}
