enum Expertise {
  Desconocido(0, 'Desconocido'),
  Principiante(1, 'Principiante'),
  Intermedio(2, 'Intermedio'),
  Avanzado(3, 'Avanzado'),
  Profesional(4, 'Profesional');

  final int value;
  final String label;
  const Expertise(this.value, this.label);

  static Expertise fromString(String value) {
    return Expertise.values.firstWhere(
      (e) => e.label.toLowerCase() == value.toLowerCase(),
      orElse: () => Expertise.Desconocido,
    );
  }

  static Expertise fromNumber(int value) {
    return Expertise.values.firstWhere(
          (e) => e.value == value,
      orElse: () => Expertise.Desconocido,
    );
  }
}
