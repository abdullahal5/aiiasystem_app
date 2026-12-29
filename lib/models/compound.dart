enum CompoundCategory {
  glp1('GLP-1'),
  recovery('Recovery'),
  longevity('Longevity'),
  other('Other');

  const CompoundCategory(this.label);

  final String label;
}

class Compound {
  const Compound(this.name, this.category);

  final String name;
  final CompoundCategory category;

  String get initials =>
      name.substring(0, name.length < 2 ? name.length : 2).toUpperCase();

  static const catalog = [
    Compound('Tirzepatide', CompoundCategory.glp1),
    Compound('Semaglutide', CompoundCategory.glp1),
    Compound('Liraglutide', CompoundCategory.glp1),
    Compound('BPC-157', CompoundCategory.recovery),
    Compound('TB-500', CompoundCategory.recovery),
    Compound('CJC-1295', CompoundCategory.longevity),
    Compound('Ipamorelin', CompoundCategory.longevity),
    Compound('Sermorelin', CompoundCategory.longevity),
  ];

  /// Searches every category. Without a query it lists one category.
  static List<Compound> find(String query, CompoundCategory category) {
    final text = query.trim().toLowerCase();
    return catalog
        .where(
          (c) => text.isEmpty
              ? c.category == category
              : c.name.toLowerCase().contains(text),
        )
        .toList();
  }
}

enum SupplyForm {
  pen('Pen', 'Click doses, no mixing'),
  premixed('Pre-mixed vial', 'Ready solution'),
  powder('Powder vial', 'Needs reconstitution');

  const SupplyForm(this.title, this.description);

  final String title;
  final String description;

  bool get isVial => this != pen;
}
