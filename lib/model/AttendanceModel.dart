class AttendanceModel {
  String? cekIn, cekOut, date, status;

  AttendanceModel({this.cekIn, this.cekOut, this.status, this.date});

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
        cekIn: json['check_in_time'],
        cekOut: json['check_out_time'],
        date: json['date_log'],
        status: json['status']);
  }

  Map<String, dynamic> toJson() {
    return {
      'cek_in': cekIn,
      'cek_out': cekOut,
      'date': date,
      'status': status,
    };
  }
}
