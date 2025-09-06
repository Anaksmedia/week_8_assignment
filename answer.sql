-- Library Management System Database Schema
-- Created by: Saib Chibole Anakala
-- Date: 9/6/2025

-- Create Database
CREATE DATABASE IF NOT EXISTS library_management_system;
USE library_management_system;

-- Create Categories Table
CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Publishers Table
CREATE TABLE Publishers (
    publisher_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    address TEXT,
    phone VARCHAR(20),
    email VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Authors Table
CREATE TABLE Authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    birth_date DATE,
    biography TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Books Table
CREATE TABLE Books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    category_id INT NOT NULL,
    publisher_id INT NOT NULL,
    publish_year YEAR,
    edition VARCHAR(50),
    total_copies INT DEFAULT 1,
    available_copies INT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id) ON DELETE CASCADE,
    FOREIGN KEY (publisher_id) REFERENCES Publishers(publisher_id) ON DELETE CASCADE
);

-- Create Book-Authors Junction Table (Many-to-Many Relationship)
CREATE TABLE Book_Authors (
    book_id INT NOT NULL,
    author_id INT NOT NULL,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id) ON DELETE CASCADE
);

-- Create Members Table
CREATE TABLE Members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    join_date DATE NOT NULL,
    membership_status ENUM('Active', 'Inactive', 'Suspended') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Loans Table
CREATE TABLE Loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    loan_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    status ENUM('Active', 'Returned', 'Overdue') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES Members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE
);

-- Create Fines Table
CREATE TABLE Fines (
    fine_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    issue_date DATE NOT NULL,
    paid_date DATE,
    status ENUM('Pending', 'Paid') DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (loan_id) REFERENCES Loans(loan_id) ON DELETE CASCADE
);

-- Create Reservations Table
CREATE TABLE Reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date DATE NOT NULL,
    status ENUM('Pending', 'Fulfilled', 'Cancelled') DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES Members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE
);

-- Insert Sample Data

-- Insert Categories
INSERT INTO Categories (name, description) VALUES
('Fiction', 'Novels and fictional works'),
('Science', 'Scientific books and publications'),
('History', 'Historical accounts and analysis'),
('Technology', 'Books about technology and computing'),
('Biography', 'Biographical accounts of people''s lives');

-- Insert Publishers
INSERT INTO Publishers (name, address, phone, email) VALUES
('Penguin Random House', '123 Book Ave, New York, NY', '123-456-7890', 'contact@penguin.com'),
('HarperCollins', '456 Publisher St, London, UK', '444-555-6666', 'info@harpercollins.com'),
('Springer Nature', '789 Science Rd, Berlin, Germany', '777-888-9999', 'support@springernature.com');

-- Insert Authors
INSERT INTO Authors (first_name, last_name, birth_date) VALUES
('George', 'Orwell', '1903-06-25'),
('Isaac', 'Asimov', '1920-01-02'),
('Stephen', 'Hawking', '1942-01-08'),
('Walter', 'Isaacson', '1952-05-20');

-- Insert Books
INSERT INTO Books (title, isbn, category_id, publisher_id, publish_year, edition, total_copies, available_copies) VALUES
('1984', '978-0451524935', 1, 1, 1949, '1st Edition', 5, 5),
('Foundation', '978-0553293357', 1, 2, 1951, '2nd Edition', 3, 3),
('A Brief History of Time', '978-0553109535', 2, 3, 1988, '10th Anniversary Edition', 4, 4),
('Steve Jobs', '978-1451648539', 5, 1, 2011, '1st Edition', 2, 2);

-- Link Books to Authors
INSERT INTO Book_Authors (book_id, author_id) VALUES
(1, 1), -- 1984 by George Orwell
(2, 2), -- Foundation by Isaac Asimov
(3, 3), -- A Brief History of Time by Stephen Hawking
(4, 4); -- Steve Jobs by Walter Isaacson

-- Insert Members
INSERT INTO Members (first_name, last_name, email, phone, address, join_date) VALUES
('John', 'Doe', 'john.doe@email.com', '555-123-4567', '123 Main St, Anytown', '2023-01-15'),
('Jane', 'Smith', 'jane.smith@email.com', '555-987-6543', '456 Oak Ave, Somewhere', '2023-02-20'),
('Robert', 'Johnson', 'robert.j@email.com', '555-456-7890', '789 Pine Rd, Nowhere', '2023-03-10');

-- Create Indexes for better performance
CREATE INDEX idx_books_title ON Books(title);
CREATE INDEX idx_books_isbn ON Books(isbn);
CREATE INDEX idx_members_email ON Members(email);
CREATE INDEX idx_loans_dates ON Loans(loan_date, due_date, return_date);
CREATE INDEX idx_fines_status ON Fines(status);
CREATE INDEX idx_reservations_status ON Reservations(status);

-- Create Views for common queries

-- View for available books
CREATE VIEW Available_Books AS
SELECT 
    b.book_id, 
    b.title, 
    GROUP_CONCAT(CONCAT(a.first_name, ' ', a.last_name) SEPARATOR ', ') AS authors,
    c.name AS category,
    p.name AS publisher,
    b.available_copies
FROM Books b
JOIN Book_Authors ba ON b.book_id = ba.book_id
JOIN Authors a ON ba.author_id = a.author_id
JOIN Categories c ON b.category_id = c.category_id
JOIN Publishers p ON b.publisher_id = p.publisher_id
WHERE b.available_copies > 0
GROUP BY b.book_id;

-- View for current active loans
CREATE VIEW Active_Loans AS
SELECT 
    l.loan_id,
    m.first_name,
    m.last_name,
    m.email,
    b.title,
    l.loan_date,
    l.due_date,
    DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM Loans l
JOIN Members m ON l.member_id = m.member_id
JOIN Books b ON l.book_id = b.book_id
WHERE l.return_date IS NULL;

-- View for unpaid fines
CREATE VIEW Unpaid_Fines AS
SELECT 
    f.fine_id,
    m.first_name,
    m.last_name,
    m.email,
    b.title,
    f.amount,
    f.issue_date,
    DATEDIFF(CURDATE(), f.issue_date) AS days_unpaid
FROM Fines f
JOIN Loans l ON f.loan_id = l.loan_id
JOIN Members m ON l.member_id = m.member_id
JOIN Books b ON l.book_id = b.book_id
WHERE f.status = 'Pending';