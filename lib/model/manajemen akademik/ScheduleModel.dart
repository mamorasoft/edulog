class ScheduleModel {
  int? id, schoolId, academicYearId, teacherId, subjectId, classId;
  String? subject, teacher, day, startTime, endTime;

  ScheduleModel({
    this.id,
    this.schoolId,
    this.academicYearId,
    this.teacherId,
    this.subjectId,
    this.classId,
    this.subject,
    this.teacher,
    this.day,
    this.startTime,
    this.endTime,
  });

  /// FROM JSON (ambil dari API / Supabase)
  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'],
      schoolId: json['school_id'],
      academicYearId: json['academic_year_id'],
      teacherId: json['teacher_id'],
      subjectId: json['subject_id'],
      classId: json['class_id'],
      subject: json['subject'],
      teacher: json['teacher'],
      day: json['day'],
      startTime: json['start_time'],
      endTime: json['end_time'],
    );
  }

  /// TO JSON (buat kirim ke API / debug print)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school_id': schoolId,
      'academic_year_id': academicYearId,
      'teacher_id': teacherId,
      'subject_id': subjectId,
      'class_id': classId,
      'subject': subject,
      'teacher': teacher,
      'day': day,
      'start_time': startTime,
      'end_time': endTime,
    };
  }

  /// Biar gampang di-print langsung tampil JSON
  @override
  String toString() {
    return toJson().toString();
  }
}
