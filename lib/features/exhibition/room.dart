// The rooms of the exhibition, in the order a visitor walks them.
enum Room {
  entrance('Entrance hall'),
  gallery('Main gallery'),
  annex('Annex');

  const Room(this.label);

  final String label;
}
