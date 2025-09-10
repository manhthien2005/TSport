const bcrypt = require('bcrypt');

// Get salt rounds from environment or default to 12
const SALT_ROUNDS = parseInt(process.env.BCRYPT_ROUNDS) || 12;

// Hash password
const hashPassword = async (password) => {
  try {
    const salt = await bcrypt.genSalt(SALT_ROUNDS);
    const hashedPassword = await bcrypt.hash(password, salt);
    
    return {
      hashedPassword,
      salt
    };
  } catch (error) {
    console.error('Error hashing password:', error);
    throw new Error('Failed to hash password');
  }
};

// Compare password with hash
const comparePassword = async (plainPassword, hashedPassword) => {
  try {
    return await bcrypt.compare(plainPassword, hashedPassword);
  } catch (error) {
    console.error('Error comparing password:', error);
    throw new Error('Failed to compare password');
  }
};

// Generate salt
const generateSalt = async (rounds = SALT_ROUNDS) => {
  try {
    return await bcrypt.genSalt(rounds);
  } catch (error) {
    console.error('Error generating salt:', error);
    throw new Error('Failed to generate salt');
  }
};

// Hash password with custom salt
const hashPasswordWithSalt = async (password, salt) => {
  try {
    return await bcrypt.hash(password, salt);
  } catch (error) {
    console.error('Error hashing password with salt:', error);
    throw new Error('Failed to hash password with salt');
  }
};

// Verify password strength
const verifyPasswordStrength = (password) => {
  const minLength = 6;
  const hasUpperCase = /[A-Z]/.test(password);
  const hasLowerCase = /[a-z]/.test(password);
  const hasNumbers = /\d/.test(password);
  const hasSpecialChar = /[!@#$%^&*(),.?":{}|<>]/.test(password);

  const checks = {
    minLength: password.length >= minLength,
    hasUpperCase,
    hasLowerCase,
    hasNumbers,
    hasSpecialChar
  };

  const score = Object.values(checks).filter(Boolean).length;
  
  let strength = 'weak';
  if (score >= 4) strength = 'strong';
  else if (score >= 3) strength = 'medium';

  return {
    isValid: checks.minLength && checks.hasUpperCase && checks.hasLowerCase && checks.hasNumbers,
    strength,
    score,
    checks,
    suggestions: generatePasswordSuggestions(checks)
  };
};

// Generate password improvement suggestions
const generatePasswordSuggestions = (checks) => {
  const suggestions = [];
  
  if (!checks.minLength) {
    suggestions.push('Password should be at least 6 characters long');
  }
  if (!checks.hasUpperCase) {
    suggestions.push('Add at least one uppercase letter');
  }
  if (!checks.hasLowerCase) {
    suggestions.push('Add at least one lowercase letter');
  }
  if (!checks.hasNumbers) {
    suggestions.push('Add at least one number');
  }
  if (!checks.hasSpecialChar) {
    suggestions.push('Consider adding special characters for extra security');
  }

  return suggestions;
};

// Generate random password
const generateRandomPassword = (length = 12) => {
  const charset = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#$%^&*';
  let password = '';
  
  // Ensure at least one character from each required type
  const requirements = [
    'abcdefghijklmnopqrstuvwxyz', // lowercase
    'ABCDEFGHIJKLMNOPQRSTUVWXYZ', // uppercase
    '0123456789', // numbers
    '!@#$%^&*' // special characters
  ];

  // Add one character from each requirement
  requirements.forEach(req => {
    password += req.charAt(Math.floor(Math.random() * req.length));
  });

  // Fill the rest with random characters
  for (let i = password.length; i < length; i++) {
    password += charset.charAt(Math.floor(Math.random() * charset.length));
  }

  // Shuffle the password
  return password.split('').sort(() => Math.random() - 0.5).join('');
};

module.exports = {
  hashPassword,
  comparePassword,
  generateSalt,
  hashPasswordWithSalt,
  verifyPasswordStrength,
  generateRandomPassword,
  SALT_ROUNDS
};
