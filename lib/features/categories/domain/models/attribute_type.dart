// lib/features/categories/domain/models/attribute_type.dart

/// Enterprise structural types for dynamic category attributes.
enum AttributeType {
  text,
  number,
  decimal,
  boolean,
  dropdown,
  multiSelect,
  colorPicker,
  date,
  image,
  file;

  String get displayName {
    switch (this) {
      case AttributeType.text:
        return 'Text';
      case AttributeType.number:
        return 'Number';
      case AttributeType.decimal:
        return 'Decimal';
      case AttributeType.boolean:
        return 'Boolean';
      case AttributeType.dropdown:
        return 'Dropdown';
      case AttributeType.multiSelect:
        return 'Multi Select';
      case AttributeType.colorPicker:
        return 'Color Picker';
      case AttributeType.date:
        return 'Date';
      case AttributeType.image:
        return 'Image';
      case AttributeType.file:
        return 'File';
    }
  }
}