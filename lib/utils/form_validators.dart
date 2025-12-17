String? validateEmail(String? value) {
  if (value == null || value.isEmpty) {
    return 'Veuillez entrer votre email';
  }
  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
    return 'Email invalide';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.length < 6) {
    return 'Mot de passe trop court (min 6 caractères)';
  }
  return null;
}

String? validateName(String? value) {
  if (value == null || value.isEmpty) {
    return 'Veuillez entrer votre nom complet';
  }
  return null;
}
