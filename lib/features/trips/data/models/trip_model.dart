import '../../domain/entities/trip.dart';

class TripModel {
  final String id;
  final String status;
  final String title;
  final TripDatesModel dates;
  final List<ParticipantModel> participants;
  final int unfinishedTasks;
  final String coverImage;

  const TripModel({
    required this.id,
    required this.status,
    required this.title,
    required this.dates,
    required this.participants,
    required this.unfinishedTasks,
    required this.coverImage,
  });

  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      id: json['id'].toString(),
      status: json['status'].toString(),
      title: json['title'] .toString().toString(),
      dates: TripDatesModel.fromJson(json['dates'] as Map<String, dynamic>),
      participants: (json['participants'] as List<dynamic>? ?? [])
          .map((e) => ParticipantModel.fromJson(e as Map<String, dynamic>))
          .toList(),

      unfinishedTasks: json['unfinished_tasks'] as int,
      coverImage: json['cover_image'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
      'title': title,
      'dates': dates.toJson(),
      'participants': participants.map((e) => e.toJson()).toList(),
      'unfinished_tasks': unfinishedTasks,
      'cover_image': coverImage,
    };
  }

  Trip toEntity() {
    return Trip(
      id: id,
      status: status,
      title: title,
      dates: dates.toEntity(),
      participants: participants.map((p) => p.toEntity()).toList(),
      unfinishedTasks: unfinishedTasks,
      coverImage: coverImage,
    );
  }

  TripModel copyWith({
    String? id,
    String? status,
    String? title,
    TripDatesModel? dates,
    List<ParticipantModel>? participants,
    int? unfinishedTasks,
    String? coverImage,
  }) {
    return TripModel(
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
          other is TripModel &&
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
    return 'TripModel{id: $id, status: $status, title: $title, dates: $dates, participants: $participants, unfinishedTasks: $unfinishedTasks, coverImage: $coverImage}';
  }
}

class TripDatesModel {
  final String start;
  final String end;

  const TripDatesModel({
    required this.start,
    required this.end,
  });

  factory TripDatesModel.fromJson(Map<String, dynamic> json) {
    return TripDatesModel(
      start: json['start'] as String,
      end: json['end'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start': start,
      'end': end,
    };
  }

  TripDates toEntity() {
    return TripDates(
      start: start,
      end: end,
    );
  }

  TripDatesModel copyWith({
    String? start,
    String? end,
  }) {
    return TripDatesModel(
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is TripDatesModel &&
              runtimeType == other.runtimeType &&
              start == other.start &&
              end == other.end;

  @override
  int get hashCode => start.hashCode ^ end.hashCode;

  @override
  String toString() {
    return 'TripDatesModel{start: $start, end: $end}';
  }
}

class ParticipantModel {
  final String name;
  final String avatarUrl;

  const ParticipantModel({
    required this.name,
    required this.avatarUrl,
  });

  factory ParticipantModel.fromJson(Map<String, dynamic> json) {
    return ParticipantModel(
      name: json['name'] as String,
      avatarUrl: json['avatar_url'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'avatar_url': avatarUrl,
    };
  }

  Participant toEntity() {
    return Participant(
      name: name,
      avatarUrl: avatarUrl,
    );
  }

  ParticipantModel copyWith({
    String? name,
    String? avatarUrl,
  }) {
    return ParticipantModel(
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ParticipantModel &&
              runtimeType == other.runtimeType &&
              name == other.name &&
              avatarUrl == other.avatarUrl;

  @override
  int get hashCode => name.hashCode ^ avatarUrl.hashCode;

  @override
  String toString() {
    return 'ParticipantModel{name: $name, avatarUrl: $avatarUrl}';
  }
}

class TripsResponse {
  final List<TripModel> trips;

  const TripsResponse({
    required this.trips,
  });

  factory TripsResponse.fromJson(Map<String, dynamic> json) {
    return TripsResponse(
      trips: (json['trips'] as List<dynamic>)
          .map((e) => TripModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trips': trips.map((e) => e.toJson()).toList(),
    };
  }

  TripsResponse copyWith({
    List<TripModel>? trips,
  }) {
    return TripsResponse(
      trips: trips ?? this.trips,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is TripsResponse &&
              runtimeType == other.runtimeType &&
              trips == other.trips;

  @override
  int get hashCode => trips.hashCode;

  @override
  String toString() {
    return 'TripsResponse{trips: $trips}';
  }
}