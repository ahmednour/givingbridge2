/**
 * Enhanced Socket.IO Security
 * Provides rate limiting, better authentication, and security features
 */

const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET) {
  throw new Error('JWT_SECRET environment variable is required');
}

// Rate limiting for socket events
class SocketRateLimiter {
  constructor() {
    this.limits = new Map();
    this.cleanupInterval = setInterval(() => this.cleanup(), 60000); // Cleanup every minute
  }

  /**
   * Check if socket event is within rate limit
   */
  checkLimit(socketId, event, maxEvents = 30, windowMs = 60000) {
    const key = `${socketId}:${event}`;
    const now = Date.now();
    
    let limit = this.limits.get(key);
    
    if (!limit || now > limit.resetTime) {
      // Create new limit window
      limit = {
        count: 0,
        resetTime: now + windowMs,
      };
      this.limits.set(key, limit);
    }

    limit.count++;

    if (limit.count > maxEvents) {
      return false; // Rate limit exceeded
    }

    return true; // Within limit
  }

  /**
   * Clean up expired rate limit entries
   */
  cleanup() {
    const now = Date.now();
    for (const [key, limit] of this.limits.entries()) {
      if (now > limit.resetTime) {
        this.limits.delete(key);
      }
    }
  }

  /**
   * Clear rate limits for a socket
   */
  clearSocket(socketId) {
    for (const key of this.limits.keys()) {
      if (key.startsWith(socketId + ':')) {
        this.limits.delete(key);
      }
    }
  }

  /**
   * Destroy rate limiter
   */
  destroy() {
    clearInterval(this.cleanupInterval);
    this.limits.clear();
  }
}

// Create global rate limiter instance
const rateLimiter = new SocketRateLimiter();

/**
 * Enhanced Socket.IO authentication middleware
 */
const authenticateSocket = (socket, next) => {
  try {
    // Get token from auth or query
    const token = socket.handshake.auth.token || socket.handshake.query.token;

    if (!token) {
      return next(new Error('Authentication error: No token provided'));
    }

    // Verify token
    jwt.verify(token, JWT_SECRET, (err, decoded) => {
      if (err) {
        return next(new Error('Authentication error: Invalid token'));
      }

      // Check token expiration
      if (decoded.exp && decoded.exp < Date.now() / 1000) {
        return next(new Error('Authentication error: Token expired'));
      }

      // Attach user info to socket
      socket.userId = decoded.userId;
      socket.userEmail = decoded.email;
      socket.userRole = decoded.role;
      socket.authenticated = true;

      next();
    });
  } catch (error) {
    next(new Error('Authentication error: ' + error.message));
  }
};

/**
 * Rate limiting middleware for socket events
 */
const rateLimitSocketEvent = (socket, event, maxEvents = 30, windowMs = 60000) => {
  const allowed = rateLimiter.checkLimit(socket.id, event, maxEvents, windowMs);
  
  if (!allowed) {
    socket.emit('error', {
      message: 'Rate limit exceeded. Please slow down.',
      event: event,
    });
    return false;
  }
  
  return true;
};

/**
 * Validate socket event data
 */
const validateSocketData = (data, requiredFields = []) => {
  if (!data || typeof data !== 'object') {
    return { valid: false, error: 'Invalid data format' };
  }

  for (const field of requiredFields) {
    if (!(field in data) || data[field] === null || data[field] === undefined) {
      return { valid: false, error: `Missing required field: ${field}` };
    }
  }

  return { valid: true };
};

/**
 * Sanitize socket event data
 */
const sanitizeSocketData = (data) => {
  if (typeof data === 'string') {
    // Remove HTML tags and trim
    return data.replace(/<[^>]*>/g, '').trim();
  }

  if (typeof data === 'object' && data !== null) {
    const sanitized = {};
    for (const [key, value] of Object.entries(data)) {
      if (typeof value === 'string') {
        sanitized[key] = value.replace(/<[^>]*>/g, '').trim();
      } else if (typeof value === 'number' || typeof value === 'boolean') {
        sanitized[key] = value;
      } else if (typeof value === 'object') {
        sanitized[key] = sanitizeSocketData(value);
      }
    }
    return sanitized;
  }

  return data;
};

/**
 * Create secure socket event handler
 */
const createSecureEventHandler = (socket, event, handler, options = {}) => {
  const {
    requireAuth = true,
    rateLimit = { maxEvents: 30, windowMs: 60000 },
    requiredFields = [],
    sanitize = true,
  } = options;

  return async (data, callback) => {
    try {
      // Check authentication
      if (requireAuth && !socket.authenticated) {
        const error = { message: 'Authentication required' };
        if (callback) callback(error);
        else socket.emit('error', error);
        return;
      }

      // Check rate limit
      if (rateLimit) {
        const allowed = rateLimitSocketEvent(
          socket,
          event,
          rateLimit.maxEvents,
          rateLimit.windowMs
        );
        if (!allowed) {
          const error = { message: 'Rate limit exceeded' };
          if (callback) callback(error);
          return;
        }
      }

      // Validate data
      if (requiredFields.length > 0) {
        const validation = validateSocketData(data, requiredFields);
        if (!validation.valid) {
          const error = { message: validation.error };
          if (callback) callback(error);
          else socket.emit('error', error);
          return;
        }
      }

      // Sanitize data
      if (sanitize && data) {
        data = sanitizeSocketData(data);
      }

      // Call handler
      await handler(data, callback);
    } catch (error) {
      console.error(`Error in socket event ${event}:`, error);
      const errorResponse = { message: 'Internal server error' };
      if (callback) callback(errorResponse);
      else socket.emit('error', errorResponse);
    }
  };
};

module.exports = {
  authenticateSocket,
  rateLimitSocketEvent,
  validateSocketData,
  sanitizeSocketData,
  createSecureEventHandler,
  rateLimiter,
  SocketRateLimiter,
};
