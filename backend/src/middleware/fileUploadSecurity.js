/**
 * Enhanced File Upload Security
 * Provides comprehensive file upload validation and security
 */

const multer = require('multer');
const path = require('path');
const crypto = require('crypto');
const fs = require('fs').promises;

// Allowed MIME types and their magic bytes
const ALLOWED_FILE_TYPES = {
  'image/jpeg': { 
    extensions: ['.jpg', '.jpeg'],
    magicBytes: [
      [0xFF, 0xD8, 0xFF], // JPEG
    ]
  },
  'image/png': { 
    extensions: ['.png'],
    magicBytes: [
      [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A], // PNG
    ]
  },
  'image/gif': { 
    extensions: ['.gif'],
    magicBytes: [
      [0x47, 0x49, 0x46, 0x38, 0x37, 0x61], // GIF87a
      [0x47, 0x49, 0x46, 0x38, 0x39, 0x61], // GIF89a
    ]
  },
  'image/webp': { 
    extensions: ['.webp'],
    magicBytes: [
      [0x52, 0x49, 0x46, 0x46], // RIFF (WebP starts with RIFF)
    ]
  },
};

const MAX_FILE_SIZE = 5 * 1024 * 1024; // 5MB
const UPLOAD_DIR = process.env.UPLOAD_PATH || './uploads';

/**
 * Check if file magic bytes match expected type
 */
async function validateFileMagicBytes(filePath, expectedMimeType) {
  try {
    const fileBuffer = await fs.readFile(filePath);
    const fileType = ALLOWED_FILE_TYPES[expectedMimeType];
    
    if (!fileType) {
      return false;
    }

    // Check if file starts with any of the expected magic bytes
    return fileType.magicBytes.some(magicBytes => {
      for (let i = 0; i < magicBytes.length; i++) {
        if (fileBuffer[i] !== magicBytes[i]) {
          return false;
        }
      }
      return true;
    });
  } catch (error) {
    console.error('Error validating file magic bytes:', error);
    return false;
  }
}

/**
 * Sanitize filename to prevent path traversal
 */
function sanitizeFilename(filename) {
  // Remove any path components
  const basename = path.basename(filename);
  
  // Remove any non-alphanumeric characters except dots and dashes
  return basename.replace(/[^a-zA-Z0-9.-]/g, '_');
}

/**
 * Generate secure random filename
 */
function generateSecureFilename(originalFilename) {
  const ext = path.extname(originalFilename).toLowerCase();
  const randomName = crypto.randomBytes(16).toString('hex');
  return `${randomName}${ext}`;
}

/**
 * Multer storage configuration with security
 */
const secureStorage = multer.diskStorage({
  destination: async (req, file, cb) => {
    try {
      // Ensure upload directory exists
      await fs.mkdir(UPLOAD_DIR, { recursive: true });
      cb(null, UPLOAD_DIR);
    } catch (error) {
      cb(error);
    }
  },
  filename: (req, file, cb) => {
    // Generate secure random filename
    const secureFilename = generateSecureFilename(file.originalname);
    cb(null, secureFilename);
  }
});

/**
 * File filter with strict validation
 */
const secureFileFilter = (req, file, cb) => {
  // Check MIME type
  if (!ALLOWED_FILE_TYPES[file.mimetype]) {
    return cb(new Error(`Invalid file type. Only images are allowed (JPEG, PNG, GIF, WebP).`));
  }

  // Check file extension
  const ext = path.extname(file.originalname).toLowerCase();
  const allowedExtensions = ALLOWED_FILE_TYPES[file.mimetype].extensions;
  
  if (!allowedExtensions.includes(ext)) {
    return cb(new Error(`Invalid file extension. Expected ${allowedExtensions.join(', ')} for ${file.mimetype}`));
  }

  // Sanitize original filename
  file.originalname = sanitizeFilename(file.originalname);

  cb(null, true);
};

/**
 * Create secure multer upload middleware
 */
const createSecureUpload = (fieldName = 'image', maxFiles = 1) => {
  return multer({
    storage: secureStorage,
    fileFilter: secureFileFilter,
    limits: {
      fileSize: MAX_FILE_SIZE,
      files: maxFiles,
      fields: 10,
      fieldNameSize: 100,
      fieldSize: 1024 * 1024, // 1MB for field values
    },
  });
};

/**
 * Middleware to validate uploaded file after multer processing
 */
const validateUploadedFile = async (req, res, next) => {
  if (!req.file) {
    return next();
  }

  try {
    // Validate magic bytes
    const isValid = await validateFileMagicBytes(req.file.path, req.file.mimetype);
    
    if (!isValid) {
      // Delete invalid file
      await fs.unlink(req.file.path);
      return res.status(400).json({ 
        error: 'Invalid file format. File content does not match declared type.' 
      });
    }

    // Additional security: Check file size again (defense in depth)
    const stats = await fs.stat(req.file.path);
    if (stats.size > MAX_FILE_SIZE) {
      await fs.unlink(req.file.path);
      return res.status(400).json({ 
        error: `File too large. Maximum size is ${MAX_FILE_SIZE / 1024 / 1024}MB` 
      });
    }

    // File is valid, continue
    next();
  } catch (error) {
    console.error('Error validating uploaded file:', error);
    
    // Clean up file on error
    if (req.file && req.file.path) {
      try {
        await fs.unlink(req.file.path);
      } catch (unlinkError) {
        console.error('Error deleting invalid file:', unlinkError);
      }
    }

    return res.status(500).json({ 
      error: 'File validation failed' 
    });
  }
};

/**
 * Middleware to validate multiple uploaded files
 */
const validateUploadedFiles = async (req, res, next) => {
  if (!req.files || req.files.length === 0) {
    return next();
  }

  try {
    const validationPromises = req.files.map(async (file) => {
      const isValid = await validateFileMagicBytes(file.path, file.mimetype);
      return { file, isValid };
    });

    const results = await Promise.all(validationPromises);
    const invalidFiles = results.filter(r => !r.isValid);

    if (invalidFiles.length > 0) {
      // Delete all uploaded files (valid and invalid)
      await Promise.all(
        req.files.map(file => fs.unlink(file.path).catch(err => console.error(err)))
      );

      return res.status(400).json({ 
        error: 'One or more files have invalid format' 
      });
    }

    next();
  } catch (error) {
    console.error('Error validating uploaded files:', error);
    
    // Clean up all files on error
    if (req.files) {
      await Promise.all(
        req.files.map(file => fs.unlink(file.path).catch(err => console.error(err)))
      );
    }

    return res.status(500).json({ 
      error: 'File validation failed' 
    });
  }
};

module.exports = {
  createSecureUpload,
  validateUploadedFile,
  validateUploadedFiles,
  sanitizeFilename,
  generateSecureFilename,
  ALLOWED_FILE_TYPES,
  MAX_FILE_SIZE,
};
