# 🚨 COMPREHENSIVE IMPROVEMENT PLAN - PART 2: PERFORMANCE

## 🐎 PERFORMANCE IMPROVEMENTS

### 🗄️ DATABASE PERFORMANCE

#### 1. **Missing Database Indexes**
**Impact:** HIGH - Slow queries on large datasets

**Current Issues:**
- No composite indexes for common query patterns
- Missing indexes on foreign keys used in JOINs
- No index on frequently filtered columns

**Recommended Indexes:**

```sql
-- Donations table
CREATE INDEX idx_donations_donor_approval ON donations(donorId, approvalStatus);
CREATE INDEX idx_donations_category_available ON donations(category, isAvailable);
CREATE INDEX idx_donations_created_status ON donations(createdAt DESC, status);
CREATE INDEX idx_donations_location_category ON donations(location, category);

-- Requests table
CREATE INDEX idx_requests_donation_status ON requests(donationId, status);
CREATE INDEX idx_requests_receiver_status ON requests(receiverId, status);
CREATE INDEX idx_requests_donor_status ON requests(donorId, status);
CREATE INDEX idx_requests_created_status ON requests(createdAt DESC, status);

-- Messages table
CREATE INDEX idx_messages_conversation ON messages(senderId, receiverId, createdAt DESC);
CREATE INDEX idx_messages_receiver_unread ON messages(receiverId, isRead, createdAt DESC);
CREATE INDEX idx_messages_sender_created ON messages(senderId, createdAt DESC);

-- Users table
CREATE INDEX idx_users_role_created ON users(role, createdAt DESC);
CREATE INDEX idx_users_email_verified ON users(email, isEmailVerified);
```

**Migration File:**
```javascript
// backend/src/migrations/035_add_performance_indexes.js
module.exports = {
  up: async (queryInterface, Sequelize) => {
    await queryInterface.addIndex('donations', ['donorId', 'approvalStatus'], {
      name: 'idx_donations_donor_approval'
    });
    
    await queryInterface.addIndex('donations', ['category', 'isAvailable'], {
      name: 'idx_donations_category_available'
    });
    
    await queryInterface.addIndex('donations', ['createdAt', 'status'], {
      name: 'idx_donations_created_status'
    });
    
    await queryInterface.addIndex('requests', ['donationId', 'status'], {
      name: 'idx_requests_donation_status'
    });
    
    await queryInterface.addIndex('requests', ['receiverId', 'status'], {
      name: 'idx_requests_receiver_status'
    });
    
    await queryInterface.addIndex('messages', ['senderId', 'receiverId', 'createdAt'], {
      name: 'idx_messages_conversation'
    });
    
    await queryInterface.addIndex('messages', ['receiverId', 'isRead', 'createdAt'], {
      name: 'idx_messages_receiver_unread'
    });
  },
  
  down: async (queryInterface, Sequelize) => {
    await queryInterface.removeIndex('donations', 'idx_donations_donor_approval');
    await queryInterface.removeIndex('donations', 'idx_donations_category_available');
    await queryInterface.removeIndex('donations', 'idx_donations_created_status');
    await queryInterface.removeIndex('requests', 'idx_requests_donation_status');
    await queryInterface.removeIndex('requests', 'idx_requests_receiver_status');
    await queryInterface.removeIndex('messages', 'idx_messages_conversation');
    await queryInterface.removeIndex('messages', 'idx_messages_receiver_unread');
  }
};
```

---

#### 2. **N+1 Query Problem**
**Impact:** HIGH - Multiple database queries in loops

**Location:** `backend/src/controllers/donationController.js`

**Issue:**
```javascript
// Current: N+1 queries when fetching donations with donor info
const donations = await Donation.findAll({ where });
// Each donation.donor access triggers a separate query
```

**Fix:**
```javascript
// Use eager loading with includes
static async getAllDonations(filters = {}, pagination = {}, userRole = null) {
  const { category, location, available, startDate, endDate, approvalStatus } = filters;
  const { page = 1, limit = 20 } = pagination;

  const where = {};
  
  if (userRole !== "admin") {
    where.approvalStatus = "approved";
  } else if (approvalStatus) {
    where.approvalStatus = approvalStatus;
  }

  if (category) where.category = category;
  if (location) where.location = { [Op.like]: `%${location}%` };
  if (available !== undefined) where.isAvailable = available === "true";

  if (startDate || endDate) {
    where.createdAt = {};
    if (startDate) where.createdAt[Op.gte] = new Date(startDate);
    if (endDate) where.createdAt[Op.lte] = new Date(endDate);
  }

  const offset = (page - 1) * limit;

  const { rows, count } = await Donation.findAndCountAll({
    where,
    include: [
      {
        model: User,
        as: 'donor',
        attributes: ['id', 'name', 'email', 'avatarUrl', 'location'],
        required: false
      },
      {
        model: User,
        as: 'approver',
        attributes: ['id', 'name'],
        required: false
      }
    ],
    order: [["createdAt", "DESC"]],
    limit: parseInt(limit),
    offset: parseInt(offset),
    distinct: true, // Important for accurate count with includes
  });

  return {
    donations: rows,
    pagination: {
      total: count,
      page: parseInt(page),
      limit: parseInt(limit),
      totalPages: Math.ceil(count / limit),
      hasMore: offset + rows.length < count,
    },
  };
}
```

**Similar fixes needed in:**
- `getIncomingRequests()` - include donation and receiver info
- `getMyRequests()` - include donation info
- `getConversations()` - include user info
- `getPendingDonations()` - already includes donor (good!)

---

#### 3. **Inefficient Unread Count Queries**
**Impact:** MEDIUM - Frequent COUNT queries

**Location:** `backend/src/socket.js` multiple locations

**Issue:**
```javascript
// Executed on every message send/read
const unreadCount = await Message.count({
  where: {
    receiverId: parseInt(receiverId),
    isRead: false,
  },
});
```

**Fix - Add Caching:**
```javascript
// backend/src/services/cacheService.js
const NodeCache = require('node-cache');
const unreadCountCache = new NodeCache({ stdTTL: 60 }); // 60 second TTL

class CacheService {
  static async getUnreadCount(userId) {
    const cacheKey = `unread_count_${userId}`;
    let count = unreadCountCache.get(cacheKey);
    
    if (count === undefined) {
      count = await Message.count({
        where: {
          receiverId: userId,
          isRead: false,
        },
      });
      unreadCountCache.set(cacheKey, count);
    }
    
    return count;
  }
  
  static invalidateUnreadCount(userId) {
    unreadCountCache.del(`unread_count_${userId}`);
  }
  
  static incrementUnreadCount(userId) {
    const cacheKey = `unread_count_${userId}`;
    const current = unreadCountCache.get(cacheKey);
    if (current !== undefined) {
      unreadCountCache.set(cacheKey, current + 1);
    }
  }
  
  static decrementUnreadCount(userId, amount = 1) {
    const cacheKey = `unread_count_${userId}`;
    const current = unreadCountCache.get(cacheKey);
    if (current !== undefined) {
      unreadCountCache.set(cacheKey, Math.max(0, current - amount));
    }
  }
}

// Usage in socket.js
socket.on("send_message", async (data) => {
  // ... message creation ...
  
  // Increment cached count
  CacheService.incrementUnreadCount(receiverId);
  
  // Get count from cache
  const unreadCount = await CacheService.getUnreadCount(receiverId);
  io.to(`user_${receiverId}`).emit("unread_count", { count: unreadCount });
});
```

---

#### 4. **Missing Query Result Caching**
**Impact:** MEDIUM - Repeated queries for static data

**Recommended Caching Strategy:**

```javascript
// backend/src/services/cacheService.js (extended)
class CacheService {
  static donationCache = new NodeCache({ stdTTL: 300 }); // 5 minutes
  static userCache = new NodeCache({ stdTTL: 600 }); // 10 minutes
  static statsCache = new NodeCache({ stdTTL: 180 }); // 3 minutes
  
  // Cache donation by ID
  static async getDonation(id) {
    const cacheKey = `donation_${id}`;
    let donation = this.donationCache.get(cacheKey);
    
    if (!donation) {
      donation = await Donation.findByPk(id, {
        include: [
          { model: User, as: 'donor', attributes: ['id', 'name', 'avatarUrl'] }
        ]
      });
      if (donation) {
        this.donationCache.set(cacheKey, donation);
      }
    }
    
    return donation;
  }
  
  // Invalidate donation cache
  static invalidateDonation(id) {
    this.donationCache.del(`donation_${id}`);
  }
  
  // Cache user profile
  static async getUser(id) {
    const cacheKey = `user_${id}`;
    let user = this.userCache.get(cacheKey);
    
    if (!user) {
      user = await User.findByPk(id, {
        attributes: { exclude: ['password'] }
      });
      if (user) {
        this.userCache.set(cacheKey, user);
      }
    }
    
    return user;
  }
  
  // Cache admin stats
  static async getAdminStats() {
    const cacheKey = 'admin_stats';
    let stats = this.statsCache.get(cacheKey);
    
    if (!stats) {
      stats = await DonationController.getDonationStats();
      this.statsCache.set(cacheKey, stats);
    }
    
    return stats;
  }
  
  static invalidateAdminStats() {
    this.statsCache.del('admin_stats');
  }
}
```

---

### 🚀 API PERFORMANCE

#### 5. **Missing Response Compression**
**Impact:** MEDIUM - Large response payloads

**Current:** Compression middleware exists but not optimized

**Fix:**
```javascript
// backend/src/middleware/compression.js
const compression = require('compression');

module.exports = compression({
  // Compress all responses
  filter: (req, res) => {
    if (req.headers['x-no-compression']) {
      return false;
    }
    return compression.filter(req, res);
  },
  
  // Compression level (6 is good balance)
  level: 6,
  
  // Only compress responses larger than 1KB
  threshold: 1024,
  
  // Memory level (8 is default, good balance)
  memLevel: 8,
  
  // Compression strategy
  strategy: compression.Z_DEFAULT_STRATEGY
});
```

---

#### 6. **No API Response Caching Headers**
**Impact:** MEDIUM - Unnecessary repeated requests

**Fix:**
```javascript
// backend/src/middleware/cacheHeaders.js
const setCacheHeaders = (duration = 300) => {
  return (req, res, next) => {
    // Only cache GET requests
    if (req.method === 'GET') {
      res.set('Cache-Control', `public, max-age=${duration}`);
      res.set('Expires', new Date(Date.now() + duration * 1000).toUTCString());
    } else {
      res.set('Cache-Control', 'no-store, no-cache, must-revalidate, private');
    }
    next();
  };
};

// Usage in routes
router.get('/donations', setCacheHeaders(300), asyncHandler(async (req, res) => {
  // ... donation listing (cache for 5 minutes)
}));

router.get('/donations/:id', setCacheHeaders(600), asyncHandler(async (req, res) => {
  // ... single donation (cache for 10 minutes)
}));

// No caching for user-specific data
router.get('/donations/user/my-donations', setCacheHeaders(0), asyncHandler(async (req, res) => {
  // ... user's donations (no cache)
}));
```

---

#### 7. **Inefficient Pagination**
**Impact:** MEDIUM - Slow pagination on large datasets

**Issue:** Using OFFSET for pagination (slow on large offsets)

**Fix - Cursor-based Pagination:**
```javascript
// backend/src/controllers/donationController.js
static async getAllDonationsCursor(filters = {}, cursor = null, limit = 20, userRole = null) {
  const { category, location, available, approvalStatus } = filters;

  const where = {};
  
  if (userRole !== "admin") {
    where.approvalStatus = "approved";
  } else if (approvalStatus) {
    where.approvalStatus = approvalStatus;
  }

  if (category) where.category = category;
  if (location) where.location = { [Op.like]: `%${location}%` };
  if (available !== undefined) where.isAvailable = available === "true";
  
  // Cursor-based pagination
  if (cursor) {
    where.id = { [Op.lt]: cursor }; // Get items before cursor
  }

  const donations = await Donation.findAll({
    where,
    include: [
      {
        model: User,
        as: 'donor',
        attributes: ['id', 'name', 'avatarUrl'],
        required: false
      }
    ],
    order: [["id", "DESC"]], // Order by ID for consistent cursor
    limit: parseInt(limit) + 1, // Fetch one extra to check if more exist
  });

  const hasMore = donations.length > limit;
  const items = hasMore ? donations.slice(0, limit) : donations;
  const nextCursor = hasMore ? items[items.length - 1].id : null;

  return {
    donations: items,
    pagination: {
      nextCursor,
      hasMore,
      limit: parseInt(limit),
    },
  };
}
```

---


### 🐳 DOCKER PERFORMANCE

#### 8. **Inefficient Docker Images**
**Impact:** HIGH - Large image sizes, slow builds

**Current Backend Dockerfile Issues:**
```dockerfile
FROM node:18-alpine  # Good choice
WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production --ignore-scripts  # Good

COPY . .  # ❌ Copies everything including dev files

# No multi-stage build
# No layer optimization
```

**Optimized Backend Dockerfile:**
```dockerfile
# Stage 1: Dependencies
FROM node:18-alpine AS dependencies
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production --ignore-scripts && \
    npm cache clean --force

# Stage 2: Build (if needed for TypeScript, etc.)
FROM node:18-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci --ignore-scripts
COPY . .
# Add build steps if needed (e.g., TypeScript compilation)

# Stage 3: Production
FROM node:18-alpine AS production
WORKDIR /app

# Install dumb-init for proper signal handling
RUN apk add --no-cache dumb-init

# Copy only production dependencies
COPY --from=dependencies /app/node_modules ./node_modules

# Copy only necessary application files
COPY --chown=node:node src ./src
COPY --chown=node:node package*.json ./

# Create non-root user (already exists in alpine)
USER node

# Expose port
EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/health', (r) => process.exit(r.statusCode === 200 ? 0 : 1))"

# Use dumb-init to handle signals properly
ENTRYPOINT ["dumb-init", "--"]
CMD ["node", "src/server.js"]
```

**Optimized Frontend Dockerfile:**
```dockerfile
# Stage 1: Build
FROM ghcr.io/cirruslabs/flutter:3.27.1 AS build
WORKDIR /app

# Copy dependency files first (better caching)
COPY pubspec.* ./
RUN flutter pub get

# Copy source code
COPY . .

# Generate localization
RUN flutter gen-l10n

# Build web app with optimizations
RUN flutter build web \
    --release \
    --web-renderer canvaskit \
    --source-maps \
    --tree-shake-icons \
    --dart-define=FLUTTER_WEB_USE_SKIA=true

# Stage 2: Production
FROM nginx:alpine AS production

# Install security updates
RUN apk upgrade --no-cache

# Copy custom nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy built app
COPY --from=build /app/build/web /usr/share/nginx/html

# Add healthcheck
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost/health || exit 1

# Create health endpoint
RUN echo '<!DOCTYPE html><html><body>OK</body></html>' > /usr/share/nginx/html/health

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

**Optimized nginx.conf:**
```nginx
server {
    listen 80;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    # Gzip compression
    gzip on;
    gzip_vary on;
    gzip_min_length 1024;
    gzip_types text/plain text/css text/xml text/javascript 
               application/x-javascript application/xml+rss 
               application/javascript application/json;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    # Cache static assets
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # Cache Flutter assets
    location /assets/ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }

    # Don't cache index.html
    location = /index.html {
        add_header Cache-Control "no-cache, no-store, must-revalidate";
        expires 0;
    }

    # SPA routing
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Health check endpoint
    location /health {
        access_log off;
        return 200 "OK\n";
        add_header Content-Type text/plain;
    }
}
```

**Docker Compose Optimization:**
```yaml
version: '3.8'

networks:
  givingbridge_network:
    driver: bridge

services:
  db:
    image: mysql:8.0
    container_name: givingbridge_db
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: ${DB_ROOT_PASSWORD}
      MYSQL_DATABASE: ${DB_NAME}
      MYSQL_USER: ${DB_USER}
      MYSQL_PASSWORD: ${DB_PASSWORD}
    ports:
      - "3307:3306"
    volumes:
      - db_data:/var/lib/mysql
      - ./backend/sql/init.sql:/docker-entrypoint-initdb.d/init.sql
    networks:
      - givingbridge_network
    command:
      - --default-authentication-plugin=mysql_native_password
      - --bind-address=0.0.0.0
      # Performance optimizations
      - --innodb_buffer_pool_size=256M
      - --innodb_log_file_size=64M
      - --max_connections=200
      - --query_cache_size=0
      - --query_cache_type=0
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-u", "root", "-p${DB_ROOT_PASSWORD}"]
      timeout: 10s
      retries: 5
      interval: 10s
      start_period: 30s
    # Resource limits
    deploy:
      resources:
        limits:
          cpus: '1.0'
          memory: 512M
        reservations:
          cpus: '0.5'
          memory: 256M

  backend:
    build:
      context: ./backend
      dockerfile: Dockerfile
      # Use BuildKit for better caching
      cache_from:
        - givingbridge_backend:latest
    image: givingbridge_backend:latest
    container_name: givingbridge_backend
    restart: unless-stopped
    ports:
      - "3000:3000"
    environment:
      NODE_ENV: ${NODE_ENV:-production}
      DB_HOST: db
      DB_PORT: 3306
      DB_USER: ${DB_USER}
      DB_PASSWORD: ${DB_PASSWORD}
      DB_NAME: ${DB_NAME}
      JWT_SECRET: ${JWT_SECRET}
      FRONTEND_URL: ${FRONTEND_URL:-http://localhost:8080}
      PORT: 3000
    depends_on:
      db:
        condition: service_healthy
    networks:
      - givingbridge_network
    volumes:
      - ./backend/uploads:/app/uploads
      - ./backend/logs:/app/logs
    healthcheck:
      test: ["CMD", "node", "-e", "require('http').get('http://localhost:3000/health', (r) => process.exit(r.statusCode === 200 ? 0 : 1))"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s
    # Resource limits
    deploy:
      resources:
        limits:
          cpus: '1.0'
          memory: 512M
        reservations:
          cpus: '0.5'
          memory: 256M

  frontend:
    build:
      context: ./frontend
      dockerfile: Dockerfile
      cache_from:
        - givingbridge_frontend:latest
    image: givingbridge_frontend:latest
    container_name: givingbridge_frontend
    restart: unless-stopped
    ports:
      - "8080:80"
    depends_on:
      - backend
    networks:
      - givingbridge_network
    healthcheck:
      test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost/health"]
      interval: 30s
      timeout: 3s
      retries: 3
      start_period: 10s
    # Resource limits
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 128M
        reservations:
          cpus: '0.25'
          memory: 64M

volumes:
  db_data:
    driver: local
```

**Build Optimization Script:**
```bash
#!/bin/bash
# scripts/build-optimized.sh

# Enable BuildKit
export DOCKER_BUILDKIT=1
export COMPOSE_DOCKER_CLI_BUILD=1

# Build with cache
docker-compose build --parallel

# Prune unused images
docker image prune -f

echo "✅ Optimized build complete"
```

---

#### 9. **Missing Docker Layer Caching**
**Impact:** MEDIUM - Slow rebuilds

**.dockerignore for Backend:**
```
# .dockerignore
node_modules
npm-debug.log
.env
.env.local
.git
.gitignore
README.md
.vscode
.idea
coverage
.nyc_output
*.log
logs
uploads/*
!uploads/.gitkeep
__tests__
*.test.js
*.spec.js
.eslintrc.js
.prettierrc.js
jest.config.js
```

**.dockerignore for Frontend:**
```
# .dockerignore
.dart_tool
.packages
.pub-cache
.pub/
build/
.flutter-plugins
.flutter-plugins-dependencies
.idea
.vscode
*.log
.git
.gitignore
README.md
test/
integration_test/
*.md
```

---

### 📊 QUERY OPTIMIZATION

#### 10. **Slow Full-Text Search**
**Impact:** HIGH - Search queries are slow

**Current Issue:** Using LIKE queries for search

**Fix - Add Full-Text Search:**
```sql
-- Add full-text indexes
ALTER TABLE donations ADD FULLTEXT INDEX ft_donations_search (title, description, location);
ALTER TABLE users ADD FULLTEXT INDEX ft_users_search (name, email, location);
```

```javascript
// backend/src/services/searchService.js
class SearchService {
  static async searchDonations(query, filters = {}) {
    const { category, location } = filters;
    
    // Use full-text search
    const whereClause = sequelize.literal(
      `MATCH(title, description, location) AGAINST(:query IN NATURAL LANGUAGE MODE)`
    );
    
    const where = {
      [Op.and]: [
        whereClause,
        { approvalStatus: 'approved' },
        { isAvailable: true }
      ]
    };
    
    if (category) where.category = category;
    
    const donations = await Donation.findAll({
      where,
      replacements: { query },
      order: [
        [sequelize.literal(
          `MATCH(title, description, location) AGAINST('${query}' IN NATURAL LANGUAGE MODE)`
        ), 'DESC']
      ],
      limit: 50
    });
    
    return donations;
  }
}
```

---

#### 11. **Missing Query Monitoring**
**Impact:** MEDIUM - Can't identify slow queries

**Fix - Add Query Logging:**
```javascript
// backend/src/config/db.js
const sequelize = new Sequelize(config.database.name, config.database.user, config.database.password, {
  host: config.database.host,
  port: config.database.port,
  dialect: 'mysql',
  logging: (sql, timing) => {
    // Log slow queries (> 1 second)
    if (timing > 1000) {
      logger.warn('Slow query detected', {
        sql: sql.substring(0, 200),
        duration: timing,
        timestamp: new Date().toISOString()
      });
    }
    
    // Log all queries in development
    if (config.isDevelopment) {
      logger.debug('Query executed', {
        sql: sql.substring(0, 200),
        duration: timing
      });
    }
  },
  benchmark: true, // Enable query timing
  pool: {
    max: 10,
    min: 2,
    acquire: 30000,
    idle: 10000
  }
});
```

---

### 🎯 FRONTEND PERFORMANCE

#### 12. **Large Flutter Web Bundle**
**Impact:** HIGH - Slow initial load

**Current Issues:**
- No code splitting
- All assets loaded upfront
- No lazy loading of routes

**Fix - Implement Deferred Loading:**
```dart
// frontend/lib/core/routes/app_router.dart
import 'package:flutter/material.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const LandingScreen());
      
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      
      case '/dashboard':
        // Lazy load dashboard
        return MaterialPageRoute(
          builder: (_) => FutureBuilder(
            future: _loadDashboard(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                return snapshot.data as Widget;
              }
              return const LoadingScreen();
            },
          ),
        );
      
      // ... other routes
      
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Route not found: ${settings.name}')),
          ),
        );
    }
  }
  
  static Future<Widget> _loadDashboard() async {
    // Simulate deferred loading
    await Future.delayed(const Duration(milliseconds: 100));
    return const DashboardScreen();
  }
}
```

**Optimize Asset Loading:**
```yaml
# pubspec.yaml
flutter:
  assets:
    # Only include necessary assets
    - assets/images/logo.png
    - assets/images/placeholder.png
    # Don't include entire directories unless needed
```

**Image Optimization:**
```dart
// frontend/lib/widgets/common/optimized_image.dart
class OptimizedImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const OptimizedImage({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => Container(
        color: Colors.grey[200],
        child: const Center(child: CircularProgressIndicator()),
      ),
      errorWidget: (context, url, error) => Container(
        color: Colors.grey[300],
        child: const Icon(Icons.error),
      ),
      // Memory cache
      memCacheWidth: width?.toInt(),
      memCacheHeight: height?.toInt(),
      // Disk cache
      maxWidthDiskCache: 1000,
      maxHeightDiskCache: 1000,
    );
  }
}
```

---

#### 13. **Inefficient State Management**
**Impact:** MEDIUM - Unnecessary rebuilds

**Issue:** Provider notifyListeners() called too frequently

**Fix - Selective Rebuilds:**
```dart
// frontend/lib/providers/donation_provider.dart
class DonationProvider extends ChangeNotifier {
  List<Donation> _donations = [];
  bool _isLoading = false;
  String? _error;
  
  // Getters
  List<Donation> get donations => _donations;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Only notify when necessary
  Future<void> fetchDonations() async {
    if (_isLoading) return; // Prevent duplicate calls
    
    _setLoading(true);
    
    try {
      final response = await ApiService.getDonations();
      
      if (response.isSuccess) {
        _donations = response.data!.items;
        _error = null;
      } else {
        _error = response.error;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }
  
  void _setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }
  
  // Batch updates
  void updateDonation(Donation donation) {
    final index = _donations.indexWhere((d) => d.id == donation.id);
    if (index != -1) {
      _donations[index] = donation;
      notifyListeners(); // Only notify once
    }
  }
}
```

**Use Selector for Specific Data:**
```dart
// Instead of Consumer (rebuilds on any change)
Consumer<DonationProvider>(
  builder: (context, provider, child) {
    return Text('${provider.donations.length} donations');
  },
)

// Use Selector (rebuilds only when specific data changes)
Selector<DonationProvider, int>(
  selector: (context, provider) => provider.donations.length,
  builder: (context, count, child) {
    return Text('$count donations');
  },
)
```

---

