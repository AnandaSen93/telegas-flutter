enum JobStatus { requested, accepted, onTheWay, completed }

extension JobStatusLabel on JobStatus {
  String get label => switch (this) {
    JobStatus.requested => 'Requested',
    JobStatus.accepted => 'Accepted',
    JobStatus.onTheWay => 'On the way',
    JobStatus.completed => 'Completed',
  };
}
