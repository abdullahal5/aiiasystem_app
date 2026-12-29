enum PatientTab {
  overview('Overview'),
  chart('Chart'),
  plan('Plan'),
  labs('Labs'),
  notes('Notes'),
  visits('Visits');

  const PatientTab(this.label);

  final String label;
}
