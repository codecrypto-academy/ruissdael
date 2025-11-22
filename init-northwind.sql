-- Northwind Database Initialization Script con datos aleatorios
-- Base de datos para aprendizaje y práctica con MCP

-- Extensión para generar UUIDs
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Tabla de Categorías de Productos
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Proveedores
CREATE TABLE suppliers (
    supplier_id SERIAL PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL,
    contact_name VARCHAR(100),
    contact_title VARCHAR(50),
    address VARCHAR(200),
    city VARCHAR(50),
    region VARCHAR(50),
    postal_code VARCHAR(20),
    country VARCHAR(50),
    phone VARCHAR(24),
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Productos
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    supplier_id INT REFERENCES suppliers(supplier_id),
    category_id INT REFERENCES categories(category_id),
    quantity_per_unit VARCHAR(50),
    unit_price DECIMAL(10,2),
    units_in_stock INT,
    units_on_order INT,
    reorder_level INT,
    discontinued BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Usuarios/Clientes
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    customer_code VARCHAR(10) UNIQUE NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    company_name VARCHAR(100),
    contact_title VARCHAR(50),
    birth_date DATE,
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

-- Tabla de Direcciones
CREATE TABLE addresses (
    address_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id) ON DELETE CASCADE,
    address_type VARCHAR(20), -- 'shipping', 'billing', 'home', 'work'
    street_address VARCHAR(200) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state_province VARCHAR(50),
    postal_code VARCHAR(20),
    country VARCHAR(50) NOT NULL,
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Teléfonos
CREATE TABLE phones (
    phone_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id) ON DELETE CASCADE,
    phone_type VARCHAR(20), -- 'mobile', 'home', 'work', 'fax'
    phone_number VARCHAR(24) NOT NULL,
    is_primary BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Empleados
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    last_name VARCHAR(50) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    title VARCHAR(50),
    title_of_courtesy VARCHAR(10),
    birth_date DATE,
    hire_date DATE,
    address VARCHAR(200),
    city VARCHAR(50),
    region VARCHAR(50),
    postal_code VARCHAR(20),
    country VARCHAR(50),
    phone VARCHAR(24),
    extension VARCHAR(10),
    reports_to INT REFERENCES employees(employee_id),
    salary DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Órdenes
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    employee_id INT REFERENCES employees(employee_id),
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    required_date TIMESTAMP,
    shipped_date TIMESTAMP,
    ship_via INT,
    freight DECIMAL(10,2),
    ship_name VARCHAR(100),
    ship_address VARCHAR(200),
    ship_city VARCHAR(50),
    ship_region VARCHAR(50),
    ship_postal_code VARCHAR(20),
    ship_country VARCHAR(50),
    status VARCHAR(20) DEFAULT 'pending'
);

-- Tabla de Detalles de Órdenes
CREATE TABLE order_details (
    order_detail_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INT REFERENCES products(product_id),
    unit_price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL,
    discount DECIMAL(4,2) DEFAULT 0,
    CONSTRAINT chk_quantity CHECK (quantity > 0),
    CONSTRAINT chk_discount CHECK (discount >= 0 AND discount <= 1)
);

-- Insertar Categorías
INSERT INTO categories (category_name, description) VALUES
('Beverages', 'Soft drinks, coffees, teas, beers, and ales'),
('Condiments', 'Sweet and savory sauces, relishes, spreads, and seasonings'),
('Confections', 'Desserts, candies, and sweet breads'),
('Dairy Products', 'Cheeses'),
('Grains/Cereals', 'Breads, crackers, pasta, and cereal'),
('Meat/Poultry', 'Prepared meats'),
('Produce', 'Dried fruit and bean curd'),
('Seafood', 'Seaweed and fish'),
('Electronics', 'Electronic devices and accessories'),
('Books', 'Physical and digital books');

-- Insertar Proveedores (20 proveedores aleatorios)
INSERT INTO suppliers (company_name, contact_name, contact_title, address, city, region, postal_code, country, phone, email)
SELECT
    'Supplier ' || generate_series || ' Inc.',
    (ARRAY['John', 'Maria', 'Carlos', 'Anna', 'Robert', 'Lisa', 'David', 'Emma', 'Michael', 'Sophia'])[floor(random() * 10 + 1)::int] || ' ' ||
    (ARRAY['Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 'Davis', 'Rodriguez', 'Martinez'])[floor(random() * 10 + 1)::int],
    (ARRAY['Sales Manager', 'Marketing Manager', 'CEO', 'Sales Representative', 'Purchasing Manager'])[floor(random() * 5 + 1)::int],
    (floor(random() * 9999 + 1)::int)::text || ' ' || (ARRAY['Main', 'Oak', 'Maple', 'Cedar', 'Elm', 'Washington'])[floor(random() * 6 + 1)::int] || ' St.',
    (ARRAY['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix', 'Philadelphia', 'San Antonio', 'San Diego', 'Dallas', 'Austin'])[floor(random() * 10 + 1)::int],
    (ARRAY['NY', 'CA', 'IL', 'TX', 'AZ', 'PA'])[floor(random() * 6 + 1)::int],
    (floor(random() * 90000 + 10000)::int)::text,
    (ARRAY['USA', 'Canada', 'Mexico', 'UK', 'Germany', 'France', 'Spain', 'Italy'])[floor(random() * 8 + 1)::int],
    '+1-' || (floor(random() * 900 + 100)::int)::text || '-' || (floor(random() * 900 + 100)::int)::text || '-' || (floor(random() * 9000 + 1000)::int)::text,
    'supplier' || generate_series || '@example.com'
FROM generate_series(1, 20);

-- Insertar Productos (50 productos aleatorios)
INSERT INTO products (product_name, supplier_id, category_id, quantity_per_unit, unit_price, units_in_stock, units_on_order, reorder_level, discontinued)
SELECT
    (ARRAY['Premium', 'Deluxe', 'Classic', 'Super', 'Ultra', 'Mega', 'Special', 'Original', 'Fresh', 'Natural'])[floor(random() * 10 + 1)::int] || ' ' ||
    (ARRAY['Coffee', 'Tea', 'Juice', 'Cheese', 'Bread', 'Pasta', 'Sauce', 'Candy', 'Chocolate', 'Cookies', 'Fish', 'Meat', 'Fruit', 'Vegetables', 'Rice'])[floor(random() * 15 + 1)::int] || ' ' ||
    generate_series,
    floor(random() * 20 + 1)::int,
    floor(random() * 10 + 1)::int,
    (floor(random() * 20 + 1)::int)::text || ' ' || (ARRAY['boxes', 'bottles', 'cans', 'packages', 'bags', 'units'])[floor(random() * 6 + 1)::int],
    (random() * 95 + 5)::numeric(10,2),
    floor(random() * 100 + 10)::int,
    floor(random() * 20)::int,
    floor(random() * 15 + 5)::int,
    random() < 0.1
FROM generate_series(1, 50);

-- Insertar 80 Clientes/Usuarios con datos aleatorios
INSERT INTO customers (customer_code, first_name, last_name, email, company_name, contact_title, birth_date, is_active)
SELECT
    'CUST' || LPAD(generate_series::text, 5, '0'),
    (ARRAY['James', 'John', 'Robert', 'Michael', 'William', 'David', 'Richard', 'Joseph', 'Thomas', 'Charles',
           'Mary', 'Patricia', 'Jennifer', 'Linda', 'Elizabeth', 'Barbara', 'Susan', 'Jessica', 'Sarah', 'Karen',
           'Carlos', 'Maria', 'Jose', 'Luis', 'Ana', 'Sofia', 'Diego', 'Miguel', 'Pablo', 'Juan'])[floor(random() * 30 + 1)::int],
    (ARRAY['Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 'Davis', 'Rodriguez', 'Martinez',
           'Hernandez', 'Lopez', 'Gonzalez', 'Wilson', 'Anderson', 'Thomas', 'Taylor', 'Moore', 'Jackson', 'Martin',
           'Lee', 'Perez', 'Thompson', 'White', 'Harris', 'Sanchez', 'Clark', 'Ramirez', 'Lewis', 'Robinson'])[floor(random() * 30 + 1)::int],
    'customer' || generate_series || '@example.com',
    CASE WHEN random() < 0.6 THEN
        (ARRAY['Tech Solutions', 'Global Traders', 'Best Buy Corp', 'Quick Services', 'Smart Systems', 'Prime Industries',
               'Elite Consulting', 'Metro Group', 'Apex Partners', 'Bright Future LLC'])[floor(random() * 10 + 1)::int] || ' ' || generate_series
    ELSE NULL END,
    (ARRAY['Owner', 'Manager', 'Director', 'Sales Representative', 'Purchasing Agent', 'Marketing Coordinator'])[floor(random() * 6 + 1)::int],
    DATE '1950-01-01' + (random() * (DATE '2000-12-31' - DATE '1950-01-01'))::int,
    random() < 0.95
FROM generate_series(1, 80);

-- Insertar Direcciones para los 80 clientes (cada cliente tiene 1-3 direcciones)
INSERT INTO addresses (customer_id, address_type, street_address, city, state_province, postal_code, country, is_default)
SELECT
    c.customer_id,
    (ARRAY['shipping', 'billing', 'home', 'work'])[floor(random() * 4 + 1)::int],
    (floor(random() * 9999 + 1)::int)::text || ' ' ||
    (ARRAY['Main', 'Oak', 'Maple', 'Cedar', 'Elm', 'Washington', 'Park', 'Lake', 'Hill', 'Forest', 'River', 'Spring',
           'Sunset', 'Broadway', 'First', 'Second', 'Third', 'Fourth', 'Fifth'])[floor(random() * 19 + 1)::int] || ' ' ||
    (ARRAY['Street', 'Avenue', 'Boulevard', 'Drive', 'Lane', 'Road', 'Way', 'Court', 'Place'])[floor(random() * 9 + 1)::int] || ' ' ||
    (ARRAY['Apt', 'Suite', 'Unit', '#'])[floor(random() * 4 + 1)::int] || ' ' || (floor(random() * 999 + 1)::int)::text,
    (ARRAY['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix', 'Philadelphia', 'San Antonio', 'San Diego',
           'Dallas', 'Austin', 'Jacksonville', 'Fort Worth', 'Columbus', 'Charlotte', 'San Francisco', 'Indianapolis',
           'Seattle', 'Denver', 'Washington', 'Boston', 'El Paso', 'Nashville', 'Detroit', 'Portland', 'Las Vegas',
           'Memphis', 'Louisville', 'Baltimore', 'Milwaukee', 'Albuquerque'])[floor(random() * 30 + 1)::int],
    (ARRAY['AL', 'AK', 'AZ', 'AR', 'CA', 'CO', 'CT', 'DE', 'FL', 'GA', 'HI', 'ID', 'IL', 'IN', 'IA', 'KS', 'KY',
           'LA', 'ME', 'MD', 'MA', 'MI', 'MN', 'MS', 'MO', 'MT', 'NE', 'NV', 'NH', 'NJ', 'NM', 'NY', 'NC', 'ND',
           'OH', 'OK', 'OR', 'PA', 'RI', 'SC', 'SD', 'TN', 'TX', 'UT', 'VT', 'VA', 'WA', 'WV', 'WI', 'WY'])[floor(random() * 50 + 1)::int],
    (floor(random() * 90000 + 10000)::int)::text,
    (ARRAY['USA', 'Canada', 'Mexico'])[floor(random() * 3 + 1)::int],
    addr_num = 1
FROM customers c
CROSS JOIN generate_series(1, floor(random() * 3 + 1)::int) AS addr_num;

-- Insertar Teléfonos para los 80 clientes (cada cliente tiene 1-3 teléfonos)
INSERT INTO phones (customer_id, phone_type, phone_number, is_primary)
SELECT
    c.customer_id,
    (ARRAY['mobile', 'home', 'work', 'fax'])[floor(random() * 4 + 1)::int],
    '+' || (ARRAY['1', '52', '44', '49', '33'])[floor(random() * 5 + 1)::int] || '-' ||
    (floor(random() * 900 + 100)::int)::text || '-' ||
    (floor(random() * 900 + 100)::int)::text || '-' ||
    (floor(random() * 9000 + 1000)::int)::text,
    phone_num = 1
FROM customers c
CROSS JOIN generate_series(1, floor(random() * 3 + 1)::int) AS phone_num;

-- Insertar Empleados (15 empleados)
INSERT INTO employees (last_name, first_name, title, title_of_courtesy, birth_date, hire_date, address, city, region, postal_code, country, phone, extension, reports_to, salary)
SELECT
    (ARRAY['Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 'Davis', 'Rodriguez', 'Martinez'])[floor(random() * 10 + 1)::int],
    (ARRAY['Andrew', 'Nancy', 'Janet', 'Margaret', 'Steven', 'Michael', 'Robert', 'Laura', 'Anne', 'Peter'])[floor(random() * 10 + 1)::int],
    (ARRAY['Sales Manager', 'Sales Representative', 'Vice President Sales', 'Sales Coordinator', 'Marketing Manager', 'IT Manager', 'HR Manager'])[floor(random() * 7 + 1)::int],
    (ARRAY['Mr.', 'Ms.', 'Mrs.', 'Dr.'])[floor(random() * 4 + 1)::int],
    DATE '1955-01-01' + (random() * (DATE '1990-12-31' - DATE '1955-01-01'))::int,
    DATE '2000-01-01' + (random() * (DATE '2023-12-31' - DATE '2000-01-01'))::int,
    (floor(random() * 9999 + 1)::int)::text || ' ' || (ARRAY['Main', 'Oak', 'Maple', 'Cedar'])[floor(random() * 4 + 1)::int] || ' St.',
    (ARRAY['Seattle', 'Tacoma', 'Kirkland', 'Redmond', 'London', 'Paris'])[floor(random() * 6 + 1)::int],
    (ARRAY['WA', 'OR', 'CA', 'London', 'BC'])[floor(random() * 5 + 1)::int],
    (floor(random() * 90000 + 10000)::int)::text,
    (ARRAY['USA', 'UK', 'Canada'])[floor(random() * 3 + 1)::int],
    '+1-' || (floor(random() * 900 + 100)::int)::text || '-' || (floor(random() * 900 + 100)::int)::text || '-' || (floor(random() * 9000 + 1000)::int)::text,
    (floor(random() * 900 + 100)::int)::text,
    CASE WHEN generate_series > 3 THEN floor(random() * 3 + 1)::int ELSE NULL END,
    (random() * 70000 + 30000)::numeric(10,2)
FROM generate_series(1, 15);

-- Insertar Órdenes (120 órdenes aleatorias)
INSERT INTO orders (customer_id, employee_id, order_date, required_date, shipped_date, ship_via, freight, ship_name, ship_address, ship_city, ship_region, ship_postal_code, ship_country, status)
SELECT
    floor(random() * 80 + 1)::int,
    floor(random() * 15 + 1)::int,
    TIMESTAMP '2023-01-01' + (random() * (TIMESTAMP '2024-12-31' - TIMESTAMP '2023-01-01')),
    TIMESTAMP '2023-01-01' + (random() * (TIMESTAMP '2025-01-31' - TIMESTAMP '2023-01-01')),
    CASE WHEN random() < 0.7 THEN
        TIMESTAMP '2023-01-01' + (random() * (TIMESTAMP '2024-12-31' - TIMESTAMP '2023-01-01'))
    ELSE NULL END,
    floor(random() * 3 + 1)::int,
    (random() * 200 + 10)::numeric(10,2),
    'Ship to Customer ' || floor(random() * 80 + 1)::int,
    (floor(random() * 9999 + 1)::int)::text || ' ' || (ARRAY['Main', 'Oak', 'Maple'])[floor(random() * 3 + 1)::int] || ' St.',
    (ARRAY['New York', 'Los Angeles', 'Chicago', 'Houston'])[floor(random() * 4 + 1)::int],
    (ARRAY['NY', 'CA', 'IL', 'TX'])[floor(random() * 4 + 1)::int],
    (floor(random() * 90000 + 10000)::int)::text,
    'USA',
    (ARRAY['pending', 'processing', 'shipped', 'delivered', 'cancelled'])[floor(random() * 5 + 1)::int]
FROM generate_series(1, 120);

-- Insertar Detalles de Órdenes (cada orden tiene 1-5 productos)
INSERT INTO order_details (order_id, product_id, unit_price, quantity, discount)
SELECT
    o.order_id,
    floor(random() * 50 + 1)::int,
    (random() * 95 + 5)::numeric(10,2),
    floor(random() * 10 + 1)::int,
    (ARRAY[0, 0, 0, 0.05, 0.10, 0.15, 0.20])[floor(random() * 7 + 1)::int]
FROM orders o
CROSS JOIN generate_series(1, floor(random() * 5 + 1)::int);

-- Crear índices para mejorar el rendimiento
CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_customers_customer_code ON customers(customer_code);
CREATE INDEX idx_addresses_customer_id ON addresses(customer_id);
CREATE INDEX idx_phones_customer_id ON phones(customer_id);
CREATE INDEX idx_orders_customer_id ON orders(customer_id);
CREATE INDEX idx_orders_employee_id ON orders(employee_id);
CREATE INDEX idx_order_details_order_id ON order_details(order_id);
CREATE INDEX idx_order_details_product_id ON order_details(product_id);
CREATE INDEX idx_products_category_id ON products(category_id);
CREATE INDEX idx_products_supplier_id ON products(supplier_id);

-- Crear vistas útiles para análisis
CREATE VIEW customer_summary AS
SELECT
    c.customer_id,
    c.customer_code,
    c.first_name || ' ' || c.last_name AS full_name,
    c.email,
    c.company_name,
    COUNT(DISTINCT a.address_id) AS address_count,
    COUNT(DISTINCT p.phone_id) AS phone_count,
    COUNT(DISTINCT o.order_id) AS order_count,
    COALESCE(SUM(od.unit_price * od.quantity * (1 - od.discount)), 0) AS total_purchased
FROM customers c
LEFT JOIN addresses a ON c.customer_id = a.customer_id
LEFT JOIN phones p ON c.customer_id = p.customer_id
LEFT JOIN orders o ON c.customer_id = o.customer_id
LEFT JOIN order_details od ON o.order_id = od.order_id
GROUP BY c.customer_id, c.customer_code, c.first_name, c.last_name, c.email, c.company_name;

CREATE VIEW order_summary AS
SELECT
    o.order_id,
    o.order_date,
    c.first_name || ' ' || c.last_name AS customer_name,
    e.first_name || ' ' || e.last_name AS employee_name,
    o.status,
    COUNT(od.order_detail_id) AS item_count,
    SUM(od.unit_price * od.quantity * (1 - od.discount)) AS total_amount
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN employees e ON o.employee_id = e.employee_id
LEFT JOIN order_details od ON o.order_id = od.order_id
GROUP BY o.order_id, o.order_date, c.first_name, c.last_name, e.first_name, e.last_name, o.status;

CREATE VIEW product_inventory AS
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    s.company_name AS supplier_name,
    p.unit_price,
    p.units_in_stock,
    p.units_on_order,
    p.reorder_level,
    CASE
        WHEN p.units_in_stock <= p.reorder_level THEN 'Low Stock'
        WHEN p.units_in_stock > p.reorder_level * 2 THEN 'Adequate Stock'
        ELSE 'Normal Stock'
    END AS stock_status
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN suppliers s ON p.supplier_id = s.supplier_id
WHERE p.discontinued = FALSE;

-- Información de resumen
DO $$
DECLARE
    customer_count INT;
    address_count INT;
    phone_count INT;
    order_count INT;
    product_count INT;
BEGIN
    SELECT COUNT(*) INTO customer_count FROM customers;
    SELECT COUNT(*) INTO address_count FROM addresses;
    SELECT COUNT(*) INTO phone_count FROM phones;
    SELECT COUNT(*) INTO order_count FROM orders;
    SELECT COUNT(*) INTO product_count FROM products;

    RAISE NOTICE '=== Base de datos Northwind inicializada correctamente ===';
    RAISE NOTICE 'Clientes/Usuarios: %', customer_count;
    RAISE NOTICE 'Direcciones: %', address_count;
    RAISE NOTICE 'Teléfonos: %', phone_count;
    RAISE NOTICE 'Órdenes: %', order_count;
    RAISE NOTICE 'Productos: %', product_count;
    RAISE NOTICE '========================================================';
END $$;
