-- Advance SQL 
-- Identify members with overdue books. Write a query to identify members who have overdue books. Eg: a 30 day return period.
SELECT 
	iss.issued_member_id,
	m.member_name,
	bk.book_title,
	iss.issued_date, -- return_date
	CURRENT_DATE - iss.issued_date as overdues_days
FROM issued_status as iss
JOIN
members as m
	ON m.member_id= iss.issued_member_id
JOIN
books as bk
ON bk.isbn = iss.issued_book_isbn
LEFT JOIN
return_status as rs
ON rs.issued_id = iss.issued_id
WHERE
	rs.return_date IS NULL
	AND
	(CURRENT_DATE - iss.issued_date) > 30
ORDER BY 1;


-- Update book status on return
-- Write a query to update the status of books in the book table 
-- to "Yes" when they are returned.
CREATE OR REPLACE PROCEDURE add_return_records(
	p_return_id VARCHAR(10), 
	p_issued_id VARCHAR(10), 
	p_book_quality VARCHAR(10)
)
LANGUAGE plpgsql
AS $$

DECLARE
	v_isbn VARCHAR(50);
	v_book_name VARCHAR(80);
BEGIN
	--insert into returns based on users input
	INSERT INTO return_status(
		return_id, 
		issued_id, 
		return_date, 
		book_quality
	)
	VALUES
	(
		p_return_id, 
		p_issued_id, 
		CURRENT_DATE, 
		p_book_quality
	);
-- Get book details
	SELECT
		issued_book_isbn,
		issued_book_name
	INTO
		v_isbn,
		v_book_name
	FROM issued_status
	WHERE issued_id = p_issued_id;

-- Update book status
	UPDATE books
	SET status = 'yes'
	WHERE isbn = v_isbn;

--success message
	RAISE NOTICE 'Thank you for returning the book: %', v_book_name;
END;
$$;

-- Testing add_return_records function
--issued_id = 'IS135'
--ISBN = WHERE isbn = '978-0-307-58837-1'


SELECT * FROM books
WHERE isbn = '978-0-307-58837-1';

SELECT * FROM issued_status
WHERE issued_book_isbn = '978-0-307-58837-1';

SELECT * FROM return_status
WHERE issued_id = 'IS135';

-- calling function 
CALL add_return_records('RS138', 'IS135', 'Good');

-- calling function 
CALL add_return_records('RS148', 'IS140', 'Good');


-- Branch Performance Report
-- Create a query that create a performance of each branch, with the number of books issued. The number of books returned, and the total revenue generated from book rentals.
CREATE TABLE branch_reports
AS
SELECT 
	b.branch_id,
	b.manager_id,
	COUNT(iss.issued_id) as number_book_issued,
	COUNT(rs.return_id) as number_of_book_return,
	SUM(bk.rental_price) as total_revenue
FROM issued_status as iss
JOIN
employees as e
ON e.emp_id = iss.issued_emp_id
JOIN
branch as b
ON e.branch_id = b.branch_id
LEFT JOIN
return_status as rs
ON rs.issued_id = iss.issued_id
JOIN
books as bk
ON iss.issued_book_isbn = bk.isbn
GROUP BY 1, 2;

SELECT * FROM branch_reports;

-- 

