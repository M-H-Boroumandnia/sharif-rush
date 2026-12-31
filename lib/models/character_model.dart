enum Role { runner, chaser }

enum Character {
  student(Role.runner, 'Student', 0),
  athlete(Role.runner, 'Athlete', 25),
  engineer(Role.runner, 'Engineer', 75),
  guard(Role.chaser, 'Guard', 0),
  professor(Role.chaser, 'Professor', 25),
  coach(Role.chaser, 'Coach', 75);

  const Character(this.role, this.label, this.price);
  final Role role;
  final String label;
  final int price;
}
