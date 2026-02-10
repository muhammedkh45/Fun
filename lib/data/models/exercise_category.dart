enum ExerciseCategory {
  chest('Chest'),
  back('Back'),
  legs('Legs'),
  shoulders('Shoulders'),
  arms('Arms'),
  cardio('Cardio');

  const ExerciseCategory(this.displayName);
  final String displayName;
}
