/**
 * CSRF Protection Middleware
 * Protects against Cross-Site Request Forgery attacks
 */

const { doubleCsrf } = require('csrf-csrf');

// Generate CSRF secret from environment or create one
const CSRF_SECRET = process.env.CSRF_SECRET || require('crypto').randomBytes(32).toString('hex');

const {
  generateToken,
  doubleCsrfProtection,
} = doubleCsrf({
  getSecret: () => CSRF_SECRET,
  cookieName: '__Host-psifi.x-csrf-token',
  cookieOptions: {
    sameSite: 'strict',
    path: '/',
    secure: process.env.NODE_ENV === 'production',
    httpOnly: true,
  },
  size: 64,
  ignoredMethods: ['GET', 'HEAD', 'OPTIONS'],
  getTokenFromRequest: (req) => {
    // Check multiple sources for CSRF token
    return req.headers['x-csrf-token'] || 
           req.headers['csrf-token'] || 
           req.body._csrf ||
           req.query._csrf;
  },
});

/**
 * Middleware to generate and send CSRF token
 */
const csrfTokenGenerator = (req, res, next) => {
  const token = generateToken(req, res);
  res.locals.csrfToken = token;
  next();
};

/**
 * CSRF token endpoint
 */
const getCsrfToken = (req, res) => {
  const token = generateToken(req, res);
  res.json({ 
    csrfToken: token,
    message: 'CSRF token generated successfully'
  });
};

module.exports = {
  doubleCsrfProtection,
  csrfTokenGenerator,
  getCsrfToken,
  generateToken,
};
