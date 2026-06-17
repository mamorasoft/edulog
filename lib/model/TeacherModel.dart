class TeacherModel {
  int? id, idSchool;
  String? name, nip, email, phoneNumber,matkul,gender;
  bool? isActive;

  TeacherModel(
      {this.id,this.matkul,
      this.idSchool,this.gender,
      this.name,
      this.nip,
      this.email,
      this.phoneNumber,
      this.isActive});
}
