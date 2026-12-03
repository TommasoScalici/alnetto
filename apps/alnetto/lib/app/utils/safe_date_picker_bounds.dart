/// Resolves safe `firstDate` and `lastDate` bounds for Material `showDatePicker`
/// so historical or far-future [initialDate] values never violate `firstDate <= initialDate <= lastDate`.
({DateTime firstDate, DateTime lastDate}) resolveSafeDatePickerBounds({
  required DateTime initialDate,
  required DateTime minDate,
  required DateTime maxDate,
}) {
  return (
    firstDate: initialDate.isBefore(minDate) ? initialDate : minDate,
    lastDate: initialDate.isAfter(maxDate) ? initialDate : maxDate,
  );
}
