class Trip {
  final String id;
  final String status;
  final String title;
  final TripDates dates;
  final List<Participant> participants;
  final int unfinishedTasks;
  final String coverImage;

  const Trip({
    required this.id,
    required this.status,
    required this.title,
    required this.dates,
    required this.participants,
    required this.unfinishedTasks,
    required this.coverImage,
  });

  Trip copyWith({
    String? id,
    String? status,
    String? title,
    TripDates? dates,
    List<Participant>? participants,
    int? unfinishedTasks,
    String? coverImage,
  }) {
    return Trip(
      id: id ?? this.id,
      status: status ?? this.status,
      title: title ?? this.title,
      dates: dates ?? this.dates,
      participants: participants ?? this.participants,
      unfinishedTasks: unfinishedTasks ?? this.unfinishedTasks,
      coverImage: coverImage ?? this.coverImage,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Trip &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              status == other.status &&
              title == other.title &&
              dates == other.dates &&
              participants == other.participants &&
              unfinishedTasks == other.unfinishedTasks &&
              coverImage == other.coverImage;

  @override
  int get hashCode =>
      id.hashCode ^
      status.hashCode ^
      title.hashCode ^
      dates.hashCode ^
      participants.hashCode ^
      unfinishedTasks.hashCode ^
      coverImage.hashCode;

  @override
  String toString() {
    return 'Trip{id: $id, status: $status, title: $title, dates: $dates, participants: $participants, unfinishedTasks: $unfinishedTasks, coverImage: $coverImage}';
  }
}

class TripDates {
  final String start;
  final String end;

  const TripDates({
    required this.start,
    required this.end,
  });

  TripDates copyWith({
    String? start,
    String? end,
  }) {
    return TripDates(
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is TripDates &&
              runtimeType == other.runtimeType &&
              start == other.start &&
              end == other.end;

  @override
  int get hashCode => start.hashCode ^ end.hashCode;

  @override
  String toString() {
    return 'TripDates{start: $start, end: $end}';
  }
}

class Participant {
  final String name;
  final String avatarUrl;

  const Participant({
    required this.name,
    required this.avatarUrl,
  });

  Participant copyWith({
    String? name,
    String? avatarUrl,
  }) {
    return Participant(
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Participant &&
              runtimeType == other.runtimeType &&
              name == other.name &&
              avatarUrl == other.avatarUrl;

  @override
  int get hashCode => name.hashCode ^ avatarUrl.hashCode;

  @override
  String toString() {
    return 'Participant{name: $name, avatarUrl: $avatarUrl}';
  }
}