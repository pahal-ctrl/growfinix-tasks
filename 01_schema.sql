-- CloudFlow: B2B SaaS analytics database (PostgreSQL / Supabase)
-- Step 1: create tables

CREATE TABLE customers (
    customer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_name VARCHAR(150) NOT NULL,
    industry VARCHAR(100),
    country VARCHAR(100),
    signup_date DATE NOT NULL,
    company_size VARCHAR(50)
);

CREATE TABLE users (
    user_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    full_name VARCHAR(150),
    email VARCHAR(200) UNIQUE NOT NULL,
    signup_date DATE NOT NULL,
    user_role VARCHAR(50)
);

CREATE TABLE products (
    plan_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plan_name VARCHAR(50) NOT NULL UNIQUE,
    monthly_price NUMERIC(10,2) NOT NULL,
    annual_price NUMERIC(10,2) NOT NULL
);

CREATE TABLE subscriptions (
    subscription_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    plan_id INTEGER NOT NULL REFERENCES products(plan_id),
    start_date DATE NOT NULL,
    end_date DATE,
    billing_cycle VARCHAR(20) NOT NULL
        CHECK (billing_cycle IN ('monthly', 'annual')),
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('trialing', 'active', 'canceled', 'past_due'))
);

CREATE TABLE payments (
    payment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    subscription_id INTEGER NOT NULL REFERENCES subscriptions(subscription_id),
    amount NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
    payment_date DATE NOT NULL,
    payment_status VARCHAR(20) NOT NULL
        CHECK (payment_status IN ('successful', 'failed', 'refunded'))
);

CREATE TABLE user_activity (
    activity_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(user_id),
    activity_date TIMESTAMP NOT NULL,
    activity_type VARCHAR(100) NOT NULL,
    feature_used VARCHAR(100)
);
