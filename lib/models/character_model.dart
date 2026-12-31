enum Role { runner, chaser }

enum Character {
  computer(Role.runner, 'student', 'Computer', 0),
  mechanical(Role.runner, 'athlete', 'Mechanical', 25),
  civil(Role.runner, 'engineer', 'Civil', 75),
  electrical(Role.runner, 'dj', 'Electrical', 125),
  materials(Role.runner, 'artist', 'Materials', 200),
  aerospace(Role.runner, 'graduate', 'Aerospace', 300),
  physics(Role.chaser, 'guard', 'Physics', 0),
  mathematics(Role.chaser, 'professor', 'Mathematics', 25),
  industrial(Role.chaser, 'coach', 'Industrial', 75),
  chemistry(Role.chaser, 'gardener', 'Chemistry', 125),
  economics(Role.chaser, 'librarian', 'Economics', 200),
  energy(Role.chaser, 'dean', 'Energy', 300);

  const Character(this.role, this.storageId, this.label, this.price);
  final Role role;
  final String storageId, label;
  final int price;
}
