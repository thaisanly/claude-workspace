# SellUp MVP Project Configuration

## 🔄 Project Awareness & Context

### Initial Setup

- **Always read `PLANNING.md`** at the start of a new conversation to understand the project's architecture, goals, patterns, and constraints
- **Check `TASK.md`** before starting any new task. If the task isn't listed, add it with a brief description and today's date
- **Review CHANGELOG.md files** for recent changes and context:
  - `sellup-api/CHANGELOG.md` - Backend-specific changes
  - `sellup-frontend/CHANGELOG.md` - Frontend-specific changes
- **Use consistent naming conventions, file structure, and architecture patterns** as described in `PLANNING.md`

### 🧱 Code Structure & Modularity

#### Backend (NestJS)

- **Never create a file longer than 500 lines of code.** If a file approaches this limit, refactor by splitting into modules or helper files
- **Organize code into clearly separated modules**, grouped by feature:
  ```
  src/modules/[feature]/
  ├── [feature].controller.ts   # HTTP endpoints
  ├── [feature].service.ts      # Business logic
  ├── [feature].repository.ts   # Data access layer
  ├── dto/                       # Data transfer objects
  ├── entities/                  # Domain models
  └── [feature].module.ts        # Module definition
  ```
- **Use dependency injection** for all services and repositories
- **Use environment variables** via ConfigService for configuration
- **Repository pattern is mandatory** - never use Prisma directly in services

#### Frontend (React/TypeScript)

- **Component files should not exceed 300 lines.** Split into smaller components or extract hooks
- **Organize components by feature and app**:

  ```
  apps/[app]/src/
  ├── pages/           # Page-level components
  ├── components/      # App-specific components
  └── hooks/           # App-specific hooks

  common/src/
  ├── components/      # Shared UI components (ALL reusable components)
  ├── hooks/           # Shared hooks
  └── utils/           # Shared utilities
  ```

- **ALL reusable components MUST go in common/** to avoid duplication
- **Use React Hook Form with Zod** for all forms - no exceptions
- **TypeScript types are auto-generated** - run `yarn openapi:build` for latest API types
- **Toast notifications MUST use pre-made functions**:

  ```typescript
  // ✅ CORRECT
  import { showToastSuccess, showToastError } from '@common/components/ui';
  showToastSuccess('Settings saved');
  showToastError('Failed to load data');

  // ❌ WRONG - Never use directly
  import { toast } from 'sonner';
  toast.success('Message'); // Don't use
  toast.error('Error'); // Don't use
  ```

### 🧪 Testing & Reliability

#### Backend Testing (Jest)

- **Always create Jest unit tests for new features** (services, controllers, repositories)
- **After updating any logic**, check whether existing tests need updates
- **Test structure mirrors source**:
  ```
  src/modules/[feature]/
  └── __tests__/
      ├── [feature].service.spec.ts
      ├── [feature].controller.spec.ts
      └── [feature].repository.spec.ts
  ```
- **Include at least**:
  - 1 test for expected use case
  - 1 edge case test
  - 1 failure/error case test
- **Minimum 95% test coverage** for backend code

#### Frontend Testing

- **Component tests** using React Testing Library
- **E2E tests** using Playwright with MCP browser automation
- **Test all user workflows** across the three apps (Admin, Dealer, Marketplace)
- **Page Object Model** for maintainable E2E tests

### ✅ Task Management

- **Update `TASK.md` immediately** when:
  - Starting a new task (mark as IN PROGRESS)
  - Completing a task (mark as COMPLETED with date)
  - Discovering new sub-tasks during development
- **Update CHANGELOG.md files after every feature/fix**:
  - Update repository-specific CHANGELOG.md (sellup-api/ or sellup-frontend/)
  - Use categories: Added, Changed, Fixed, Removed, Security
  - Document impact on other components
- **Never merge changes without CHANGELOG entries in the appropriate repository**

### ✅ Task Completion Validation

**CRITICAL: A task is NOT complete until it has been tested and verified.**

#### Backend API Changes

- **MUST be tested with curl command or HTTP call** to verify:
  - Endpoint responds correctly
  - Response structure matches expected format
  - Error handling works as expected
  - All status codes are correct
- **Example validation**:

  ```bash
  # Test successful response (check sellup-api/.env for PORT)
  curl -X GET http://localhost:PORT/api/refunds/order-123 \
    -H "Authorization: Bearer TOKEN"

  # Test error response
  curl -X POST http://localhost:PORT/api/refunds \
    -H "Content-Type: application/json" \
    -d '{"invalid": "data"}'
  ```

#### Frontend Changes

- **MUST be tested with Playwright MCP agent** to verify:
  - UI components render correctly
  - User interactions work as expected
  - Forms submit successfully
  - Error states display properly
  - Navigation flows work correctly
- **Manual testing required** if Playwright MCP is unavailable

#### Validation Rules

- **DO NOT mark as FIXED or COMPLETED** without testing
- **Document test results** in task updates
- **Include test commands/steps** for reproducibility
- **Verify in running application** (use tmux sessions)

### 📚 Documentation & Code Quality

#### Documentation Requirements

- **Update `README.md`** when:
  - New features are added
  - Dependencies change
  - Setup steps are modified
  - API endpoints are added/changed
- **JSDoc comments** for:
  - Complex business logic
  - Public API methods
  - Non-obvious algorithms
- **Inline comments** with `// Reason:` for non-obvious decisions

#### Code Quality Standards

- **TypeScript Strict Mode**:
  - NO `any` types - define proper interfaces
  - NO `unknown` types - specify exact types
  - NO `@ts-ignore` - fix the type issue properly
- **Consistent imports**:
  - Use path aliases (@common, @modules, etc.)
  - Group imports: external, internal, relative
- **Error handling**:
  - Backend: Custom exception filters with consistent responses
  - Frontend: Error boundaries and toast notifications
- **Toast Notifications**:
  - **ALWAYS use pre-made functions**: `showToastSuccess`, `showToastError` from `@common/components/ui`
  - **NEVER use**: `toast.success()` or `toast.error()` from sonner directly
  - Ensures consistency across Admin, Dealer, and Marketplace apps
- **Accessibility**:
  - ALL inputs must have ARIA attributes
  - Keyboard navigation support (proper tabIndex)
  - Form inputs must have data-testid for testing
- **Form Field Labels**:
  - **Optional fields**: Add "(Optional)" suffix to the label
  - **Required fields**: DO NOT use asterisk (*) in labels
  - Example: `<label>Email (Optional)</label>` for optional fields
  - Example: `<label>Username</label>` for required fields

### 🧠 AI Development Behavior Rules

- **Never assume missing context** - ask questions if uncertain
- **Never hallucinate libraries or functions** - only use verified packages from package.json
- **Always confirm file paths exist** before referencing them in code or imports
- **Never delete existing code** unless explicitly instructed or fixing a bug
- **Check running services** in tmux sessions before starting new ones
- **Use existing patterns** - check similar implementations in the codebase first
- **Validate changes**:
  - Run `yarn lint` before committing
  - Run `yarn test` to ensure tests pass
  - Run `yarn build` to verify TypeScript compilation
- **Database changes**:
  - Update Prisma schema
  - Run migrations: `npx prisma migrate dev`
  - Update seed data if needed
- **API changes**:
  - Update OpenAPI decorators
  - Run `yarn openapi:build` in frontend
  - Verify at `/api-docs`

### 🚀 Development Workflow

1. **Start of session**:

   - Read `PLANNING.md` for context
   - Check `TASK.md` for current tasks
   - Review recent CHANGELOG.md entries from repositories:
     - `sellup-api/CHANGELOG.md` (backend)
     - `sellup-frontend/CHANGELOG.md` (frontend)
   - Verify tmux sessions are running: `tmux list-sessions`

2. **During development**:

   - Follow existing patterns in the codebase
   - Write tests alongside features
   - Update documentation as you code
   - Run linters and tests frequently

3. **Before completing task**:

   - Run all tests: `yarn test`
   - Run linters: `yarn lint`
   - Build projects: `yarn build`
   - Update `TASK.md` with completion status
   - Update appropriate CHANGELOG.md files:
     - `sellup-api/CHANGELOG.md` for backend changes
     - `sellup-frontend/CHANGELOG.md` for frontend changes
   - Verify changes in running applications

4. **Common commands**:

   ```bash
   # Backend
   cd sellup-api
   yarn test                    # Run tests
   yarn lint                    # Check code style
   yarn format                  # Format code
   npx prisma studio           # View database

   # Frontend
   cd sellup-frontend
   yarn openapi:build          # Generate types
   yarn test                   # Run tests
   yarn test:e2e              # Run E2E tests
   yarn lint                  # Check code style
   ```

## Tech Stack Analysis

**Backend (sellup-api/):**

- NestJS framework with TypeScript
- Prisma ORM with PostgreSQL database
- JWT authentication with Passport.js
- Testing with Jest (unit, integration, e2e)
- API documentation with Swagger/OpenAPI
- Docker containerization
- Repository pattern with domain layer abstraction

**Frontend (sellup-frontend/):**

- React 18+ with TypeScript
- Vite build tool and development server
- **Multi-App Architecture with Yarn Workspaces:**
  - **Admin App** (`apps/admin/`): Administrative dashboard for system management
    - User management, dealer approval, system configuration
    - Advanced analytics and reporting features
    - Port configured in `apps/admin/.env` (`VITE_PORT`) - varies by worktree
  - **Dealer App** (`apps/dealer/`): B2B portal for car dealerships
    - Inventory management, pricing controls
    - Dealer-specific analytics and tools
    - Port configured in `apps/dealer/.env` (`VITE_PORT`) - varies by worktree
  - **Marketplace App** (`apps/marketplace/`): Customer-facing platform
    - Car browsing, search, and filtering
    - Customer accounts and purchase flow
    - Port configured in `apps/marketplace/.env` (`VITE_PORT`) - varies by worktree
  - **Common Package** (`common/`): Shared components and utilities
    - Reusable UI components across all apps
    - Shared hooks, utilities, and type definitions
    - Consistent design system implementation
- TanStack Query for state management
- React Hook Form with Zod validation
- Tailwind CSS for styling
- Playwright for e2e testing
- OpenAPI TypeScript client generation

## Agent Orchestration Strategy

### Primary Coordination → `tech-lead-orchestrator`

**ALWAYS DELEGATE TO SUBAGENTS - NEVER DO WORK DIRECTLY. MAXIMIZE PARALLEL EXECUTION FOR SPEED.**

**You are the product owner** - you will tell the tech-lead-orchestrator to create tasks and assign them to specialized subagents (backend, frontend, testing, etc.).

The `tech-lead-orchestrator` agent provides intelligent task analysis and delegation:

- **MANDATORY**: Always delegate all tasks to specialized agents
- **PARALLEL EXECUTION**: Launch multiple agents concurrently whenever possible
- Analyzes task complexity and technical requirements
- Understands project context and technology stack
- Routes to appropriate specialized agents simultaneously
- Coordinates multi-agent workflows with parallel task execution
- Ensures consistent technical decisions across components

**Core Delegation Principles:**

- **100% Delegation Rule**: Never execute tasks directly - always route to specialists
- **Parallel by Default**: Run multiple agents concurrently for independent tasks
- **Speed Optimization**: Use single message with multiple tool calls for maximum performance
- **Concurrent Workflows**: Backend, frontend, and testing agents work simultaneously

**When to use tech-lead-orchestrator:**

- ALL complex features requiring multiple components (backend + frontend + testing)
- ALL new feature development that touches multiple areas
- ALL technical decision-making and architecture planning
- ALL tasks that need coordination between different specialists
- When unsure which specialist agent to use
- **ANY task that can benefit from parallel execution**

**Trigger patterns:**

- "Build", "implement", "create", "develop" (complex features)
- "Add feature", "new functionality"
- "How should I", "what's the best way"
- Multi-component requests
- Architecture and planning discussions
- **ANY request that can be broken into parallel subtasks**

## Agent Routing Configuration

### Backend & API Tasks → `nestjs-backend-expert`

- API endpoint development and modifications
- REST API design with proper HTTP status codes
- OpenAPI/Swagger documentation generation
- NestJS service and controller implementation
- Database schema changes and Prisma operations
- Authentication and authorization features
- Testing (unit, integration, e2e)
- Repository pattern implementation
- Performance optimization and caching
- API versioning strategies

**Trigger patterns:**

- "API", "endpoint", "service", "controller", "NestJS"
- "database", "Prisma", "repository", "entity"
- "auth", "JWT", "guard", "pipe", "interceptor"
- "test", "spec", "mock", "e2e"
- "OpenAPI", "Swagger", "documentation", "API design"

### Frontend Development → `react-tailwindcss`

- React component development with Tailwind CSS styling
- **Multi-app implementation across Admin, Dealer, and Marketplace apps**
- **Shared component development in common/ package**
- State management with TanStack Query
- Form handling with React Hook Form and Zod validation
- TypeScript integration and type safety
- Responsive design and accessibility
- Frontend performance optimization
- **App-specific features and routing:**
  - Admin app: Dashboard widgets, data tables, admin controls
  - Dealer app: Inventory management UI, dealer tools
  - Marketplace app: Product listings, search interfaces, checkout flows

**Trigger patterns:**

- "component", "React", "frontend", "UI"
- "admin app", "dealer app", "marketplace app"
- "shared component", "common package"
- "form", "validation", "state management"
- "TypeScript", "Vite", "build", "Tailwind"
- "responsive", "styling", "design"

### E2E Testing → `frontend-playwright-tester`

- Playwright end-to-end testing with MCP browser automation
- User workflow and journey testing
- Cross-browser and mobile testing
- Page Object Model implementation
- Visual regression and performance testing
- Authentication and form testing

**Trigger patterns:**

- "test", "e2e", "Playwright", "testing"
- "user workflow", "journey", "automation"
- "browser testing", "mobile testing"
- "visual testing", "screenshot", "regression"

## Project Structure

```
sellup-mvp/
├── sellup-api/          # NestJS backend
│   ├── src/            # Source code with modules
│   ├── prisma/         # Database schema and migrations
│   ├── e2e/           # End-to-end tests
│   └── CLAUDE.md      # Backend-specific guidelines
├── sellup-frontend/    # React frontend monorepo
│   ├── apps/
│   │   ├── admin/     # Admin dashboard (React/Vite)
│   │   ├── dealer/    # Dealer portal (React/Vite)
│   │   └── marketplace/ # Customer marketplace (React/Vite)
│   ├── common/        # Shared components and utilities
│   ├── tests/         # Playwright e2e tests
│   └── CLAUDE.md      # Frontend-specific guidelines
└── CLAUDE.md          # This file - project overview
```

## Development Commands

**IMPORTANT: Development servers are already running in tmux sessions.**

- Active tmux sessions: `api`, `admin`, `dealer`, `marketplace`
- **DO NOT** attempt to run new dev servers (yarn start:dev, yarn dev:\*, etc.)
- To restart all development servers: `./start.sh`
- To check tmux sessions and errors: `tmux list-sessions` and `tmux attach-session -t <session-name>`

### Backend (sellup-api/)

```bash
yarn install                    # Install dependencies
yarn start:dev                 # Development server (already running in tmux)
yarn test                      # Run all tests
yarn start:dry-run             # Test application startup
yarn format                    # Format code with Prettier
yarn lint                      # Run ESLint
npx prisma migrate dev          # Apply database migrations
```

### Frontend (sellup-frontend/)

```bash
yarn install                   # Install dependencies
yarn dev:admin                # Admin app development (already running in tmux)
yarn dev:dealer               # Dealer app development (already running in tmux)
yarn dev:marketplace          # Marketplace app development (already running in tmux)
yarn dev:all                  # All apps concurrently (already running in tmux)
yarn test:e2e                 # Playwright tests with MCP browser automation
yarn test:e2e:ui              # Playwright tests with UI mode
yarn test:e2e:headed          # Playwright tests in headed mode
yarn build:all                # Build all apps
yarn openapi:build           # Generate TypeScript API client
```

### Tmux Session Management

```bash
tmux list-sessions             # List all active tmux sessions
tmux attach-session -t api     # Attach to backend API session
tmux attach-session -t admin   # Attach to admin frontend session
tmux attach-session -t dealer  # Attach to dealer frontend session
tmux attach-session -t marketplace # Attach to marketplace frontend session
./start.sh                     # Restart all development servers
```

## Key Development Patterns

### Backend (NestJS)

- **Repository Pattern**: Services never use Prisma directly, always through repository interfaces
- **TDD Approach**: Write tests first, implement features second
- **Domain Layer**: Transform Prisma entities to domain models
- **Error Handling**: Custom exception filters with consistent API responses
- **Authentication**: JWT with role-based access control
- **Image Upload**: ALWAYS use base64 encoding for image uploads in API requests/responses - NEVER use multipart/form-data
- **OpenAPI Types**: Always explicitly declare nullable types in DTOs to avoid incorrect OpenAPI generation:
  ```typescript
  @ApiProperty({ type: String, nullable: true })
  imageUrl: string | null;
  ```

### Frontend (React)

- **Multi-App Architecture**: Three separate Vite apps (admin, dealer, marketplace) with shared common package
- **Component Architecture**: Reusable components in common/ directory, app-specific components in each app
- **State Management**: TanStack Query for server state, local state for UI
- **Type Safety**: OpenAPI-generated TypeScript clients shared across all apps
- **Testing**: Playwright MCP for e2e automation across all three apps, component tests with React Testing Library
- **Styling**: Tailwind CSS with responsive design principles, consistent design system
- **E2E Testing**: Playwright MCP browser automation for comprehensive UI testing
- **Development Workflow**: Yarn workspaces for monorepo management, concurrent development servers

## Agent Delegation Workflow

### Complex Feature Development (MANDATORY PARALLEL APPROACH)

```
User: "Build user profile management feature"
→ Route to: tech-lead-orchestrator
→ Analyzes: Requirements, scope, technical components needed
→ PARALLEL DELEGATION (single message, multiple tool calls):
  1. nestjs-backend-expert: User profile API endpoints
  2. react-tailwindcss: Profile editing components
  3. frontend-playwright-tester: End-to-end user profile tests
→ ALL AGENTS WORK CONCURRENTLY FOR MAXIMUM SPEED
→ Coordinates: Integration, consistency, best practices
```

### Single Component Tasks (STILL DELEGATE FOR CONSISTENCY)

**Backend Development:**

```
User: "Add user profile API endpoint"
→ ALWAYS Route to: nestjs-backend-expert (even for single tasks)
→ Implements: Controller, Service, Repository, DTOs, Tests
```

**Frontend Development:**

```
User: "Create user dashboard component"
→ ALWAYS Route to: react-tailwindcss (even for single tasks)
→ Implements: React component, Tailwind CSS styling, API integration, responsive design
```

**E2E Testing:**

```
User: "Test the complete checkout process"
→ ALWAYS Route to: frontend-playwright-tester (even for single tasks)
→ Implements: Playwright test suite, Page Object Models, user workflow automation, visual verification
```

**DELEGATION MANDATE**: Even simple, single-component tasks should be delegated to maintain consistency and leverage specialist expertise.

### Architecture and Planning

```
User: "How should we implement real-time notifications?"
→ Route to: tech-lead-orchestrator
→ Analyzes: Technical options, SellUp MVP context, scalability
→ Provides: Architecture recommendations, implementation strategy
→ PARALLEL DELEGATION: Implementation tasks to relevant specialists simultaneously
→ Coordinates: Concurrent execution across all components
```

## Quality Standards

- **Test Coverage**: Minimum 95% for backend code
- **E2E Testing**: Comprehensive Playwright MCP automation for all user workflows
- **Code Style**: Prettier + ESLint enforcement
- **Type Safety**: Strict TypeScript configuration
- **Documentation**: OpenAPI for APIs, JSDoc for complex functions
- **Performance**: Database query optimization, frontend bundle analysis
- **Security**: Input validation, authentication, CORS configuration

## MCP Tools Integration

### Available MCP Servers

**1. Database (`mcp__database__`)**

- Direct SQL query execution for data analysis
- Read-only access to PostgreSQL database
- Useful for debugging and data verification
- Example: `mcp__database__query` - Run SELECT queries

**2. Context7 (`mcp__context7__`)**

- Fetch up-to-date library documentation
- Resolve package names to library IDs
- Access code examples and best practices
- Commands:
  - `mcp__context7__resolve-library-id` - Find library ID from package name
  - `mcp__context7__get-library-docs` - Retrieve documentation with examples

**3. Playwright (`mcp__playwright__`)**

- Browser automation for E2E testing
- Visual testing with screenshots
- Accessibility testing
- Commands:
  - `mcp__playwright__browser_navigate` - Navigate to URLs
  - `mcp__playwright__browser_snapshot` - Take accessibility snapshots
  - `mcp__playwright__browser_click` - Click elements
  - `mcp__playwright__browser_type` - Type text into inputs
  - `mcp__playwright__browser_take_screenshot` - Capture screenshots
  - `mcp__playwright__browser_wait_for` - Wait for elements/conditions
  - `mcp__playwright__browser_evaluate` - Execute JavaScript
  - `mcp__playwright__browser_close` - Close browser

**4. Sequential Thinking (`mcp__sequentialthinking__`)**

- Dynamic problem-solving through step-by-step analysis
- Adaptive thinking that can revise previous insights
- Useful for complex multi-step problems
- Command: `mcp__sequentialthinking__sequentialthinking`

### Usage Guidelines

**Database MCP:**

```sql
-- Example: Verify refund constraints
SELECT COUNT(*) FROM "RefundRequest"
WHERE "orderId" = 'order-123';
```

**Context7 MCP:**

```typescript
// First resolve library ID
(await mcp__context7__resolve) -
  library -
  id({
    libraryName: 'nestjs',
  });

// Then fetch docs
(await mcp__context7__get) -
  library -
  docs({
    context7CompatibleLibraryID: '/nestjs/nest',
    topic: 'guards',
  });
```

**Playwright MCP (E2E Testing):**

```typescript
// Navigate and test
// Note: Port depends on worktree - check .env files
// API: 3000, 3010, or 3020 (sellup-api/.env)
// Admin: configured in apps/admin/.env
// Dealer: configured in apps/dealer/.env
// Marketplace: configured in apps/marketplace/.env
await mcp__playwright__browser_navigate({
  url: 'http://localhost:PORT', // Replace PORT with actual from .env
});
await mcp__playwright__browser_snapshot();
await mcp__playwright__browser_click({
  element: 'Request Refund button',
  ref: "[data-testid='request-refund']",
});
```

**Sequential Thinking MCP:**

```typescript
// Complex problem analysis
await mcp__sequentialthinking__sequentialthinking({
  thought: 'Breaking down refund system architecture',
  nextThoughtNeeded: true,
  thoughtNumber: 1,
  totalThoughts: 5,
});
```

### Testing Strategy

- Use Playwright MCP for E2E browser automation
- Database MCP for data validation during tests
- Context7 for documentation when implementing new libraries
- Sequential Thinking for complex architectural decisions
- Implement Page Object Model for maintainable tests
- Cross-browser testing (Chrome, Firefox, Safari)
- Mobile and responsive design validation

## Agent Selection Guidelines

### When to Use Tech-Lead-Orchestrator

- **ALL TASKS BY DEFAULT**: Use for maximum parallel delegation and speed
- **Complex features**: Multi-component functionality (API + UI + tests)
- **New features**: When building something from scratch
- **Architecture decisions**: Technical planning and design choices
- **Integration tasks**: Connecting different parts of the system
- **Unclear scope**: When you're not sure which specialist to use
- **Parallel opportunities**: Any task that can be broken into concurrent subtasks

### When to Use Direct Specialist Routing

- **RARE CASES ONLY**: Direct routing should be exception, not the rule
- **Single component tasks**: Still prefer delegation through tech-lead-orchestrator
- **Minor modifications**: Even small changes benefit from specialist expertise
- **Emergency fixes**: Only when immediate specialist action is critical

### Example Decision Flow

```
User Request: "Add product reviews feature"

DEFAULT APPROACH:
→ ALWAYS use tech-lead-orchestrator first
→ Orchestrator analyzes and PARALLEL delegates:
  - Backend: Review API endpoints (nestjs-backend-expert)
  - Frontend: Review components (react-tailwindcss)
  - Testing: Review workflows (frontend-playwright-tester)
→ ALL THREE AGENTS RUN SIMULTANEOUSLY

User Request: "Fix button styling on product page"

STILL USE ORCHESTRATOR:
→ Route to tech-lead-orchestrator
→ Orchestrator delegates to react-tailwindcss
→ Maintains consistency and allows for future parallel expansion
```

## Performance Optimization Mandate

**SPEED IS CRITICAL**: Always prioritize parallel execution over sequential processing.

**Key Performance Rules:**

1. **Single Message, Multiple Tool Calls**: Launch all agents concurrently
2. **No Sequential Bottlenecks**: Avoid waiting for one agent before starting another
3. **Maximize Concurrency**: Even simple tasks benefit from parallel processing potential
4. **Always Delegate**: Never do work directly - specialists are faster and more accurate

This configuration ensures optimal agent coordination and delegation based on the SellUp MVP's NestJS + React architecture, with **mandatory parallel execution** for maximum speed and efficiency.
