name: "SellUp MVP: Multi-Platform Marketplace for New and Pre-Owned Electronics"
description: |

## Purpose
Build a production-ready multi-platform marketplace system where dealers list new and pre-owned electronics, customers browse and purchase devices with optional trade-ins, and the platform manages SPU catalogs, order fulfillment, and payment settlements. The system consists of three React frontend apps (Admin, Dealer, Marketplace) with Tailwind CSS and Tailwind UI components, sharing common components, backed by a NestJS API with PostgreSQL.

## Core Principles
1. **Context is King**: Include ALL necessary documentation, business logic, and technical patterns
2. **Validation Loops**: Provide executable tests/lints the AI can run and fix
3. **Information Dense**: Use keywords and patterns from the existing SellUp codebase
4. **Progressive Success**: Start with core features, validate, then enhance
5. **Multi-Agent Coordination**: Leverage specialized agents for parallel development

---

## Goal
Create a B2C marketplace platform where:
- SellUp administrators manage standardized product catalogs (SPUs)
- Dealers list and manage inventory against SPUs (both new and pre-owned)
- Customers browse, compare, and purchase new or pre-owned devices with trade-in options
- Guest users can browse and purchase without registration (account auto-created post-payment)
- System handles order fulfillment and payment settlements
- Three separate frontend apps serve different user roles

## Why
- **Business value**: Expands from buy-back service to full marketplace for both new and pre-owned devices
- **Market opportunity**: Tap into both new device sales and growing pre-owned electronics market
- **Network effects**: Leverage existing dealer network and inventory
- **Problems solved**: Fragmented market, trust issues, price discovery, single platform for new and used devices

## What
A multi-platform system consisting of:
- **Admin App**: SPU management, dealer approval, system configuration
- **Dealer App**: Inventory management, order fulfillment, analytics
- **Marketplace App**: Customer browsing, purchasing, trade-ins
- **Backend API**: NestJS with Prisma ORM, JWT auth, repository pattern
- **Common Package**: Shared UI components, hooks, utilities (ALL reusable components go here to avoid duplication)
- **UI Framework**: Tailwind CSS for styling with Tailwind UI component library

### Success Criteria
- [ ] SPU catalog system with schema validation
- [ ] Dealer inventory management with bulk upload for new and pre-owned devices
- [ ] Customer browsing with advanced filtering (including condition: new/pre-owned)
- [ ] Guest checkout flow with auto-account creation post-payment
- [ ] Trade-in integration with existing buy-back service
- [ ] Multi-step checkout with payment processing
- [ ] Order fulfillment workflow with status tracking
- [ ] Refund request system with dealer/admin approval workflow
- [ ] Chat messaging between customer and dealer for refunds (pull-based)
- [ ] Weekly settlement process with fee calculations
- [ ] All tests pass with 95% coverage
- [ ] Playwright E2E tests for critical user journeys

## All Needed Context

### Documentation & References
```yaml
# MUST READ - Include these in your context window
- file: sellup-api/prisma/schema.prisma
  why: Complete database schema with all models and relationships
  
- file: sellup-api/CLAUDE.md
  why: Backend-specific patterns, NestJS conventions, repository pattern
  
- file: sellup-frontend/CLAUDE.md
  why: Frontend architecture, multi-app setup, shared components
  
- file: CLAUDE.md
  why: Project overview, tech stack, agent orchestration strategy
  
- url: https://docs.nestjs.com/techniques/database
  why: Prisma integration with NestJS patterns
  
- url: https://tanstack.com/query/latest
  why: State management for server state in React
  
- url: https://react-hook-form.com/
  why: Form handling and validation patterns
  
- url: https://playwright.dev/docs/test-fixtures
  why: E2E testing patterns with Page Object Model

- reference: backmarket.com, swappie.com, reebelo.sg, apple.com/shop
  why: UI/UX patterns for new and pre-owned electronics marketplaces
```

### Current Codebase Structure
```bash
sellup-mvp/
├── sellup-api/                    # NestJS backend (in devcontainer)
│   ├── src/
│   │   ├── modules/              # Feature modules
│   │   ├── common/               # Shared utilities
│   │   └── main.ts              # Application entry
│   ├── prisma/
│   │   ├── schema.prisma        # Database schema
│   │   └── migrations/          # Database migrations
│   ├── test/                    # Test files
│   └── .devcontainer/           # VSCode devcontainer config
│
├── sellup-frontend/             # React frontend monorepo
│   ├── apps/
│   │   ├── admin/              # Admin dashboard
│   │   ├── dealer/             # Dealer portal
│   │   └── marketplace/        # Customer marketplace
│   ├── common/                 # Shared components
│   ├── tests/                  # Playwright E2E tests
│   └── package.json           # Workspace configuration
│
└── CLAUDE.md                   # Project configuration
```

### Desired Features & Modules
```bash
sellup-api/src/modules/
├── spu/                        # Product master management
│   ├── spu.controller.ts
│   ├── spu.service.ts
│   ├── spu.repository.ts
│   └── dto/
│
├── inventory/                  # Dealer inventory management
│   ├── inventory.controller.ts
│   ├── inventory.service.ts
│   ├── inventory.repository.ts
│   └── dto/
│
├── catalog/                    # Customer browsing
│   ├── catalog.controller.ts
│   ├── catalog.service.ts
│   └── dto/
│
├── trade-in/                   # Trade-in integration
│   ├── trade-in.controller.ts
│   ├── trade-in.service.ts
│   └── dto/
│
├── order/                      # Order management
│   ├── order.controller.ts
│   ├── order.service.ts
│   ├── order.repository.ts
│   └── dto/
│
├── refund/                     # Refund management
│   ├── refund.controller.ts
│   ├── refund.service.ts
│   ├── refund.repository.ts
│   └── dto/
│
├── chat/                       # Chat messaging for refunds
│   ├── chat.controller.ts
│   ├── chat.service.ts
│   ├── chat.repository.ts
│   └── dto/
│
└── settlement/                 # Payment settlement
    ├── settlement.controller.ts
    ├── settlement.service.ts
    └── dto/

sellup-frontend/
├── apps/admin/src/
│   ├── pages/
│   │   ├── SpuManagement/
│   │   ├── DealerApproval/
│   │   └── Analytics/
│   └── components/
│
├── apps/dealer/src/
│   ├── pages/
│   │   ├── Inventory/
│   │   ├── Orders/
│   │   └── Settlement/
│   └── components/
│
├── apps/marketplace/src/
│   ├── pages/
│   │   ├── Browse/
│   │   ├── Product/
│   │   ├── Checkout/
│   │   ├── TradeIn/
│   │   └── Refund/
│   └── components/
│
└── common/
    ├── types/
    │   └── schema.d.ts      # AUTO-GENERATED API types (yarn openapi:build)
    ├── src/
    │   ├── components/      # ALL shared UI components to avoid DRY
    │   │   ├── ProductCard/ # Used by all apps for product display
    │   │   ├── FilterSidebar/ # Shared filtering UI
    │   │   ├── PriceDisplay/ # Consistent price formatting
    │   │   ├── DataTable/   # Reusable table component
    │   │   ├── FormFields/  # ALL custom form inputs (React Hook Form + Zod)
    │   │   │   ├── TextInput.tsx
    │   │   │   ├── EmailInput.tsx
    │   │   │   ├── PhoneInput.tsx
    │   │   │   ├── PriceInput.tsx
    │   │   │   ├── SelectInput.tsx
    │   │   │   ├── DatePicker.tsx
    │   │   │   ├── FileUpload.tsx
    │   │   │   └── TextArea.tsx
    │   │   ├── Modals/      # Shared modal patterns
    │   │   ├── Buttons/     # Button components
    │   │   ├── Cards/       # Card layouts
    │   │   └── Navigation/  # Nav components
    │   └── hooks/           # Shared React hooks
    │       ├── useAuth/     # Authentication logic
    │       ├── useApi/      # API client wrapper
    │       └── useForm/     # Form utilities
```

### Known Gotchas & Library Quirks
```typescript
// CRITICAL: ALL changes MUST be documented in CHANGELOG.md for future context
// CRITICAL: Update CHANGELOG.md IMMEDIATELY after implementing any feature/fix
// CRITICAL: TypeScript STRICT MODE - NO any, unknown, or never types allowed
// CRITICAL: Always define proper types - use generated types from schema.d.ts
// CRITICAL: ALL reusable components MUST go in common/ to avoid duplication across apps
// CRITICAL: App-specific components should ONLY be for unique business logic, not UI patterns
// CRITICAL: Use React Hook Form with Zod for ALL forms - no exceptions
// CRITICAL: Custom form inputs go in common/components/FormFields for reuse
// CRITICAL: EVERY form must have autoFocus on first input for accessibility
// CRITICAL: ALL inputs must have proper ARIA attributes and keyboard navigation
// CRITICAL: ALL inputs must have data-testid for Playwright testing
// CRITICAL: Handle server validation errors - map to specific form fields
// CRITICAL: Show toast notifications using existing util for all server responses
// CRITICAL: Frontend types are AUTO-GENERATED - run yarn openapi:build for latest types
// CRITICAL: Generated types available at sellup-frontend/common/types/schema.d.ts
// CRITICAL: NestJS uses dependency injection - always use constructor injection
// CRITICAL: Prisma transactions require $transaction wrapper
// CRITICAL: React Query mutations need invalidateQueries after success
// CRITICAL: Yarn workspaces require explicit workspace: protocol for local deps
// CRITICAL: Playwright MCP browser tools require proper element references
// CRITICAL: JWT tokens expire - implement refresh token rotation
// CRITICAL: File uploads need multer configuration in NestJS
// CRITICAL: CORS must be configured for multi-app architecture
// CRITICAL: API PORT variable (3000, 3010, 3020) for different worktrees
// CRITICAL: Use host.docker.internal for database/email on host machine from devcontainer
// CRITICAL: Environment variables need separate .env files per app
// CRITICAL: Guest checkout requires session management until account creation
// CRITICAL: Auto-account creation must handle email conflicts gracefully
// CRITICAL: PayPal requires webhook configuration for payment confirmations
// CRITICAL: HitPay requires signature verification for webhook security
// CRITICAL: Refund requests limited to one per order - enforce at DB level
// CRITICAL: Chat messages use polling (5s intervals) not WebSockets for simplicity
// CRITICAL: Image uploads limited to 5 per message - validate both client and server
```

## Implementation Blueprint

### Data Models and Structure

```yaml
# See: sellup-api/prisma/schema.prisma for complete database schema
# All models, enums, and relationships are defined there
```

### List of Tasks to be Completed

```yaml
Epic 1: Core Backend Infrastructure
Task 1.1: Database Schema & Prisma Setup
  DELEGATE TO: nestjs-backend-expert
  - REFERENCE sellup-api/prisma/schema.prisma for data models
  - Run yarn migrate:reset to rebuild database
  - Run yarn seed:data for initial SPU data
  - Run yarn seed:dev for test users and inventory
  - PATTERN: Repository pattern from existing modules

Task 1.2: SPU Management Module
  DELEGATE TO: nestjs-backend-expert
  - CREATE src/modules/spu/ with full CRUD operations
  - Implement schema validation for specifications
  - Add OpenAPI decorators for Swagger docs at /api-docs
  - PATTERN: Follow existing module structure

Task 1.3: Inventory Management Module
  DELEGATE TO: nestjs-backend-expert
  - CREATE src/modules/inventory/ with dealer-scoped operations
  - Implement bulk upload via CSV
  - Add image upload with validation
  - PATTERN: Use existing file upload patterns

Epic 2: Frontend Foundation
Task 2.1: Common Components Package (CRITICAL for DRY)
  DELEGATE TO: react-tailwindcss
  - CREATE common/src/components/ for ALL shared UI components
  - Implement reusable: ProductCard, FilterSidebar, PriceDisplay
  - Add DataTable, FormFields, Modals, Buttons, Cards, Navigation
  - Build once, use everywhere - NO duplication across apps
  - Add responsive design with Tailwind CSS and Tailwind UI
  - PATTERN: Extract ANY component used in 2+ apps to common/

Task 2.2: Admin App - SPU Management
  DELEGATE TO: react-tailwindcss
  - CREATE apps/admin/src/pages/SpuManagement/
  - Implement CRUD UI for SPUs with form validation
  - Add specs schema editor with JSON validation
  - PATTERN: Use React Hook Form with Zod

Task 2.3: Dealer App - Inventory Interface
  DELEGATE TO: react-tailwindcss
  - CREATE apps/dealer/src/pages/Inventory/
  - Build listing form with SPU selector
  - Implement bulk upload interface
  - PATTERN: TanStack Query for data fetching

Epic 3: Customer Experience
Task 3.1: Marketplace Browsing & Filtering
  DELEGATE TO: react-tailwindcss
  - CREATE apps/marketplace/src/pages/Browse/
  - Implement category navigation and filtering
  - Add search with debouncing
  - PATTERN: URL-based state management

Task 3.2: Product Detail & Comparison
  DELEGATE TO: react-tailwindcss
  - CREATE apps/marketplace/src/pages/Product/
  - Show all SKUs with comparison table
  - Highlight recommended product algorithmically
  - PATTERN: Server-side data fetching

Task 3.3: Trade-In Integration
  DELEGATE TO: nestjs-backend-expert & react-tailwindcss
  PARALLEL:
    - Backend: Trade-in quote API integration
    - Frontend: Trade-in widget on PDP
  - Connect to existing buy-back service
  - Apply credit to cart

Epic 4: Order & Fulfillment
Task 4.1: Checkout Flow Implementation
  DELEGATE TO: react-tailwindcss
  - CREATE apps/marketplace/src/pages/Checkout/
  - Guest checkout without login requirement
  - Multi-step form with validation
  - Payment integration (PayPal and HitPay)
  - Auto-account creation post-payment
  - PATTERN: Step-based state machine with session storage

Task 4.2: Order Management Backend
  DELEGATE TO: nestjs-backend-expert
  - CREATE src/modules/order/ with status workflow
  - Handle guest orders with session-based tracking
  - Auto-create customer account after payment success
  - Implement order routing to dealers
  - Add notification triggers
  - PATTERN: Event-driven with NestJS events

Task 4.3: Dealer Fulfillment Dashboard
  DELEGATE TO: react-tailwindcss
  - CREATE apps/dealer/src/pages/Orders/
  - Order list with status updates
  - Shipping label generation
  - PATTERN: Real-time updates with WebSocket

Epic 5: Refund Management System
Task 5.1: Refund Request Backend
  DELEGATE TO: nestjs-backend-expert
  - CREATE src/modules/refund/ with approval workflow
  - Implement one-refund-per-order constraint
  - Dealer and admin approval/rejection logic
  - Status transition management
  - PATTERN: State machine pattern for status flow

Task 5.2: Chat Messaging System
  DELEGATE TO: nestjs-backend-expert
  - CREATE src/modules/chat/ for refund discussions
  - Pull-based messaging (polling, not WebSocket)
  - Support text and up to 5 images per message
  - Mark as read functionality
  - PATTERN: REST API with pagination

Task 5.3: Refund UI - Customer Side
  DELEGATE TO: react-tailwindcss
  - CREATE apps/marketplace/src/pages/Refund/
  - Refund request form with reason
  - Chat interface with image upload
  - Pull-based message refresh (polling)
  - PATTERN: React Query with refetch intervals

Task 5.4: Refund Management - Dealer/Admin
  DELEGATE TO: react-tailwindcss
  - Dealer: Refund approval/rejection interface
  - Admin: Override controls for refund decisions
  - Chat participation for both roles
  - PATTERN: Role-based UI components

Epic 6: Settlement & Reporting
Task 6.1: Settlement Process Backend
  DELEGATE TO: nestjs-backend-expert
  - CREATE src/modules/settlement/ with batch processing
  - Weekly payout calculation with fees
  - Include refund deductions in calculations
  - Generate CSV reports
  - PATTERN: Cron job with NestJS schedule

Task 6.2: Financial Dashboard
  DELEGATE TO: react-tailwindcss
  - CREATE apps/dealer/src/pages/Settlement/
  - Show earnings, fees, pending payouts, refunds
  - Export functionality
  - PATTERN: Data visualization with charts

Epic 7: Testing & Quality
Task 7.1: Backend Unit & Integration Tests
  DELEGATE TO: nestjs-backend-expert
  - Write tests for all modules (95% coverage)
  - Mock external services
  - Test error scenarios
  - PATTERN: Jest with existing test setup

Task 7.2: E2E Testing Suite
  DELEGATE TO: frontend-playwright-tester
  - Test complete user journeys
  - Customer: Browse → Select → Trade-in → Checkout → Refund
  - Dealer: List → Manage → Fulfill → Handle Refunds
  - Admin: SPU management → Approval → Refund Override
  - PATTERN: Page Object Model with MCP tools
```

### Form Handling Pattern (React Hook Form + Zod)

```typescript
// PATTERN: Standard form implementation with validation and error handling
// Location: common/components/FormFields/

// 1. Define Zod schema for validation
const createProductSchema = z.object({
  name: z.string().min(1, 'Product name is required'),
  price: z.number().positive('Price must be positive'),
  email: z.string().email('Invalid email format'),
  phone: z.string().regex(/^\+?[1-9]\d{1,14}$/, 'Invalid phone number')
});

// 2. Custom reusable input component with FULL accessibility
// common/components/FormFields/TextInput.tsx
export const TextInput: React.FC<FormFieldProps> = ({ 
  name, 
  control, 
  label, 
  placeholder,
  error,
  autoFocus = false,
  required = false,
  testId // For Playwright testing
}) => {
  const inputId = `input-${name}`;
  const errorId = `error-${name}`;
  
  return (
    <div className="space-y-1" role="group">
      <label 
        htmlFor={inputId}
        className="block text-sm font-medium text-gray-700"
      >
        {label}
        {required && <span className="text-red-500 ml-1" aria-label="required">*</span>}
      </label>
      <Controller
        name={name}
        control={control}
        render={({ field }) => (
          <input
            {...field}
            id={inputId}
            autoFocus={autoFocus}
            placeholder={placeholder}
            required={required}
            aria-required={required}
            aria-invalid={!!error}
            aria-describedby={error ? errorId : undefined}
            aria-label={label}
            data-testid={testId || `input-${name}`} // For Playwright
            tabIndex={0} // Keyboard navigable
            className={cn(
              "block w-full rounded-md border-gray-300",
              "focus:ring-2 focus:ring-blue-500 focus:border-blue-500", // Visible focus
              error && "border-red-500 focus:border-red-500"
            )}
          />
        )}
      />
      {error && (
        <p 
          id={errorId}
          role="alert"
          aria-live="polite"
          className="text-sm text-red-600"
        >
          {error.message}
        </p>
      )}
    </div>
  );
};

// 3. Form implementation with proper error handling
export const ProductForm: React.FC = () => {
  const { toast } = useToast(); // Existing toast utility
  const { extractMessage } = useMessageExtractor(); // Existing message util
  
  const {
    control,
    handleSubmit,
    setError,
    formState: { errors, isSubmitting }
  } = useForm({
    resolver: zodResolver(createProductSchema),
    defaultValues: {
      name: '',
      price: 0,
      email: '',
      phone: ''
    }
  });

  const createMutation = useMutation({
    mutationFn: apiClient.products.create,
    onSuccess: (response) => {
      // Extract and show success message
      const message = extractMessage(response);
      toast({
        title: "Success",
        description: message || "Product created successfully",
        variant: "success"
      });
      // Navigate or reset form
    },
    onError: (error: ApiError) => {
      // Handle field-specific validation errors from server
      if (error.response?.data?.errors) {
        Object.entries(error.response.data.errors).forEach(([field, messages]) => {
          setError(field as any, {
            type: 'server',
            message: Array.isArray(messages) ? messages[0] : messages
          });
        });
      }
      
      // Show general error toast
      const message = extractMessage(error.response?.data);
      toast({
        title: "Error",
        description: message || "Failed to create product",
        variant: "error"
      });
    }
  });

  const onSubmit = (data: z.infer<typeof createProductSchema>) => {
    createMutation.mutate(data);
  };

  return (
    <form 
      onSubmit={handleSubmit(onSubmit)} 
      className="space-y-4"
      role="form"
      aria-label="Product creation form"
      noValidate // Use our validation, not browser's
    >
      <TextInput
        name="name"
        control={control}
        label="Product Name"
        placeholder="Enter product name"
        error={errors.name}
        autoFocus={true} // First input gets auto-focus
        required={true}
        testId="product-name-input"
      />
      
      <PriceInput
        name="price"
        control={control}
        label="Price"
        error={errors.price}
        required={true}
        testId="product-price-input"
      />
      
      <EmailInput
        name="email"
        control={control}
        label="Contact Email"
        error={errors.email}
        required={true}
        testId="product-email-input"
      />
      
      <PhoneInput
        name="phone"
        control={control}
        label="Phone Number"
        error={errors.phone}
        testId="product-phone-input"
      />
      
      <Button 
        type="submit" 
        disabled={isSubmitting}
        aria-busy={isSubmitting}
        data-testid="submit-button"
      >
        {isSubmitting ? 'Creating...' : 'Create Product'}
      </Button>
    </form>
  );
};

// 4. Server response format (NestJS backend should return)
interface ApiErrorResponse {
  statusCode: number;
  message: string;
  errors?: {
    [field: string]: string | string[];
  };
}
```

### Per Task Pseudocode

```typescript
// Task 1.2: SPU Management Implementation
// spu.service.ts
@Injectable()
export class SpuService {
  constructor(
    private readonly spuRepository: SpuRepository,
    private readonly validationService: ValidationService
  ) {}

  async create(dto: CreateSpuDto): Promise<Spu> {
    // PATTERN: Validate specs against category schema
    const schema = this.getSchemaForCategory(dto.category);
    await this.validationService.validateJson(dto.specifications, schema);
    
    // CRITICAL: Transform DTO to domain model
    const spu = SpuMapper.toDomain(dto);
    
    // PATTERN: Repository handles Prisma interaction
    return this.spuRepository.create(spu);
  }
  
  async findWithFilters(filters: SpuFiltersDto): Promise<PaginatedResult<Spu>> {
    // PATTERN: Build Prisma where clause dynamically
    const where = this.buildWhereClause(filters);
    
    // CRITICAL: Include SKU count for UI
    return this.spuRepository.findMany({
      where,
      include: { _count: { select: { skus: true } } },
      skip: filters.offset,
      take: filters.limit
    });
  }
}

// Task 2.3: Dealer Inventory Interface
// InventoryList.tsx
export const InventoryList: React.FC = () => {
  // PATTERN: TanStack Query for data fetching
  const { data, isLoading } = useQuery({
    queryKey: ['dealer-inventory'],
    queryFn: () => apiClient.inventory.getMyInventory()
  });
  
  // PATTERN: Optimistic updates for better UX
  const updateMutation = useMutation({
    mutationFn: apiClient.inventory.update,
    onMutate: async (newData) => {
      await queryClient.cancelQueries(['dealer-inventory']);
      const previousData = queryClient.getQueryData(['dealer-inventory']);
      queryClient.setQueryData(['dealer-inventory'], old => 
        old.map(item => item.id === newData.id ? newData : item)
      );
      return { previousData };
    },
    onError: (err, newData, context) => {
      queryClient.setQueryData(['dealer-inventory'], context.previousData);
    },
    onSettled: () => {
      queryClient.invalidateQueries(['dealer-inventory']);
    }
  });
  
  // PATTERN: Tailwind CSS responsive grid with Tailwind UI patterns
  return (
    <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
      {data?.map(sku => (
        <InventoryCard key={sku.id} sku={sku} onUpdate={updateMutation.mutate} />
      ))}
    </div>
  );
};

// Task 3.2: Product Recommendation Algorithm
async function recommendSku(skus: SKU[]): Promise<SKU> {
  // PATTERN: Multi-factor scoring algorithm
  const scored = skus.map(sku => ({
    sku,
    score: calculateScore({
      priceScore: (1 - (sku.price / maxPrice)) * 0.4,
      conditionScore: getConditionScore(sku.condition) * 0.3,
      dealerScore: (sku.dealer.rating / 5) * 0.2,
      availabilityScore: Math.min(sku.stock / 10, 1) * 0.1
    })
  }));
  
  // CRITICAL: Return highest scored SKU
  return scored.sort((a, b) => b.score - a.score)[0].sku;
}

// Task 4.1: Guest Checkout with Auto Account Creation
// checkout.service.ts
@Injectable()
export class CheckoutService {
  async processGuestCheckout(dto: GuestCheckoutDto): Promise<Order> {
    // PATTERN: Use database transaction for atomicity
    return this.prisma.$transaction(async (tx) => {
      // Create order with guest information
      const order = await tx.order.create({
        data: {
          guestEmail: dto.email,
          guestPhone: dto.phone,
          shippingAddress: dto.shippingAddress,
          items: dto.items,
          status: 'PENDING'
        }
      });
      
      // Process payment with PayPal or HitPay
      const payment = await this.paymentService.process(order, dto.paymentMethod);
      
      if (payment.success) {
        // CRITICAL: Auto-create account after successful payment
        const customer = await this.createCustomerAccount(tx, {
          email: dto.email,
          phone: dto.phone,
          name: dto.shippingAddress.name,
          isGuest: true
        });
        
        // Link order to new customer account
        await tx.order.update({
          where: { id: order.id },
          data: { 
            customerId: customer.id,
            status: 'PAYMENT_CONFIRMED'
          }
        });
        
        // Send welcome email with temporary password
        await this.emailService.sendWelcome(customer);
      }
      
      return order;
    });
  }
  
  private async createCustomerAccount(tx: PrismaTransaction, data: CreateCustomerDto) {
    // Check if email already exists
    const existing = await tx.customer.findUnique({
      where: { email: data.email }
    });
    
    if (existing) {
      // PATTERN: Link to existing account if email matches
      return existing;
    }
    
    // Create new account with random password
    const tempPassword = generateSecurePassword();
    return tx.customer.create({
      data: {
        ...data,
        password: await hash(tempPassword),
        isVerified: false
      }
    });
  }
}

// Task 5.1: Refund Request Implementation
// refund.service.ts
@Injectable()
export class RefundService {
  async createRefundRequest(dto: CreateRefundDto): Promise<RefundRequest> {
    // CRITICAL: Check one-refund-per-order constraint
    const existing = await this.prisma.refundRequest.findUnique({
      where: { orderId: dto.orderId }
    });
    
    if (existing) {
      throw new ConflictException('Refund request already exists for this order');
    }
    
    // Create refund request with PENDING status
    return this.prisma.refundRequest.create({
      data: {
        orderId: dto.orderId,
        customerId: dto.customerId,
        dealerId: dto.dealerId,
        reason: dto.reason,
        status: 'PENDING'
      }
    });
  }
  
  async processApproval(refundId: string, userId: string, userRole: string, approved: boolean, reason?: string) {
    // PATTERN: State machine for approval workflow
    const refund = await this.prisma.refundRequest.findUnique({
      where: { id: refundId }
    });
    
    let newStatus: RefundStatus;
    let updateData: Partial<RefundUpdateDto> = {};
    
    if (userRole === 'DEALER') {
      newStatus = approved ? 'DEALER_APPROVED' : 'DEALER_REJECTED';
      updateData.dealerResponse = reason;
    } else if (userRole === 'ADMIN') {
      // Admin can override dealer decision
      newStatus = approved ? 'ADMIN_APPROVED' : 'ADMIN_REJECTED';
      updateData.adminResponse = reason;
    }
    
    updateData.status = newStatus;
    updateData[approved ? 'approvedBy' : 'rejectedBy'] = userId;
    
    return this.prisma.refundRequest.update({
      where: { id: refundId },
      data: updateData
    });
  }
}

// Task 5.2: Chat Messaging with Pull-Based Architecture
// chat.controller.ts
@Controller('refund-messages')
export class ChatController {
  @Get(':refundId')
  async getMessages(
    @Param('refundId') refundId: string,
    @Query('lastMessageId') lastMessageId?: string
  ) {
    // PATTERN: Pull-based messaging with cursor pagination
    const where: RefundMessageFilter = { refundRequestId: refundId };
    
    if (lastMessageId) {
      where.id = { gt: lastMessageId }; // Get messages after cursor
    }
    
    return this.prisma.refundMessage.findMany({
      where,
      orderBy: { createdAt: 'asc' },
      take: 50
    });
  }
  
  @Post(':refundId')
  @UseInterceptors(FilesInterceptor('images', 5)) // Max 5 images
  async sendMessage(
    @Param('refundId') refundId: string,
    @Body() dto: SendMessageDto,
    @UploadedFiles() images: Express.Multer.File[]
  ) {
    // CRITICAL: Validate max 5 images
    const imageUrls = await this.uploadService.uploadMultiple(images);
    
    return this.prisma.refundMessage.create({
      data: {
        refundRequestId: refundId,
        senderId: dto.senderId,
        senderType: dto.senderType,
        content: dto.content,
        images: imageUrls
      }
    });
  }
}

// Task 5.3: Frontend Polling for Messages
// RefundChat.tsx
export const RefundChat: React.FC<{ refundId: string }> = ({ refundId }) => {
  const [lastMessageId, setLastMessageId] = useState<string | null>(null);
  
  // PATTERN: React Query with refetch intervals for polling
  const { data: messages } = useQuery({
    queryKey: ['refund-messages', refundId, lastMessageId],
    queryFn: () => apiClient.refund.getMessages(refundId, lastMessageId),
    refetchInterval: 5000, // Poll every 5 seconds
    onSuccess: (data) => {
      if (data.length > 0) {
        setLastMessageId(data[data.length - 1].id);
      }
    }
  });
  
  // PATTERN: Image upload with preview
  const [selectedImages, setSelectedImages] = useState<File[]>([]);
  
  const sendMessage = useMutation({
    mutationFn: (data: FormData) => apiClient.refund.sendMessage(refundId, data),
    onSuccess: () => {
      queryClient.invalidateQueries(['refund-messages', refundId]);
      setSelectedImages([]);
    }
  });
  
  const handleImageSelect = (files: File[]) => {
    // CRITICAL: Enforce max 5 images
    if (files.length > 5) {
      toast.error('Maximum 5 images allowed');
      return;
    }
    setSelectedImages(files);
  };
  
  return (
    <div className="flex flex-col h-full">
      <div className="flex-1 overflow-y-auto p-4 space-y-2">
        {messages?.map(msg => (
          <MessageBubble key={msg.id} message={msg} />
        ))}
      </div>
      
      <div className="border-t p-4">
        <ImageUploader 
          onSelect={handleImageSelect} 
          maxFiles={5}
          selectedFiles={selectedImages}
        />
        <MessageInput onSend={sendMessage.mutate} />
      </div>
    </div>
  );
};
```

### CHANGELOG.md Documentation Requirements

```markdown
# Every change MUST be documented in CHANGELOG.md following this format:

## [Unreleased]

### Added
- New features or capabilities
- New API endpoints
- New UI components
- New database tables/fields

### Changed
- Updates to existing functionality
- API contract changes
- UI/UX improvements
- Performance optimizations

### Fixed
- Bug fixes
- Security patches
- Performance issues

### Deprecated
- Features marked for removal
- Old API endpoints
- Legacy components

### Removed
- Deleted features
- Removed dependencies
- Cleaned up code

### Security
- Security updates
- Vulnerability fixes

# Example entry:
## [2024-01-15]
### Added
- Refund request feature with approval workflow
- Chat messaging system for refund discussions (pull-based)
- Guest checkout with auto-account creation post-payment

### Changed
- Updated Order model to support guest checkout (nullable customerId)
- Enhanced form inputs with full accessibility (ARIA attributes, keyboard nav)

### Fixed
- Server validation errors now properly map to form fields
- Toast notifications display correct messages from API responses

# IMPORTANT: This becomes future context for AI and developers
```

### Development Workflow & Commands

```bash
# Database Setup and Management (run from sellup-api/)
# =====================================================

# Initial Setup (for new developers)
yarn install                   # Install dependencies
yarn migrate:reset            # Reset DB and rebuild schema
yarn seed:data               # Load initial SPU catalog data
yarn seed:dev                # Create test users, dealers, inventory, orders

# Daily Development Commands
yarn start:dev               # Start development server (port from .env)
npx prisma studio           # Browse database visually
yarn test                   # Run tests
yarn lint                   # Check code quality

# Database Changes
npx prisma migrate dev      # Create new migration after schema changes
npx prisma generate         # Regenerate Prisma Client
yarn migrate:reset         # Full reset when schema changes significantly

# Seeding Strategy
# - seed:data → Production-ready SPU catalog (phones, laptops, tablets)
# - seed:dev → Development data for testing:
#   * Admin user: admin@sellup.com
#   * Test dealers with inventory
#   * Sample orders in various states
#   * Refund requests for testing

# Frontend Development (run from sellup-frontend/)
# =================================================
yarn install                # Install dependencies
yarn openapi:build         # Generate TypeScript types from API (MUST RUN after API changes)
yarn dev:all               # Start all three apps
yarn test:e2e              # Run E2E tests

# TypeScript Types
# Generated types location: sellup-frontend/common/types/schema.d.ts
# These include all API request/response types - DO NOT manually create API types!

# Common Issues & Solutions
# ========================
# Port conflict → Change PORT in sellup-api/.env (3000, 3010, 3020)
# DB connection → Ensure host.docker.internal is used in devcontainer
# Tmux issues → ./start.sh to restart all services
```

### Integration Points
```yaml
ENVIRONMENT:
  - Backend: sellup-api/.env
    # See sellup-api/.env.example for all required environment variables
    # Key: PORT=3000 (or 3010, 3020 for different worktrees)
    # Database and email use host.docker.internal from devcontainer
      
  - add to: sellup-frontend/apps/admin/.env
  - vars: |
      VITE_API_URL=http://localhost:3000  # Match API PORT in sellup-api/.env
      VITE_PORT=4000
      
  - add to: sellup-frontend/apps/dealer/.env
  - vars: |
      VITE_API_URL=http://localhost:3000  # Match API PORT in sellup-api/.env
      VITE_PORT=4001
      
  - add to: sellup-frontend/apps/marketplace/.env
  - vars: |
      VITE_API_URL=http://localhost:3000  # Match API PORT in sellup-api/.env
      VITE_PORT=4002
      VITE_PAYPAL_CLIENT_ID=your-paypal-client-id
      VITE_HITPAY_PUBLIC_KEY=your-hitpay-public-key

DEPENDENCIES:
  Backend (sellup-api/package.json):
    - @nestjs/schedule (cron jobs)
    - @nestjs/websockets (real-time updates)
    - @nestjs-modules/mailer (email sending)
    - nodemailer (SMTP transport)
    - @paypal/checkout-server-sdk (PayPal integration)
    - axios (HitPay API calls)
    - multer (file uploads)
    - csv-parse (bulk import)
    
  Frontend (sellup-frontend/package.json):
    - tailwindcss (utility-first CSS framework)
    - @tailwindcss/ui (pre-built component patterns)
    - @tailwindcss/forms (form styling)
    - @tailwindcss/typography (prose styling)
    - @paypal/react-paypal-js (PayPal checkout UI)
    - react-dropzone (file upload)
    - recharts (analytics charts)
    - date-fns (date handling)
```

## Validation Loop

### Level 1: Syntax & Style
```bash
# Backend validation
cd sellup-api
yarn lint                       # ESLint check
yarn format                     # Prettier formatting
yarn build                      # TypeScript compilation

# Frontend validation  
cd sellup-frontend
yarn lint                       # ESLint for all apps
yarn format                     # Prettier for all apps
yarn build:all                  # Build all three apps

# Expected: No errors. If errors, READ and fix.
```

### Level 2: Unit Tests
```typescript
// test_spu_service.spec.ts
describe('SpuService', () => {
  it('should validate specs against schema', async () => {
    const invalidSpu = { 
      category: 'PHONE',
      specifications: { ram: 'invalid' } // Should be number
    };
    
    await expect(service.create(invalidSpu))
      .rejects.toThrow('Invalid specification format');
  });
  
  it('should create SPU with valid data', async () => {
    const validSpu = {
      name: 'iPhone 13',
      category: 'PHONE',
      specifications: { ram: 6, storage: 128 }
    };
    
    const result = await service.create(validSpu);
    expect(result.id).toBeDefined();
  });
});

// test_inventory_list.spec.tsx
describe('InventoryList', () => {
  it('should display dealer inventory', async () => {
    render(<InventoryList />);
    
    await waitFor(() => {
      expect(screen.getByText('iPhone 13')).toBeInTheDocument();
    });
  });
  
  it('should handle optimistic updates', async () => {
    const { user } = render(<InventoryList />);
    
    const updateButton = screen.getByRole('button', { name: /update/i });
    await user.click(updateButton);
    
    // Should show updated data immediately
    expect(screen.getByText('Updated')).toBeInTheDocument();
  });
});
```

```bash
# Run tests iteratively until passing:
cd sellup-api
yarn test --coverage            # Target: 95% coverage

cd sellup-frontend
yarn test                       # Component tests
yarn test:e2e                   # Playwright E2E tests

# If failing: Debug specific test, fix code, re-run
```

### Level 3: Integration Test
```bash
# Ensure database is properly seeded
cd sellup-api
yarn migrate:reset              # Clean database
yarn seed:data                  # Load SPU catalog
yarn seed:dev                   # Load test data

# Start all services
cd ..
./start.sh                      # Starts all tmux sessions

# Test complete user journey
cd sellup-frontend
yarn test:e2e:headed            # Watch tests run in browser

# Expected E2E scenarios:
# 1. Admin creates SPU → Verify in database
# 2. Dealer lists SKU → Appears in marketplace
# 3. Guest user browses → Filters work correctly
# 4. Trade-in flow → Credit applies to cart
# 5. Guest completes checkout → Order created, account auto-created, dealer notified
# 6. Dealer ships → Status updates, customer notified
# 7. Customer requests refund → Creates request with reason
# 8. Customer and dealer chat → Messages with images exchanged
# 9. Dealer approves/rejects → Status updates accordingly
# 10. Admin overrides decision → Final status set
# 11. Settlement runs → Payouts calculated with refund deductions
# 12. Guest receives welcome email → Can login with provided credentials

# Verify API documentation (replace PORT with value from sellup-api/.env)
open http://localhost:PORT/api-docs       # Swagger UI HTML interface
curl http://localhost:PORT/api-docs.json  # OpenAPI spec in JSON format
curl http://localhost:PORT/api-docs.yaml  # OpenAPI spec in YAML format
```

## Final Validation Checklist
- [ ] CHANGELOG.md updated with all changes for future context
- [ ] Database properly reset and seeded: `yarn migrate:reset && yarn seed:data && yarn seed:dev`
- [ ] All tests pass: `yarn test` (backend & frontend)
- [ ] No linting errors: `yarn lint`
- [ ] TypeScript compiles: `yarn build`
- [ ] E2E tests pass: `yarn test:e2e`
- [ ] All three apps load correctly (frontend ports 4000, 4001, 4002)
- [ ] API documentation complete at /api-docs (HTML), /api-docs.json, /api-docs.yaml
- [ ] Database migrations applied successfully
- [ ] Initial SPU data loaded correctly (phones, laptops, tablets)
- [ ] Test users and inventory created (admin, dealers, sample orders)
- [ ] Trade-in integration works with existing service
- [ ] Order workflow completes end-to-end
- [ ] Refund request and chat system functional
- [ ] Settlement batch generates correct CSV with refund deductions
- [ ] 95% test coverage achieved

---

## Anti-Patterns to Avoid
- ❌ Don't implement features without updating CHANGELOG.md
- ❌ Don't merge PRs without CHANGELOG.md entries
- ❌ Don't use any, unknown, or never types - define proper TypeScript types
- ❌ Don't bypass TypeScript with // @ts-ignore - fix the type issue properly
- ❌ Don't duplicate components across apps - ALL shared UI goes in common/
- ❌ Don't create app-specific versions of generic components
- ❌ Don't copy-paste components between apps - extract to common/
- ❌ Don't create forms without React Hook Form and Zod validation
- ❌ Don't forget autoFocus on the first input of every form
- ❌ Don't skip ARIA attributes (role, aria-label, aria-invalid, aria-describedby)
- ❌ Don't forget data-testid attributes for Playwright testing
- ❌ Don't make inputs keyboard-inaccessible - proper tabIndex required
- ❌ Don't ignore server validation errors - map them to form fields
- ❌ Don't forget toast notifications for user feedback
- ❌ Don't create custom inputs outside of common/components/FormFields
- ❌ Don't manually create TypeScript types for API - use yarn openapi:build
- ❌ Don't access Prisma directly from controllers - use services/repositories
- ❌ Don't hardcode API URLs - use environment variables
- ❌ Don't skip form validation - validate both client and server
- ❌ Don't store sensitive data in localStorage - use httpOnly cookies
- ❌ Don't mutate state directly - use immutable updates
- ❌ Don't skip error boundaries - handle failures gracefully
- ❌ Don't ignore TypeScript errors - fix them properly

## Agent Coordination Strategy

### Parallel Execution Plan
```yaml
Phase 1: Foundation (PARALLEL)
  - nestjs-backend-expert: Database schema, core modules
  - react-tailwindcss: Common components package
  - Both work simultaneously, no dependencies

Phase 2: Feature Development (PARALLEL)
  - nestjs-backend-expert: SPU, Inventory, Catalog APIs
  - react-tailwindcss: All three app foundations
  - frontend-playwright-tester: Test infrastructure setup
  - All three agents work concurrently

Phase 3: Integration (COORDINATED)
  - tech-lead-orchestrator: Coordinates API integration
  - All agents: Connect frontend to backend
  - Verify data flow end-to-end

Phase 4: Testing & Polish (PARALLEL)
  - nestjs-backend-expert: Unit/integration tests
  - frontend-playwright-tester: E2E test suite
  - react-tailwindcss: UI polish and responsiveness
  - All work simultaneously on different aspects
```

## Confidence Score: 9/10

High confidence due to:
- Clear existing codebase patterns to follow
- Well-defined business requirements from PRD
- Established tech stack with good documentation
- Comprehensive validation gates at each phase
- Multi-agent parallel execution for speed

Minor uncertainty on:
- HitPay API integration specifics (Singapore payment gateway)
- Exact settlement calculation rules
- Trade-in service API contract

These can be clarified during implementation without blocking progress.