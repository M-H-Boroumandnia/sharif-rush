enum Role { runner, chaser }

enum Character {
  student(Role.runner, 'Student', 0),
  athlete(Role.runner, 'Athlete', 25),
  engineer(Role.runner, 'Engineer', 75),
  dj(Role.runner, 'DJ', 125),
  artist(Role.runner, 'Artist', 200),
  graduate(Role.runner, 'Graduate', 300),
  guard(Role.chaser, 'Guard', 0),
  professor(Role.chaser, 'Professor', 25),
  coach(Role.chaser, 'Coach', 75),
  gardener(Role.chaser, 'Gardener', 125),
  librarian(Role.chaser, 'Librarian', 200),
  dean(Role.chaser, 'Dean', 300);

  const Character(this.role, this.label, this.price);
  final Role role;
  final String label;
  final int price;
}
