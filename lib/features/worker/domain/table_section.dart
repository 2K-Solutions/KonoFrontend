import 'package:konofrontend/features/worker/domain/restaurant_table.dart';

enum TableSection {
  indoorOne('Indoor 1'),
  indoorTwo('Indoor 2'),
  terrace('Terrace');

  const TableSection(this.label);

  final String label;
}

Map<String, TableSection> mockTableSections(List<RestaurantTable> tables) {
  const sections = TableSection.values;
  return {
    for (final (index, table) in tables.indexed)
      table.id: sections[index * sections.length ~/ tables.length],
  };
}
