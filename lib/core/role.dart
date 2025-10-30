enum Role {
  admin,
  receptionist,
  doctor,
  pharmacist,
  unknown;

  static Role fromString(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Role.admin;
      case 'receptionist':
        return Role.receptionist;
      case 'doctor':
        return Role.doctor;
      case 'pharmacist':
        return Role.pharmacist;
      default:
        return Role.unknown;
    }
  }
}
