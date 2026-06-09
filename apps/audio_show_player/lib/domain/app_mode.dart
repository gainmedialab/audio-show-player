enum AppMode {
  show,
  edit;

  String get label => switch (this) {
        AppMode.show => 'Show',
        AppMode.edit => 'Edit',
      };
}
