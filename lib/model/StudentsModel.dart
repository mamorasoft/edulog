class StudentsModel {
  int? id, idSchool,classId;
  String? nama, nisn, className, photo, gender, email, nomorHp, nomorOrtu;
  bool? status;

  StudentsModel(
      {this.id,
      this.idSchool,
      this.nama,this.classId,
      this.nisn,
      this.className,
      this.photo,
      this.gender,
      this.email,
      this.nomorHp,
      this.status,
      this.nomorOrtu});
}
