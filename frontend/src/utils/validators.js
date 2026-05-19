export const validateEmail = (email) => {
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(email);
};

export const validatePassword = (password) => {
  // At least 8 characters, 1 uppercase, 1 lowercase, 1 number, 1 special character
  const passwordRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$/;
  return passwordRegex.test(password);
};

export const validatePasswordStrength = (password) => {
  let strength = 0;
  if (password.length >= 8) strength++;
  if (password.length >= 12) strength++;
  if (/[a-z]/.test(password) && /[A-Z]/.test(password)) strength++;
  if (/\d/.test(password)) strength++;
  if (/[@$!%*?&]/.test(password)) strength++;

  return {
    score: strength,
    label: strength <= 1 ? 'Weak' : strength <= 2 ? 'Fair' : strength <= 3 ? 'Good' : 'Strong'
  };
};

export const validateName = (name) => {
  return name.trim().length >= 2 && name.trim().length <= 100;
};

export const validateAge = (age) => {
  const ageNum = parseInt(age, 10);
  return ageNum >= 13 && ageNum <= 120;
};

export const validateHeight = (height) => {
  const heightNum = parseFloat(height);
  return heightNum >= 50 && heightNum <= 300; // in cm
};

export const validateWeight = (weight) => {
  const weightNum = parseFloat(weight);
  return weightNum >= 20 && weightNum <= 500; // in kg
};

export const validateForm = (fields) => {
  const errors = {};

  Object.keys(fields).forEach(key => {
    const value = fields[key];

    switch (key) {
      case 'email':
        if (!value || !validateEmail(value)) {
          errors.email = 'Invalid email address';
        }
        break;
      case 'password':
        if (!value) {
          errors.password = 'Password is required';
        } else if (!validatePassword(value)) {
          errors.password = 'Password must be at least 8 characters with uppercase, lowercase, number, and special character';
        }
        break;
      case 'name':
        if (!validateName(value)) {
          errors.name = 'Name must be between 2 and 100 characters';
        }
        break;
      case 'age':
        if (!validateAge(value)) {
          errors.age = 'Age must be between 13 and 120';
        }
        break;
      case 'height':
        if (!validateHeight(value)) {
          errors.height = 'Height must be between 50 and 300 cm';
        }
        break;
      case 'weight':
        if (!validateWeight(value)) {
          errors.weight = 'Weight must be between 20 and 500 kg';
        }
        break;
      default:
        break;
    }
  });

  return errors;
};

export const validatePasswordMatch = (password, confirmPassword) => {
  return password === confirmPassword;
};

export const getPasswordStrengthColor = (strength) => {
  switch (strength) {
    case 'Weak':
      return 'bg-red-500';
    case 'Fair':
      return 'bg-yellow-500';
    case 'Good':
      return 'bg-blue-500';
    case 'Strong':
      return 'bg-green-500';
    default:
      return 'bg-gray-500';
  }
};
