# SellUp MVP E2E Testing

## Quick Start

1. **Install dependencies**:
   ```bash
   yarn install
   ```

2. **Install Playwright browsers**:
   ```bash
   yarn run test:install
   ```

3. **Start all development servers** (in separate terminals):
   ```bash
   # Backend API
   cd sellup-api && yarn start:dev
   
   # Marketplace
   cd sellup-marketplace && yarn dev
   
   # Admin
   cd sellup-admin && yarn dev
   
   # Dealer
   cd sellup-dealer && yarn dev
   ```

4. **Run tests**:
   ```bash
   # All tests
   yarn run test:e2e
   
   # Specific project
   yarn run test:e2e:marketplace
   yarn run test:e2e:admin
   yarn run test:e2e:dealer
   yarn run test:e2e:integration
   
   # With UI
   yarn run test:e2e:ui
   ```

## Test Structure

```
e2e/
├── tests/
│   ├── admin/           # Admin platform tests
│   ├── dealer/          # Dealer dashboard tests
│   ├── marketplace/     # Customer marketplace tests
│   └── integration/     # Cross-app integration tests
├── utils/              # Shared utilities
├── pages/              # Page object models
├── fixtures/           # Test fixtures
└── config/             # Configuration
```

## Key Features

- ✅ **Multi-application testing** across Admin, Dealer, and Marketplace
- ✅ **Complete user journeys** from product creation to customer purchase
- ✅ **Authentication scenarios** for all user types
- ✅ **Cross-application integration** tests
- ✅ **Page object models** for maintainable tests
- ✅ **Dynamic test data** generation with Faker.js
- ✅ **Parallel execution** for faster test runs

## Test Coverage

### Admin Tests
- Authentication and security
- SPU (Product) management
- Dealer management
- Order monitoring
- Coupon creation

### Dealer Tests  
- Authentication and profile
- Shop setup and configuration
- Inventory management
- Order processing

### Marketplace Tests
- Customer authentication and registration
- Product browsing, search, and filtering
- Shopping cart management
- Checkout with PayPal and HitPay payments
- Order completion with multiple payment options
- **Dealer store guest experience** - browsing and purchasing without login
- **Quick buy functionality** - instant checkout from dealer stores
- **Guest order tracking** - order status without account creation

### Integration Tests
- End-to-end purchase flow
- Coupon workflows
- Cross-application navigation

## Test Accounts

- **Admin**: admin@example.com / password123
- **Dealer**: dealer@example.com / password123 (Code: D001)
- **Customer**: customer@example.com / password123

## Frontend OpenAPI Integration

The frontend uses auto-generated TypeScript types from the backend API:

- **Type Definitions**: `/sellup-frontend/common/types/schema.d.ts`
- **Generation Command**: `yarn openapi:build` (from sellup-frontend directory)
- **Auto-generated**: Types are generated from the NestJS backend OpenAPI specification
- **Usage**: Import types for API requests, responses, and form validation

## Development

When adding new tests:

1. Use page object models in `/e2e/pages/`
2. Leverage utilities in `/e2e/utils/`
3. Follow naming conventions: `feature-name.spec.ts`
4. Add proper test data using factories
5. Ensure tests are independent and can run in parallel

## Troubleshooting

- Ensure all development servers are running
- Check that test accounts exist in the database
- Verify network connectivity between applications
- Use `--headed` flag to see tests run in browser
- Check test reports at `/e2e/reports/`
