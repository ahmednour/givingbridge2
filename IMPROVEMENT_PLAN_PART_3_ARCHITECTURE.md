# 🚨 COMPREHENSIVE IMPROVEMENT PLAN - PART 3: ARCHITECTURE

## 🧱 ARCHITECTURE REFACTOR PLAN

### 📁 CURRENT ARCHITECTURE ISSUES

**Problems:**
1. Controllers contain business logic (should be in services)
2. No clear separation between data access and business logic
3. Models have associations defined inline (circular dependency risk)
4. No repository pattern for data access
5. Middleware mixed with business logic
6. No clear error handling strategy
7. Socket.IO logic mixed with business logic

---

### 🎯 PROPOSED CLEAN ARCHITECTURE

```
backend/
├── src/
│   ├── api/                    # API Layer (Express routes & controllers)
│   │   ├── controllers/        # Thin controllers (request/response only)
│   │   ├── routes/             # Route definitions
│   │   ├── middleware/         # Request/response middleware
│   │   └── validators/         # Request validation schemas
│   │
│   ├── core/                   # Core Business Logic
│   │   ├── services/           # Business logic services
│   │   ├── use-cases/          # Application use cases
│   │   └── entities/           # Business entities (domain models)
│   │
│   ├── infrastructure/         # External Services & Data Access
│   │   ├── database/
│   │   │   ├── models/         # Sequelize models
│   │   │   ├── repositories/   # Data access layer
│   │   │   └── migrations/     # Database migrations
│   │   ├── cache/              # Caching layer (Redis)
│   │   ├── storage/            # File storage
│   │   ├── email/              # Email service
│   │   └── socket/             # Socket.IO handlers
│   │
│   ├── shared/                 # Shared Utilities
│   │   ├── config/             # Configuration
│   │   ├── constants/          # Constants & enums
│   │   ├── errors/             # Custom error classes
│   │   ├── utils/              # Utility functions
│   │   └── types/              # TypeScript types (if migrating)
│   │
│   └── server.js               # Application entry point
│
└── tests/                      # Test files mirror src structure
    ├── unit/
    ├── integration/
    └── e2e/
```

---

### 🔄 REFACTORING STEPS

#### Step 1: Create Repository Layer

**Purpose:** Separate data access from business logic

```javascript
// backend/src/infrastructure/database/repositories/BaseRepository.js
class BaseRepository {
  constructor(model) {
    this.model = model;
  }

  async findById(id, options = {}) {
    return await this.model.findByPk(id, options);
  }

  async findOne(where, options = {}) {
    return await this.model.findOne({ where, ...options });
  }

  async findAll(options = {}) {
    return await this.model.findAll(options);
  }

  async findAndCountAll(options = {}) {
    return await this.model.findAndCountAll(options);
  }

  async create(data, options = {}) {
    return await this.model.create(data, options);
  }

  async update(id, data, options = {}) {
    const record = await this.findById(id);
    if (!record) {
      throw new NotFoundError(`${this.model.name} not found`);
    }
    return await record.update(data, options);
  }

  async delete(id, options = {}) {
    const record = await this.findById(id);
    if (!record) {
      throw new NotFoundError(`${this.model.name} not found`);
    }
    return await record.destroy(options);
  }

  async count(where = {}) {
    return await this.model.count({ where });
  }

  async exists(where) {
    const count = await this.count(where);
    return count > 0;
  }
}

module.exports = BaseRepository;
```

```javascript
// backend/src/infrastructure/database/repositories/DonationRepository.js
const BaseRepository = require('./BaseRepository');
const Donation = require('../models/Donation');
const User = require('../models/User');
const { Op } = require('sequelize');

class DonationRepository extends BaseRepository {
  constructor() {
    super(Donation);
  }

  async findApprovedDonations(filters = {}, pagination = {}) {
    const { category, location, available } = filters;
    const { page = 1, limit = 20 } = pagination;

    const where = { approvalStatus: 'approved' };

    if (category) where.category = category;
    if (location) where.location = { [Op.like]: `%${location}%` };
    if (available !== undefined) where.isAvailable = available;

    const offset = (page - 1) * limit;

    return await this.findAndCountAll({
      where,
      include: [
        {
          model: User,
          as: 'donor',
          attributes: ['id', 'name', 'avatarUrl', 'location'],
        },
      ],
      order: [['createdAt', 'DESC']],
      limit: parseInt(limit),
      offset: parseInt(offset),
      distinct: true,
    });
  }

  async findPendingDonations(pagination = {}) {
    const { page = 1, limit = 20 } = pagination;
    const offset = (page - 1) * limit;

    return await this.findAndCountAll({
      where: { approvalStatus: 'pending' },
      include: [
        {
          model: User,
          as: 'donor',
          attributes: ['id', 'name', 'email', 'role'],
        },
      ],
      order: [['createdAt', 'ASC']],
      limit: parseInt(limit),
      offset: parseInt(offset),
      distinct: true,
    });
  }

  async findByDonor(donorId) {
    return await this.findAll({
      where: { donorId },
      order: [['createdAt', 'DESC']],
    });
  }

  async updateApprovalStatus(id, status, adminId, reason = null) {
    return await this.update(id, {
      approvalStatus: status,
      approvedBy: adminId,
      approvedAt: new Date(),
      rejectionReason: reason,
      isAvailable: status === 'approved',
    });
  }

  async getDonationStats() {
    const [total, available, pending, approved, rejected] = await Promise.all([
      this.count(),
      this.count({ isAvailable: true }),
      this.count({ approvalStatus: 'pending' }),
      this.count({ approvalStatus: 'approved' }),
      this.count({ approvalStatus: 'rejected' }),
    ]);

    const categories = await Promise.all([
      this.count({ category: 'food' }),
      this.count({ category: 'clothes' }),
      this.count({ category: 'books' }),
      this.count({ category: 'electronics' }),
      this.count({ category: 'other' }),
    ]);

    return {
      total,
      available,
      pending,
      approved,
      rejected,
      categories: {
        food: categories[0],
        clothes: categories[1],
        books: categories[2],
        electronics: categories[3],
        other: categories[4],
      },
    };
  }
}

module.exports = new DonationRepository();
```

---

#### Step 2: Create Service Layer

**Purpose:** Encapsulate business logic

```javascript
// backend/src/core/services/DonationService.js
const donationRepository = require('../../infrastructure/database/repositories/DonationRepository');
const userRepository = require('../../infrastructure/database/repositories/UserRepository');
const notificationService = require('../../infrastructure/email/NotificationService');
const cacheService = require('../../infrastructure/cache/CacheService');
const { ValidationError, NotFoundError, ForbiddenError } = require('../../shared/errors');

class DonationService {
  async getAllDonations(filters, pagination, userRole) {
    // Check cache first
    const cacheKey = `donations:${JSON.stringify({ filters, pagination, userRole })}`;
    const cached = await cacheService.get(cacheKey);
    if (cached) return cached;

    // Fetch from repository
    const result = userRole === 'admin'
      ? await donationRepository.findAll(filters, pagination)
      : await donationRepository.findApprovedDonations(filters, pagination);

    // Cache result
    await cacheService.set(cacheKey, result, 300); // 5 minutes

    return result;
  }

  async getDonationById(id, userRole) {
    const donation = await donationRepository.findById(id, {
      include: [
        { model: User, as: 'donor', attributes: ['id', 'name', 'avatarUrl'] },
      ],
    });

    if (!donation) {
      throw new NotFoundError('Donation not found');
    }

    // Non-admin users can only see approved donations
    if (userRole !== 'admin' && donation.approvalStatus !== 'approved') {
      throw new ForbiddenError('You do not have permission to view this donation');
    }

    return donation;
  }

  async createDonation(donationData, donorId) {
    // Validate donor exists
    const donor = await userRepository.findById(donorId);
    if (!donor) {
      throw new NotFoundError('Donor not found');
    }

    // Create donation with pending status
    const donation = await donationRepository.create({
      ...donationData,
      donorId: donor.id,
      donorName: donor.name,
      approvalStatus: 'pending',
      status: 'available',
    });

    // Invalidate cache
    await cacheService.invalidatePattern('donations:*');

    // Notify admins about new donation
    await notificationService.notifyAdminsNewDonation(donation);

    return donation;
  }

  async updateDonation(id, updateData, userId, userRole) {
    const donation = await donationRepository.findById(id);

    if (!donation) {
      throw new NotFoundError('Donation not found');
    }

    // Check ownership
    if (donation.donorId !== userId && userRole !== 'admin') {
      throw new ForbiddenError('You can only update your own donations');
    }

    // Update donation
    const updated = await donationRepository.update(id, updateData);

    // Invalidate cache
    await cacheService.invalidatePattern('donations:*');
    await cacheService.delete(`donation:${id}`);

    return updated;
  }

  async deleteDonation(id, userId, userRole) {
    const donation = await donationRepository.findById(id);

    if (!donation) {
      throw new NotFoundError('Donation not found');
    }

    // Check ownership
    if (donation.donorId !== userId && userRole !== 'admin') {
      throw new ForbiddenError('You can only delete your own donations');
    }

    await donationRepository.delete(id);

    // Invalidate cache
    await cacheService.invalidatePattern('donations:*');
    await cacheService.delete(`donation:${id}`);
  }

  async approveDonation(donationId, adminId) {
    const donation = await donationRepository.findById(donationId);

    if (!donation) {
      throw new NotFoundError('Donation not found');
    }

    if (donation.approvalStatus === 'approved') {
      throw new ValidationError('Donation is already approved');
    }

    // Update status
    const updated = await donationRepository.updateApprovalStatus(
      donationId,
      'approved',
      adminId
    );

    // Invalidate cache
    await cacheService.invalidatePattern('donations:*');
    await cacheService.delete(`donation:${donationId}`);

    // Notify donor
    const donor = await userRepository.findById(donation.donorId);
    if (donor) {
      await notificationService.sendDonationApprovalNotification(
        donor,
        updated,
        'approved'
      );
    }

    return updated;
  }

  async rejectDonation(donationId, adminId, reason) {
    if (!reason || reason.trim().length < 10) {
      throw new ValidationError('Rejection reason must be at least 10 characters');
    }

    const donation = await donationRepository.findById(donationId);

    if (!donation) {
      throw new NotFoundError('Donation not found');
    }

    if (donation.approvalStatus === 'rejected') {
      throw new ValidationError('Donation is already rejected');
    }

    // Update status
    const updated = await donationRepository.updateApprovalStatus(
      donationId,
      'rejected',
      adminId,
      reason
    );

    // Invalidate cache
    await cacheService.invalidatePattern('donations:*');
    await cacheService.delete(`donation:${donationId}`);

    // Notify donor
    const donor = await userRepository.findById(donation.donorId);
    if (donor) {
      await notificationService.sendDonationApprovalNotification(
        donor,
        updated,
        'rejected',
        reason
      );
    }

    return updated;
  }

  async getDonationStats() {
    // Check cache
    const cached = await cacheService.get('donation:stats');
    if (cached) return cached;

    const stats = await donationRepository.getDonationStats();

    // Cache for 3 minutes
    await cacheService.set('donation:stats', stats, 180);

    return stats;
  }
}

module.exports = new DonationService();
```

---

#### Step 3: Simplify Controllers

**Purpose:** Controllers should only handle HTTP concerns

```javascript
// backend/src/api/controllers/DonationController.js
const donationService = require('../../core/services/DonationService');
const { asyncHandler } = require('../../shared/utils/asyncHandler');
const { sendSuccessResponse, sendErrorResponse } = require('../../shared/utils/responseHelper');

class DonationController {
  // Get all donations
  static getAllDonations = asyncHandler(async (req, res) => {
    const filters = {
      category: req.query.category,
      location: req.query.location,
      available: req.query.available,
      startDate: req.query.startDate,
      endDate: req.query.endDate,
      approvalStatus: req.query.approvalStatus,
    };

    const pagination = {
      page: parseInt(req.query.page) || 1,
      limit: parseInt(req.query.limit) || 20,
    };

    const result = await donationService.getAllDonations(
      filters,
      pagination,
      req.user?.role
    );

    sendSuccessResponse(res, result, 'Donations retrieved successfully');
  });

  // Get donation by ID
  static getDonationById = asyncHandler(async (req, res) => {
    const donation = await donationService.getDonationById(
      req.params.id,
      req.user?.role
    );

    sendSuccessResponse(res, { donation }, 'Donation retrieved successfully');
  });

  // Create donation
  static createDonation = asyncHandler(async (req, res) => {
    const donation = await donationService.createDonation(
      req.body,
      req.user.id
    );

    sendSuccessResponse(
      res,
      { donation },
      'Donation created successfully',
      201
    );
  });

  // Update donation
  static updateDonation = asyncHandler(async (req, res) => {
    const donation = await donationService.updateDonation(
      req.params.id,
      req.body,
      req.user.id,
      req.user.role
    );

    sendSuccessResponse(res, { donation }, 'Donation updated successfully');
  });

  // Delete donation
  static deleteDonation = asyncHandler(async (req, res) => {
    await donationService.deleteDonation(
      req.params.id,
      req.user.id,
      req.user.role
    );

    sendSuccessResponse(res, null, 'Donation deleted successfully');
  });

  // Approve donation (admin only)
  static approveDonation = asyncHandler(async (req, res) => {
    const donation = await donationService.approveDonation(
      req.params.id,
      req.user.id
    );

    sendSuccessResponse(res, { donation }, 'Donation approved successfully');
  });

  // Reject donation (admin only)
  static rejectDonation = asyncHandler(async (req, res) => {
    const donation = await donationService.rejectDonation(
      req.params.id,
      req.user.id,
      req.body.reason
    );

    sendSuccessResponse(res, { donation }, 'Donation rejected successfully');
  });

  // Get donation statistics (admin only)
  static getDonationStats = asyncHandler(async (req, res) => {
    const stats = await donationService.getDonationStats();

    sendSuccessResponse(res, stats, 'Statistics retrieved successfully');
  });
}

module.exports = DonationController;
```

---

