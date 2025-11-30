#!/usr/bin/env node

/**
 * Security Setup Script
 * Generates secure credentials for GivingBridge platform
 */

const crypto = require('crypto');
const fs = require('fs');
const path = require('path');

console.log('🔒 GivingBridge Security Setup\n');
console.log('Generating secure credentials...\n');

// Generate secure random strings
const jwtSecret = crypto.randomBytes(64).toString('hex');
const dbRootPassword = crypto.randomBytes(32).toString('hex');
const dbPassword = crypto.randomBytes(32).toString('hex');

console.log('✅ Generated secure credentials:\n');
console.log('JWT_SECRET (128 chars):', jwtSecret.substring(0, 20) + '...');
console.log('DB_ROOT_PASSWORD (64 chars):', dbRootPassword.substring(0, 20) + '...');
console.log('DB_PASSWORD (64 chars):', dbPassword.substring(0, 20) + '...\n');

// Create .env file
const envPath = path.join(__dirname, '..', '.env');
const envExamplePath = path.join(__dirname, '..', '.env.example');

if (fs.existsSync(envPath)) {
  console.log('⚠️  .env file already exists!');
  console.log('Creating backup as .env.backup...\n');
  fs.copyFileSync(envPath, envPath + '.backup');
}

// Read .env.example
let envContent = fs.readFileSync(envExamplePath, 'utf8');

// Replace placeholders
envContent = envContent.replace(
  /JWT_SECRET=.*/,
  `JWT_SECRET=${jwtSecret}`
);
envContent = envContent.replace(
  /DB_ROOT_PASSWORD=.*/,
  `DB_ROOT_PASSWORD=${dbRootPassword}`
);
envContent = envContent.replace(
  /DB_PASSWORD=.*/,
  `DB_PASSWORD=${dbPassword}`
);

// Write .env file
fs.writeFileSync(envPath, envContent);

console.log('✅ Created .env file with secure credentials\n');
console.log('📝 Next steps:');
console.log('1. Review .env file and adjust other settings if needed');
console.log('2. Run: docker-compose down');
console.log('3. Run: docker-compose up -d');
console.log('4. Run: cd backend && npm run migrate\n');
console.log('⚠️  IMPORTANT: Never commit .env to git!\n');
