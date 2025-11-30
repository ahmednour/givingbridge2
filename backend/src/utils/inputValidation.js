/**
 * Comprehensive Input Validation Utilities
 * Provides validation and sanitization for all user inputs
 */

const validator = require('validator');

/**
 * Sanitize string input
 */
function sanitizeString(input, maxLength = 1000) {
  if (typeof input !== 'string') {
    return '';
  }

  // Trim and limit length
  let sanitized = input.trim().substring(0, maxLength);

  // Remove null bytes
  sanitized = sanitized.replace(/\0/g, '');

  return sanitized;
}

/**
 * Sanitize search query
 */
function sanitizeSearchQuery(query, maxLength = 100) {
  if (typeof query !== 'string') {
    return '';
  }

  // Trim and limit length
  let sanitized = query.trim().substring(0, maxLength);

  // Remove SQL wildcards and special characters that could be used for injection
  sanitized = sanitized.replace(/[%_\\]/g, '\\$&');

  // Remove null bytes
  sanitized = sanitized.replace(/\0/g, '');

  // Remove any SQL keywords (basic protection)
  const sqlKeywords = /(\b(SELECT|INSERT|UPDATE|DELETE|DROP|CREATE|ALTER|EXEC|EXECUTE|UNION|SCRIPT)\b)/gi;
  sanitized = sanitized.replace(sqlKeywords, '');

  return sanitized;
}

/**
 * Validate email
 */
function validateEmail(email) {
  if (!email || typeof email !== 'string') {
    return { valid: false, error: 'Email is required' };
  }

  if (!validator.isEmail(email)) {
    return { valid: false, error: 'Invalid email format' };
  }

  if (email.length > 255) {
    return { valid: false, error: 'Email is too long' };
  }

  return { valid: true, value: email.toLowerCase().trim() };
}

/**
 * Validate password
 */
function validatePassword(password) {
  if (!password || typeof password !== 'string') {
    return { valid: false, error: 'Password is required' };
  }

  const errors = [];

  if (password.length < 12) {
    errors.push('Password must be at least 12 characters long');
  }

  if (password.length > 128) {
    errors.push('Password must be no more than 128 characters');
  }

  if (!/(?=.*[a-z])/.test(password)) {
    errors.push('Password must contain at least one lowercase letter');
  }

  if (!/(?=.*[A-Z])/.test(password)) {
    errors.push('Password must contain at least one uppercase letter');
  }

  if (!/(?=.*\d)/.test(password)) {
    errors.push('Password must contain at least one number');
  }

  if (!/(?=.*[@$!%*?&])/.test(password)) {
    errors.push('Password must contain at least one special character (@$!%*?&)');
  }

  const commonPasswords = [
    'password', '12345678', 'qwerty', 'admin123', 'letmein',
    'welcome', 'monkey', '1234567890', 'password123', 'admin'
  ];
  if (commonPasswords.some(common => password.toLowerCase().includes(common))) {
    errors.push('Password is too common');
  }

  if (errors.length > 0) {
    return { valid: false, error: errors.join('. ') };
  }

  return { valid: true, value: password };
}

/**
 * Validate integer
 */
function validateInteger(value, min = null, max = null) {
  const num = parseInt(value, 10);

  if (isNaN(num)) {
    return { valid: false, error: 'Must be a valid integer' };
  }

  if (min !== null && num < min) {
    return { valid: false, error: `Must be at least ${min}` };
  }

  if (max !== null && num > max) {
    return { valid: false, error: `Must be no more than ${max}` };
  }

  return { valid: true, value: num };
}

/**
 * Validate enum value
 */
function validateEnum(value, allowedValues) {
  if (!allowedValues.includes(value)) {
    return { 
      valid: false, 
      error: `Must be one of: ${allowedValues.join(', ')}` 
    };
  }

  return { valid: true, value };
}

/**
 * Validate string length
 */
function validateStringLength(value, min = 0, max = 1000) {
  if (typeof value !== 'string') {
    return { valid: false, error: 'Must be a string' };
  }

  if (value.length < min) {
    return { valid: false, error: `Must be at least ${min} characters` };
  }

  if (value.length > max) {
    return { valid: false, error: `Must be no more than ${max} characters` };
  }

  return { valid: true, value: value.trim() };
}

/**
 * Validate URL
 */
function validateUrl(url) {
  if (!url || typeof url !== 'string') {
    return { valid: false, error: 'URL is required' };
  }

  if (!validator.isURL(url, { protocols: ['http', 'https'], require_protocol: true })) {
    return { valid: false, error: 'Invalid URL format' };
  }

  return { valid: true, value: url };
}

/**
 * Validate phone number
 */
function validatePhone(phone) {
  if (!phone || typeof phone !== 'string') {
    return { valid: false, error: 'Phone number is required' };
  }

  // Basic phone validation - adjust regex as needed
  const phoneRegex = /^\+?[\d\s\-\(\)]{10,}$/;
  if (!phoneRegex.test(phone)) {
    return { valid: false, error: 'Invalid phone number format' };
  }

  return { valid: true, value: phone.trim() };
}

/**
 * Validate donation data
 */
function validateDonationData(data) {
  const errors = [];

  // Title
  const title = validateStringLength(data.title, 3, 255);
  if (!title.valid) errors.push(`Title: ${title.error}`);

  // Description
  const description = validateStringLength(data.description, 10, 5000);
  if (!description.valid) errors.push(`Description: ${description.error}`);

  // Category
  const category = validateEnum(data.category, ['food', 'clothes', 'books', 'electronics', 'other']);
  if (!category.valid) errors.push(`Category: ${category.error}`);

  // Condition
  const condition = validateEnum(data.condition, ['new', 'like-new', 'good', 'fair']);
  if (!condition.valid) errors.push(`Condition: ${condition.error}`);

  // Location
  const location = validateStringLength(data.location, 2, 255);
  if (!location.valid) errors.push(`Location: ${location.error}`);

  if (errors.length > 0) {
    return { valid: false, errors };
  }

  return {
    valid: true,
    data: {
      title: title.value,
      description: description.value,
      category: category.value,
      condition: condition.value,
      location: location.value,
      imageUrl: data.imageUrl || null,
    }
  };
}

/**
 * Validate request data
 */
function validateRequestData(data) {
  const errors = [];

  // Donation ID
  const donationId = validateInteger(data.donationId, 1);
  if (!donationId.valid) errors.push(`Donation ID: ${donationId.error}`);

  // Message (optional)
  if (data.message) {
    const message = validateStringLength(data.message, 0, 1000);
    if (!message.valid) errors.push(`Message: ${message.error}`);
  }

  if (errors.length > 0) {
    return { valid: false, errors };
  }

  return {
    valid: true,
    data: {
      donationId: donationId.value,
      message: data.message ? sanitizeString(data.message, 1000) : null,
    }
  };
}

/**
 * Validate message data
 */
function validateMessageData(data) {
  const errors = [];

  // Receiver ID
  const receiverId = validateInteger(data.receiverId, 1);
  if (!receiverId.valid) errors.push(`Receiver ID: ${receiverId.error}`);

  // Content
  const content = validateStringLength(data.content, 1, 5000);
  if (!content.valid) errors.push(`Content: ${content.error}`);

  // Donation ID (optional)
  if (data.donationId) {
    const donationId = validateInteger(data.donationId, 1);
    if (!donationId.valid) errors.push(`Donation ID: ${donationId.error}`);
  }

  // Request ID (optional)
  if (data.requestId) {
    const requestId = validateInteger(data.requestId, 1);
    if (!requestId.valid) errors.push(`Request ID: ${requestId.error}`);
  }

  if (errors.length > 0) {
    return { valid: false, errors };
  }

  return {
    valid: true,
    data: {
      receiverId: receiverId.value,
      content: content.value,
      donationId: data.donationId ? parseInt(data.donationId, 10) : null,
      requestId: data.requestId ? parseInt(data.requestId, 10) : null,
    }
  };
}

module.exports = {
  sanitizeString,
  sanitizeSearchQuery,
  validateEmail,
  validatePassword,
  validateInteger,
  validateEnum,
  validateStringLength,
  validateUrl,
  validatePhone,
  validateDonationData,
  validateRequestData,
  validateMessageData,
};
