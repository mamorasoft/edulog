class NotificationsModel {
  int? idNotif, idSchool, idStudent;
  String? title, subtitle, attachmentUrl, createdAt, category, target;
  bool? isRead, private;

  NotificationsModel(
      {this.idNotif,
      this.idSchool,
      this.idStudent,
      this.category,
      this.target,
      this.title,
      this.subtitle,
      this.attachmentUrl,
      this.private,
      this.isRead,
      this.createdAt});
}
