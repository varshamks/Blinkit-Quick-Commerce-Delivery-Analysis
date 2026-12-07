
CREATE DATABASE IF NOT EXISTS blinkit_ops;

USE blinkit_ops;

-- 1. Clusters table
CREATE TABLE IF NOT EXISTS clusters (
    cluster_id INT PRIMARY KEY,
    cluster_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL
);

-- 2. Dark stores table
CREATE TABLE IF NOT EXISTS dark_stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(100) NOT NULL,
    cluster_id INT NOT NULL,
    pickers_on_shift INT NOT NULL,
    FOREIGN KEY (cluster_id)
        REFERENCES clusters(cluster_id)
);

-- 3. Categories table
CREATE TABLE IF NOT EXISTS categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
);

-- 4. Orders table
CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    store_id INT NOT NULL,
    category_id INT NOT NULL,
    order_week INT NOT NULL,
    order_hour INT NOT NULL,
    day_part VARCHAR(30) NOT NULL,
    pick_minutes INT NOT NULL,
    ride_minutes INT NOT NULL,
    delivery_minutes INT NOT NULL,
    within_10_min TINYINT NOT NULL,
    order_value_inr INT NOT NULL,
    FOREIGN KEY (store_id)
        REFERENCES dark_stores(store_id),
    FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
);
