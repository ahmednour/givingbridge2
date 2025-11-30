const multer = require("multer");
const path = require("path");
const fs = require("fs");

// Ensure uploads directory exists
const uploadDir = path.join(__dirname, "../../uploads/images");
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

// Configure multer storage for general images
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadDir);
  },
  filename: (req, file, cb) => {
    // Generate unique filename: userId-timestamp-originalname
    const uniqueSuffix = Date.now() + "-" + Math.round(Math.random() * 1e9);
    const ext = path.extname(file.originalname);
    const userId = req.user?.id || 'anonymous';
    cb(null, `user-${userId}-${uniqueSuffix}${ext}`);
  },
});

// File filter for images only
const fileFilter = (req, file, cb) => {
  // Log file details for debugging
  console.log("File upload attempt:", {
    originalname: file.originalname,
    mimetype: file.mimetype,
    size: file.size,
  });

  const allowedTypes = /jpeg|jpg|png|gif|webp/;
  const fileExtension = path.extname(file.originalname).toLowerCase();
  const extname = allowedTypes.test(fileExtension);
  const mimetype = allowedTypes.test(file.mimetype);

  console.log("Validation results:", {
    extname: extname,
    mimetype: mimetype,
    extension: fileExtension,
    mimetypeValue: file.mimetype,
  });

  // Check if file has no extension
  if (!fileExtension || fileExtension === '') {
    console.error("File rejected: No file extension", {
      originalname: file.originalname,
      mimetype: file.mimetype,
    });
    return cb(new Error("File must have a valid extension (.jpg, .jpeg, .png, .gif, .webp)"));
  }

  // Check MIME type
  if (!mimetype) {
    console.error("File rejected: Invalid MIME type", {
      mimetype: file.mimetype,
      extension: fileExtension,
    });
    return cb(new Error(`Invalid file type: ${file.mimetype}. Only image files are allowed (jpeg, jpg, png, gif, webp)`));
  }

  // Check extension
  if (!extname) {
    console.error("File rejected: Invalid extension", {
      extension: fileExtension,
      mimetype: file.mimetype,
    });
    return cb(new Error(`Invalid file extension: ${fileExtension}. Only .jpg, .jpeg, .png, .gif, .webp are allowed`));
  }

  // All checks passed
  cb(null, true);
};

// Configure multer for image uploads (simplified for MVP)
const imageUpload = multer({
  storage: storage, // Use disk storage directly
  limits: {
    fileSize: 5 * 1024 * 1024, // 5MB max file size (no optimization)
  },
  fileFilter: fileFilter,
});

/**
 * Simple middleware for basic image upload (MVP version)
 */
const processUploadedImage = (req, res, next) => {
  if (!req.file) {
    return next();
  }

  console.log(`✅ Image uploaded: ${req.file.filename} (${req.file.size} bytes)`);
  next();
};

module.exports = imageUpload;
module.exports.processUploadedImage = processUploadedImage;
