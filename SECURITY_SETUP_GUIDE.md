# 🔒 SECURITY SETUP GUIDE

## ⚠️ CRITICAL: First-Time Setup

### Step 1: Generate Secure Credentials

Run these commands to generate secure credentials:

```bash
# Generate JWT Secret (64 bytes = 128 hex characters)
node -e "console.log('JWT_SECRET=' + require('crypto').randomBytes(64).toString('hex'))"

# Generate Database Root Password
node -e "console.log('DB_ROOT_PASSWORD=' + require('crypto').randomBytes(32).toString('hex'))"

# Generate Database User Password
node -e "console.log('DB_PASSWORD=' + require('crypto').randomBytes(32).toString('hex'))"
```

### Step 2: Create .env File

```bash
# Copy the example file
cp .env.example .env

# Edit .env and replace ALL "CHANGE_THIS" values with generated credentials
nano .env  # or use your preferred editor
```

### Step 3: Verify .gitignore

Ensure `.env` is in `.gitignore`:

```bash
# Check if .env is ignored
git check-ignore .env

# If not, add it
echo ".env" >> .gitignore
```

### Step 4: Remove Exposed Secrets from Git History

⚠️ **IMPORTANT:** The old JWT secret and database passwords were committed to git.

```bash
# Option 1: If you haven't pushed to remote yet
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch docker-compose.yml" \
  --prune-empty --tag-name-filter cat -- --all

# Then restore docker-compose.yml with new version
git add docker-compose.yml
git commit -m "security: remove hardcoded credentials"

# Option 2: If already pushed (requires force push - coordinate with team)
# WARNING: This rewrites history
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch docker-compose.yml" \
  --prune-empty --tag-name-filter cat -- --all

git push origin --force --all
git push origin --force --tags
```

### Step 5: Rotate JWT Secret (Force User Re-login)

After changing JWT_SECRET, all existing tokens become invalid. Users must log in again.

```bash
# Restart backend to use new JWT secret
docker-compose restart backend

# Or if running locally
cd backend
npm run dev
```

### Step 6: Update Production Secrets

If you've deployed to production:

1. **Immediately** change all production credentials
2. Update environment variables in your hosting platform
3. Restart all services
4. Monitor logs for any authentication issues
5. Notify users they need to log in again

## 🔐 Password Requirements

### For Users
- Minimum 12 characters (updated from 8)
- At least 1 uppercase letter
- At least 1 lowercase letter
- At least 1 number
- At least 1 special character (@$!%*?&)
- Not a common password

### For System Credentials
- Minimum 32 characters
- Use cryptographically secure random generation
- Never reuse passwords
- Rotate every 90 days

## 🛡️ Security Checklist

- [ ] Generated new JWT_SECRET (64 bytes)
- [ ] Generated new DB_ROOT_PASSWORD (32 bytes)
- [ ] Generated new DB_PASSWORD (32 bytes)
- [ ] Created .env file with new credentials
- [ ] Verified .env is in .gitignore
- [ ] Removed old credentials from git history
- [ ] Updated production environment variables
- [ ] Restarted all services
- [ ] Tested login functionality
- [ ] Notified team about credential rotation

## 📝 Credential Storage Best Practices

### Development
- Use `.env` file (never commit)
- Share credentials securely (1Password, LastPass, etc.)
- Rotate credentials regularly

### Production
- Use secrets management service:
  - AWS Secrets Manager
  - HashiCorp Vault
  - Azure Key Vault
  - Google Secret Manager
- Enable automatic rotation
- Audit access logs
- Use IAM roles instead of credentials where possible

## 🚨 What to Do If Credentials Are Exposed

1. **Immediately** rotate all exposed credentials
2. Review access logs for suspicious activity
3. Force password reset for all users
4. Notify affected parties
5. Document the incident
6. Review and improve security practices

## 📞 Support

If you need help with security setup:
- Review the main improvement plan
- Consult with security team
- Consider professional security audit

---

**Last Updated:** November 30, 2025
**Version:** 1.0.0
