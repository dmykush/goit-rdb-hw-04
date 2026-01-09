Завдання 1 

-- Створити базу даних
CREATE DATABASE LibraryManagement
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE LibraryManagement;

-- Створити таблиці
CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL
);

CREATE TABLE genres (
    genre_id INT AUTO_INCREMENT PRIMARY KEY,
    genre_name VARCHAR(100) NOT NULL
);

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE
);

CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    publication_year YEAR NOT NULL,
    author_id INT NOT NULL,
    genre_id INT NOT NULL,
    FOREIGN KEY (author_id) REFERENCES authors(author_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE borrowed_books (
    borrow_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    user_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (book_id) REFERENCES books(book_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

Завдання 2

-- Вставити тестові дані
INSERT INTO authors (author_name) VALUES
('Леся Українка'),
('Михайло Коцюбинський'),
('Сергій Жадан'),
('Оксана Забужко');

INSERT INTO genres (genre_name) VALUES
('Поезія'),
('Проза'),
('Драма'),
('Роман');

INSERT INTO users (username, email) VALUES
('ivan_petrov', 'ivan.petrov@example.com'),
('maria_koval', 'maria.koval@example.com'),
('oleksandr_sydorenko', 'oleksandr.s@example.com');

INSERT INTO books (title, publication_year, author_id, genre_id) VALUES
('Лісова пісня', 1912, 1, 3),
('Тіні забутих предків', 1912, 2, 2),
('Ворошиловград', 2010, 3, 2),
('Музей покинутих секретів', 2009, 4, 4);

INSERT INTO borrowed_books (book_id, user_id, borrow_date, return_date) VALUES
(1, 1, '2024-01-15', '2024-02-15'),
(2, 2, '2024-02-01', NULL),
(3, 1, '2024-03-10', '2024-03-25'),
(4, 3, '2024-03-20', NULL);

USE LibraryManagement;

-- Повна інформація про позичені книги
SELECT 
    bb.borrow_id AS 'ID позики',
    b.title AS 'Назва книги',
    a.author_name AS 'Автор',
    g.genre_name AS 'Жанр',
    u.username AS 'Користувач',
    u.email AS 'Email',
    bb.borrow_date AS 'Дата позики',
    bb.return_date AS 'Дата повернення',
    CASE 
        WHEN bb.return_date IS NULL THEN 'Не повернута'
        ELSE 'Повернута'
    END AS 'Статус'
FROM borrowed_books bb
JOIN books b ON bb.book_id = b.book_id
JOIN authors a ON b.author_id = a.author_id
JOIN genres g ON b.genre_id = g.genre_id
JOIN users u ON bb.user_id = u.user_id
ORDER BY bb.borrow_date;

Завдання 3

USE northwind_db;

-- Базовий запит з усіма таблицями
SELECT 
    od.id, od.quantity,
    o.order_date,
    c.name AS customer,
    p.name AS product,
    cat.name AS category,
    CONCAT(e.first_name, ' ', e.last_name) AS employee,
    s.name AS shipper,
    sup.name AS supplier
FROM order_details od
INNER JOIN orders o ON od.order_id = o.id
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e ON o.employee_id = e.id
INNER JOIN shippers s ON o.shipper_id = s.id
INNER JOIN suppliers sup ON p.supplier_id = sup.id;

-- Перевірка кількості
SELECT COUNT(*) AS total_rows FROM order_details od
INNER JOIN orders o ON od.order_id = o.id
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e ON o.employee_id = e.id
INNER JOIN shippers s ON o.shipper_id = s.id
INNER JOIN suppliers sup ON p.supplier_id = sup.id;

Завдання 4

Запит 4.1
SELECT COUNT(*) AS rows_inner_join
FROM order_details od
INNER JOIN orders o ON od.order_id = o.id
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e ON o.employee_id = e.id
INNER JOIN shippers s ON o.shipper_id = s.id
INNER JOIN suppliers sup ON p.supplier_id = sup.id;

Запит 4.2 
SELECT 'INNER JOIN' AS join_type, COUNT(*) AS total_records
FROM order_details od
INNER JOIN orders o ON od.order_id = o.id
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e ON o.employee_id = e.id
INNER JOIN shippers s ON o.shipper_id = s.id
INNER JOIN suppliers sup ON p.supplier_id = sup.id

UNION ALL

SELECT 'LEFT JOIN', COUNT(*)
FROM order_details od
LEFT JOIN orders o ON od.order_id = o.id
LEFT JOIN customers c ON o.customer_id = c.id
INNER JOIN products p ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
LEFT JOIN employees e ON o.employee_id = e.id
LEFT JOIN shippers s ON o.shipper_id = s.id
INNER JOIN suppliers sup ON p.supplier_id = sup.id;

Пояснення результату запиту 4.2
Результат:
INNER vs LEFT JOIN:
INNER JOIN: 518 рядків
LEFT JOIN: 518 рядків

Пояснення:
INNER JOIN повертає тільки рядки з співпадінням в обох таблицях.
LEFT JOIN повертає всі рядки з лівої таблиці (order_details).

У northwind_db дані мають цілісність Foreign Keys:
- Кожен order_detail має order
- Кожен order має customer, employee, shipper
- Кожен product має category та supplier

ТОМУ кількість рядків однакова. LEFT JOIN покаже більше рядків
тільки якщо є записи без зв'язків.

Запит 4.3
SELECT 
    e.id AS emp_id,
    cat.name AS category,
    COUNT(*) AS orders
FROM order_details od
INNER JOIN orders o ON od.order_id = o.id
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e ON o.employee_id = e.id
INNER JOIN shippers s ON o.shipper_id = s.id
INNER JOIN suppliers sup ON p.supplier_id = sup.id
WHERE e.id > 3 AND e.id <= 10
GROUP BY e.id, cat.name;

Запит 4.4
SELECT 
    cat.name AS category_name,
    COUNT(*) AS row_count,
    AVG(od.quantity) AS avg_quantity
FROM order_details od
INNER JOIN orders o ON od.order_id = o.id
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e ON o.employee_id = e.id
INNER JOIN shippers s ON o.shipper_id = s.id
INNER JOIN suppliers sup ON p.supplier_id = sup.id
WHERE e.id > 3 AND e.id <= 10
GROUP BY cat.name;

Запит 4.5
SELECT 
    cat.name AS category_name,
    COUNT(*) AS row_count,
    AVG(od.quantity) AS avg_quantity
FROM order_details od
INNER JOIN orders o ON od.order_id = o.id
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e ON o.employee_id = e.id
INNER JOIN shippers s ON o.shipper_id = s.id
INNER JOIN suppliers sup ON p.supplier_id = sup.id
WHERE e.id > 3 AND e.id <= 10
GROUP BY cat.name
HAVING AVG(od.quantity) > 21;

Запит 4.6
SELECT 
    cat.name AS category_name,
    COUNT(*) AS row_count,
    AVG(od.quantity) AS avg_quantity
FROM order_details od
INNER JOIN orders o ON od.order_id = o.id
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e ON o.employee_id = e.id
INNER JOIN shippers s ON o.shipper_id = s.id
INNER JOIN suppliers sup ON p.supplier_id = sup.id
WHERE e.id > 3 AND e.id <= 10
GROUP BY cat.name
HAVING AVG(od.quantity) > 21
ORDER BY row_count DESC;

Запит 4.7
SELECT 
    cat.name AS category_name,
    COUNT(*) AS row_count,
    AVG(od.quantity) AS avg_quantity
FROM order_details od
INNER JOIN orders o ON od.order_id = o.id
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN products p ON od.product_id = p.id
INNER JOIN categories cat ON p.category_id = cat.id
INNER JOIN employees e ON o.employee_id = e.id
INNER JOIN shippers s ON o.shipper_id = s.id
INNER JOIN suppliers sup ON p.supplier_id = sup.id
WHERE e.id > 3 AND e.id <= 10
GROUP BY cat.name
HAVING AVG(od.quantity) > 21
ORDER BY row_count DESC
LIMIT 4 OFFSET 1;


