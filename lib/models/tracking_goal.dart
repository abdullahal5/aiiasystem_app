enum TrackingGoal {
  glp1('GLP-1 medication', 'Track weekly medications, doses and progress.'),
  peptide('Peptide protocol', 'Organize protocols, vial inventory and sites.'),
  both('Both', 'Keep every protocol together in one timeline.');

  const TrackingGoal(this.title, this.description);

  final String title;
  final String description;
}
