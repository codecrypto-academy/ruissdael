# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Next.js 16 web application that provides both SQL and natural language query interfaces for the Northwind PostgreSQL database. Users can toggle between two modes:

- **SQL Mode**: Direct SQL query execution
- **Natural Language Mode**: AI-powered query generation using Claude (Anthropic's API) to convert natural language questions into SQL queries

The application uses the MCP (Model Context Protocol) server to execute SQL queries and display results in a table format.

## Architecture

### Database Layer
- **PostgreSQL Database**: Northwind database running in Docker
  - Container name: `northwind-postgres`
  - Connection: `localhost:5432`
  - Credentials: `postgres/postgres`
  - Database name: `northwind` (80 customers)
  - Initialization script: `init-northwind.sql` (contains schema and sample data)
  - **Tables**: customers, addresses, phones, categories, suppliers, products, employees, orders, order_details
  - **Note**: Normalized design - customer addresses and phones are in separate tables

### Application Structure
- **Frontend**: Next.js 16 with React 19, App Router architecture
  - `web/app/page.tsx`: Main UI with toggle switch to select between SQL and Natural modes
    - SQL Mode: Direct SQL query input
    - Natural Mode: Natural language question input
  - Mode-aware interface with dynamic placeholders and labels
  - Displays generated SQL when using Natural mode
  - `web/app/layout.tsx`: Root layout with Geist fonts
  - Styling: Tailwind CSS v4 with dark mode support

- **Backend API**: Next.js API Routes
  - `web/app/api/query/route.ts`: POST endpoint that accepts SQL queries
  - `web/app/api/natural/route.ts`: POST endpoint that converts natural language to SQL using Claude API
  - Security: Only SELECT queries are allowed in both endpoints
  - Returns structured JSON with columns, rows, metadata, and generated SQL (for natural mode)

- **Database Connection**: `web/lib/db.ts`
  - Uses `pg` library with connection pooling
  - Multiple fallback connection methods for reliability
  - Verifies connection to correct database before executing queries
  - Environment-based configuration via `.env.local`

### Data Flow

**SQL Mode Flow:**
1. User enters SQL query in textarea on homepage
2. Frontend sends POST request to `/api/query`
3. API route validates query (must be SELECT)
4. Database client executes query on Northwind database
5. Results formatted and returned as JSON
6. Frontend displays results in responsive table

**Natural Language Mode Flow:**
1. User enters natural language question (e.g., "¿Cuáles son los 10 clientes más recientes?")
2. Frontend sends POST request to `/api/natural`
3. API route sends question + database schema to Claude API (Anthropic)
4. Claude generates SQL query from natural language
5. API validates generated SQL (must be SELECT)
6. Database client executes generated SQL on Northwind database
7. Results formatted and returned as JSON (includes generated SQL)
8. Frontend displays both the generated SQL query and results in table

## Development Commands

### First-time Setup
```bash
cd web
npm install
```

**Note**: See `web/SETUP.md` for detailed setup instructions including Docker configuration.

### Environment Configuration

**Option A: Automatic Setup (Recommended)**
```bash
cd web
npm run setup
```
This script automatically creates `.env.local` and `.env.example` files.

**Option B: Manual Setup**
Copy `.env.example` to `.env.local` and configure database credentials:
```bash
cp .env.example .env.local
```

**Required Environment Variables:**
- `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME`: PostgreSQL connection details
- `ANTHROPIC_API_KEY`: Required for Natural Language mode (get your key at https://console.anthropic.com/)

**Note**: SQL mode works without `ANTHROPIC_API_KEY`, but Natural Language mode requires it.

### Docker Commands
```bash
# Check if PostgreSQL container is running
docker ps

# Start the Northwind PostgreSQL container
docker start northwind-postgres

# Stop the container
docker stop northwind-postgres

# View container logs
docker logs northwind-postgres

# Inspect container configuration
docker inspect northwind-postgres
```

### Running the Application
```bash
cd web
npm run dev
```
Application runs on http://localhost:3000

### Building for Production
```bash
cd web
npm run build
npm start
```

### Linting
```bash
cd web
npm run lint
```

## Key Dependencies
- **next**: 16.0.3 (App Router)
- **react**: 19.2.0
- **pg**: ^8.16.3 (PostgreSQL client)
- **tailwindcss**: ^4 (PostCSS-based)
- **typescript**: ^5

## Database Connection Details

The database connection logic in `lib/db.ts` implements:
- **Connection pooling** with configurable pool size (max: 20)
- **Database verification** before query execution
- **Multiple connection strategies** with automatic fallback (3 methods)
- **Connection reuse** via singleton pool pattern
- **Query-specific connections** via `queryNorthwind()` helper

### Connection Strategy
The code implements 3 fallback connection methods to handle encoding issues with the `pg` driver on Windows:
1. Direct parameters with database name as string literal
2. Connection string without URL encoding
3. Connection string with password encoding only

This approach resolves known issues where the database name encoding causes connection failures on Windows systems.

Environment variables used:
- `DB_HOST`: Database host (default: localhost)
- `DB_PORT`: Database port (default: 5454)
- `DB_USER`: Database user (default: postgres)
- `DB_PASSWORD`: Database password (default: postgres123)

### Connection Pool Configuration
- `max`: 20 connections
- `idleTimeoutMillis`: 30000 (30 seconds)
- `connectionTimeoutMillis`: 2000 (2 seconds)
- `client_encoding`: UTF8
- `application_name`: northwind-web-app

## Important Implementation Notes

### Security
- API route only accepts SELECT queries to prevent data modification
- Query validation happens before database execution
- Connection credentials stored in environment variables

### Error Handling
- Database connection errors are caught and mapped to user-friendly messages
- PostgreSQL error codes are translated (e.g., 3D000 for missing database, 28P01 for auth errors)
- Frontend displays errors in a dedicated error panel with red styling

### TypeScript Configuration
- Target: ES2017
- Module resolution: bundler
- Path alias: `@/*` maps to `web/*`
- Strict mode enabled

### Styling Approach
- Tailwind v4 with PostCSS integration
- Dark mode support using `dark:` variants
- Custom color scheme: zinc palette for neutral grays
- Responsive design with mobile-first approach

## Troubleshooting

### Database Connection Issues

**Problem**: Connection fails with encoding or database name errors
**Solution**: The code implements multiple connection strategies with automatic fallback. Check console logs to see which method succeeded or failed.

**Problem**: "Database does not exist" error
**Solution**:
1. Verify PostgreSQL container is running: `docker ps`
2. Confirm database exists: `docker exec northwind-postgres psql -U postgres -l`
3. Check init script was executed during container creation

**Problem**: Authentication errors (code 28P01)
**Solution**: Verify password is `postgres123` in `.env.local` and matches container configuration

**Problem**: Port 5454 already in use
**Solution**: Check for other processes using the port or modify `DB_PORT` in `.env.local`

### Known Issues and Solutions

**Windows Encoding Issue**: The `pg` driver on Windows can have problems with database name encoding. The connection code handles this with multiple fallback strategies:
- First tries direct parameters
- Falls back to unencoded connection string
- Final fallback with password-only encoding

This ensures reliable connections across different Windows configurations.

## Sample Queries

### SQL Mode Examples

Example queries for testing (all must be SELECT only):

```sql
-- View all customers
SELECT * FROM customers LIMIT 10;

-- Products with categories
SELECT p.product_name, c.category_name, p.unit_price
FROM products p
JOIN categories c ON p.category_id = c.category_id
LIMIT 20;

-- Orders per customer
SELECT c.first_name, c.last_name, COUNT(o.order_id) as total_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_orders DESC
LIMIT 10;
```

### Natural Language Mode Examples

Example questions for testing Natural Language mode:

```text
¿Cuáles son los 10 clientes más recientes?

Muéstrame los productos más caros con sus categorías

¿Qué empleados han procesado más pedidos?

Lista los productos que están agotados (sin stock)

¿Cuáles son los proveedores de España?

Muestra el total de ventas por categoría de producto

¿Qué clientes han hecho más de 5 pedidos?

Lista las órdenes enviadas en el último mes

¿Cuál es el precio promedio de productos por categoría?

Muéstrame los 5 productos más vendidos
```

**Note**: Natural Language mode requires `ANTHROPIC_API_KEY` to be configured in `.env.local`

## Additional Resources

- `web/SETUP.md`: Detailed setup guide with step-by-step instructions
- `init-northwind.sql`: Database schema and sample data initialization
- `.env.example`: Template for environment variables
