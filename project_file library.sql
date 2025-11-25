---library management systemm
--- creating branch table
CREATE TABLE branch
(
branch_id VARCHAR PRIMARY KEY,
manager_id	VARCHAR,
branch_address VARCHAR,
contact_no VARCHAR
);

--- creating employees table
CREATE TABLE employees
(
emp_id VARCHAR PRIMARY KEY,
emp_name VARCHAR,
position VARCHAR,
salary	INT,
branch_id VARCHAR --FK
);

--- creating books table
CREATE TABLE books
(
isbn 	VARCHAR PRIMARY KEY,
book_title	VARCHAR,
category  VARCHAR,
rental_price FLOAT,
status	VARCHAR,
author VARCHAR,
publisher VARCHAR
)

--- creating members table

CREATE TABLE members
(
   member_id VARCHAR PRIMARY KEY,	
   member_name VARCHAR,
   member_address VARCHAR,
   reg_date DATE
);


--- creating issued status table
CREATE TABLE issued_status
(
  issued_id VARCHAR PRIMARY KEY,
  issued_member_id VARCHAR,  --FK
  issued_book_name VARCHAR, 
  issued_date DATE,
  issued_book_isbn VARCHAR, --FK
  issued_emp_id VARCHAR --FK
  );


  --- creating return_status status table
  CREATE TABLE return_status
  (
    return_id VARCHAR PRIMARY KEY,
	issued_id	VARCHAR,  --FK
	return_book_name VARCHAR,
	return_date	DATE,
	return_book_isbn VARCHAR
	);

	---FOREIGN KEY
ALTER TABLE issued_status
ADD CONSTRAINT fk_members
FOREIGN KEY (issued_member_id)
REFERENCES members(member_id);

ALTER TABLE issued_status
ADD CONSTRAINT fk_books
FOREIGN KEY (issued_book_isbn)
REFERENCES books(isbn);

ALTER TABLE return_status
ADD CONSTRAINT fk_issued_status
FOREIGN KEY (issued_id)
REFERENCES issued_status(issued_id);

ALTER TABLE employees
ADD CONSTRAINT fk_branch
FOREIGN KEY (branch_id)
REFERENCES branch(branch_id);

SELECT * FROM members;
SELECT * FROM branch;
SELECT * FROM employees;
SELECT * FROM books;
SELECT * FROM issued_status;
SELECT * FROM return_status;
--- project tasks
---1. Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"
INSERT INTO books(isbn, book_title,category,rental_price,status,author,publisher)
VALUES ('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');

--- Update an Existing Member's Address
UPDATE members
SET member_address = '125 Main St'
WHERE member_id= 'C101';
SELECT * FROM members;

---Delete a Record from the Issued Status Table -- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.
DELETE FROM issued_status
WHERE issued_id = 'IS121';
SELECT * FROM issued_status;

--- Retrieve All Books Issued by a Specific Employee -- Objective: Select all books issued by the employee with emp_id = 'E101'.
SELECT * FROM employees
WHERE emp_id = 'E101';

--- List Members Who Have Issued More Than One Book -- Objective: Use GROUP BY to find members who have issued more than one book.
SELECT 
   issued_member_id,
   COUNT(*) AS total_no_of_books_issued
FROM issued_status
GROUP BY 1
HAVING COUNT(*)>1;


---CTAS (Create Table As Select)
--Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**
CREATE TABLE books_cnts
AS
SELECT 
    b.isbn,
	b.book_title,
	COUNT(ist.issued_id) as no_issued
FROM books as b
JOIN
issued_status as ist
ON ist.issued_book_isbn = b.isbn
GROUP BY 1,2;

SELECT * FROM books_cnts;

---Data Analysis & Findings
---Retrieve All Books in a Specific Category:

SELECT * FROM books
WHERE category = 'Classic';

---Find Total Rental Income by Category:
SELECT 
  b.category,
  SUM(b.rental_price),
  COUNT(*)
 FROM books as b
JOIN
issued_status as ist
ON ist.issued_book_isbn = b.isbn
GROUP BY 1;

---List Members Who Registered in the Last 180 Days:
SELECT * FROM members
WHERE reg_date>= CURRENT_DATE - INTERVAL '180 days'


INSERT INTO members(member_id,member_name,member_address,reg_date)
VALUES('C118','Sam','145 Main St','2024-04-01'),
       ('C119','John','123 Main St','2024-05-01');

---List Employees with Their Branch Manager's Name and their branch details:

SELECT 
    e1.*,
    b.manager_id,
    e2.emp_name as manager
FROM employees AS e1
JOIN
branch as b
ON b.branch_id = e1.branch_id
JOIN
employees as e2
ON b.manager_id = e2.emp_id


---Create a Table of Books with Rental Price Above a Certain Threshold:
CREATE TABLE books_price_greater_than_seven
AS
 SELECT * FROM books
  WHERE rental_price > 7
  
 SELECT * FROM books_price_greater_than_seven;

 ---Retrieve the List of Books Not Yet Returned
 SELECT 
   DISTINCT ist.issued_book_name
 FROM issued_status AS ist
 LEFT JOIN 
 return_status AS rs
 ON ist.issued_id = rs.issued_id
 WHERE rs.return_id IS NOT NULL
 

 ---Identify Members with Overdue Books
---Write a query to identify members who have overdue books (assume a 30-day return period). 
---Display the member's_id, member's name, book title, issue date, and days overdue.
SELECT 
    ist.issued_member_id,
    m.member_name,
    bk.book_title,
    ist.issued_date,
    -- rs.return_date,
    CURRENT_DATE - ist.issued_date as over_dues_days
FROM issued_status as ist
JOIN 
members as m
    ON m.member_id = ist.issued_member_id
JOIN 
books as bk
ON bk.isbn = ist.issued_book_isbn
LEFT JOIN 
return_status as rs
ON rs.issued_id = ist.issued_id
WHERE 
    rs.return_date IS NULL
    AND
    (CURRENT_DATE - ist.issued_date) > 30
ORDER BY 1


---Update Book Status on Return
---Write a query to update the status of books in the books table to "Yes" when they are returned (based on entries in the return_status table).

---store procudure
CREATE OR REPLACE PROCEDURE add_return_records(p_return_id VARCHAR(10), p_issued_id VARCHAR(10))
LANGUAGE plpgsql
AS $$

DECLARE
    v_isbn VARCHAR(50);
    v_book_name VARCHAR(80);
    
BEGIN
    -- all your logic and code
    -- inserting into returns based on users input
    INSERT INTO return_status(return_id, issued_id, return_date)
    VALUES
    (p_return_id, p_issued_id, CURRENT_DATE);

    SELECT 
        issued_book_isbn,
        issued_book_name
        INTO
        v_isbn,
        v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id;

    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;

    RAISE NOTICE 'Thank you for returning the book: %', v_book_name;
    
END;
$$


-- Testing FUNCTION add_return_records

issued_id = IS135
ISBN = WHERE isbn = '978-0-307-58837-1'

SELECT * FROM books
WHERE isbn = '978-0-307-58837-1';

SELECT * FROM issued_status
WHERE issued_book_isbn = '978-0-307-58837-1';

SELECT * FROM return_status
WHERE issued_id = 'IS135';

-- calling function 
CALL add_return_records('RS138', 'IS135');

-- calling function 
CALL add_return_records('RS148', 'IS140');


---Branch Performance Report
---Create a query that generates a performance report for each branch, showing the number of books issued, 
---number of books returned, and the total revenue generated from book rentals.

SELECT * FROM members;
SELECT * FROM employees;
SELECT * FROM books;

SELECT * FROM return_status;

SELECT * FROM branch
SELECT * FROM issued_status;

CREATE TABLE branch_report
AS
SELECT 
     b.branch_id,
	 b.manager_id,
	 COUNT(ist.issued_id) AS number_of_books_issued,
	 COUNT(rs.return_id) AS number_of_books_returned,
	 SUM(bk.rental_price) AS total_revenue

FROM issued_status AS ist
JOIN
employees as e
ON e.emp_id = ist.issued_emp_id
JOIN 
branch AS b
ON e.branch_id = b.branch_id 
LEFT JOIN 
return_status AS rs
ON rs.issued_id = ist.issued_id
JOIN
books AS bk
ON ist.issued_book_isbn = bk.isbn 
GROUP BY 1,2

SELECT * FROM branch_report;

---CTAS: Create a Table of Active Members
---Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book in the last 24 months.
 CREATE TABLE active_members
 AS
  SELECT * FROM members
  WHERE member_id IN (SELECT 
                        DISTINCT issued_member_id   
                    FROM issued_status
                    WHERE 
                        issued_date >= CURRENT_DATE - INTERVAL '24 month')

SELECT * FROM active_members;


---Find Employees with the Most Book Issues Processed
---Write a query to find the top 3 employees who have processed the most book issues.
---Display the employee name, number of books processed, and their branch.
SELECT 
    e.emp_name,
	b.*,
	COUNT(ist.issued_id) no_of_books_processed
FROM issued_status AS ist
JOIN 
employees AS e
ON e.emp_id = ist.issued_emp_id
JOIN 
branch AS b
ON e.branch_id = b.branch_id
GROUP BY 1,2


--- Stored Procedure
/*Create a stored procedure to manage the status of books in a library system. Description: 
Write a stored procedure that updates the status of a book in the library based on its issuance. 
The procedure should function as follows: The stored procedure should take the book_id as an input parameter. 
The procedure should first check if the book is available (status = 'yes'). 
If the book is available, it should be issued, and the status in the books table should be updated to 'no'. 
If the book is not available (status = 'no'), the procedure should return an error message indicating that the book is currently not available.
*/



CREATE OR REPLACE PROCEDURE issue_book(p_issued_id VARCHAR(10), p_issued_member_id VARCHAR(30), p_issued_book_isbn VARCHAR(30), p_issued_emp_id VARCHAR(10))
LANGUAGE plpgsql
AS $$

DECLARE
-- all the variabable
    v_status VARCHAR(10);

BEGIN
-- all the code
    -- checking if book is available 'yes'
    SELECT 
        status 
        INTO
        v_status
    FROM books
    WHERE isbn = p_issued_book_isbn;

    IF v_status = 'yes' THEN

        INSERT INTO issued_status(issued_id, issued_member_id, issued_date, issued_book_isbn, issued_emp_id)
        VALUES
        (p_issued_id, p_issued_member_id, CURRENT_DATE, p_issued_book_isbn, p_issued_emp_id);

        UPDATE books
            SET status = 'no'
        WHERE isbn = p_issued_book_isbn;

        RAISE NOTICE 'Book records added successfully for book isbn : %', p_issued_book_isbn;


    ELSE
        RAISE NOTICE 'Sorry to inform you the book you have requested is unavailable book_isbn: %', p_issued_book_isbn;
    END IF;
END;
$$

-- Testing The function
SELECT * FROM books;
-- "978-0-553-29698-2" -- yes
-- "978-0-375-41398-8" -- no
SELECT * FROM issued_status;

CALL issue_book('IS155', 'C108', '978-0-553-29698-2', 'E104');
CALL issue_book('IS156', 'C108', '978-0-375-41398-8', 'E104');

SELECT * FROM books
WHERE isbn = '978-0-375-41398-8'
