USE library_lab;
SET @id = 1;
SET @title = NULL, @price = NULL, @stock = NULL;
SELECT title, price, stock INTO @title, @price, @stock FROM books WHERE book_id = @id;
SELECT @id AS book_id, @title AS title, @price AS price, @stock AS stock;


DELIMITER //
CREATE PROCEDURE e12_book(IN p_id INT)
BEGIN
  DECLARE v_title VARCHAR(120);
  DECLARE v_price DECIMAL(8,2);
  DECLARE v_stock INT;
  DECLARE v_found BOOLEAN DEFAULT TRUE;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = FALSE;
  SELECT title, price, stock INTO v_title, v_price, v_stock FROM books WHERE book_id = p_id;
  IF v_found THEN
    SELECT p_id AS book_id, v_title AS title, v_price AS price, v_stock AS stock;
  ELSE
    SELECT p_id AS book_id, 'Book not found' AS message;
  END IF;
END //
DELIMITER ;

CALL e12_book(1);
CALL e12_book(999);

DELIMITER //
CREATE PROCEDURE e12_totals()
BEGIN
  DECLARE done BOOLEAN DEFAULT FALSE;
  DECLARE v_stock INT;
  DECLARE titles INT DEFAULT 0;
  DECLARE copies INT DEFAULT 0;
  DECLARE cur CURSOR FOR SELECT stock FROM books;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
  OPEN cur;
  read_books: LOOP
    FETCH cur INTO v_stock;
    IF done THEN LEAVE read_books; END IF;
    SET titles = titles + 1;
    SET copies = copies + v_stock;
  END LOOP;
  CLOSE cur;
  SELECT titles, copies;
END //
DELIMITER ;

CALL e12_totals();
SELECT COUNT(*) AS titles, SUM(stock) AS copies FROM books;


DELIMITER //
CREATE PROCEDURE e12_adjust(IN p_id INT, IN p_change INT)
BEGIN
  UPDATE books SET stock = stock + p_change WHERE book_id = p_id AND stock + p_change >= 0;
  SELECT ROW_COUNT() AS affected_rows;
END //
DELIMITER ;


START TRANSACTION;
CALL e12_adjust(1, 2);
CALL e12_adjust(1, -10);
SELECT book_id, stock FROM books WHERE book_id = 1;
ROLLBACK;
SELECT book_id, stock FROM books WHERE book_id = 1;


DELIMITER //
CREATE PROCEDURE e12_prices(IN p_limit DECIMAL(8,2))
BEGIN
  DECLARE done BOOLEAN DEFAULT FALSE;
  DECLARE v_price DECIMAL(8,2);
  DECLARE below_count INT DEFAULT 0;
  DECLARE at_or_above INT DEFAULT 0;
  DECLARE cur CURSOR FOR SELECT price FROM books;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
  OPEN cur;
  read_prices: LOOP
    FETCH cur INTO v_price;
    IF done THEN LEAVE read_prices; END IF;
    IF v_price < p_limit THEN SET below_count = below_count + 1;
    ELSEIF v_price >= p_limit THEN SET at_or_above = at_or_above + 1;
    END IF;
  END LOOP;
  CLOSE cur;
  SELECT p_limit AS threshold, below_count, at_or_above;
END //
DELIMITER ;


CALL e12_prices(50.00);

-- This is an additional comment for Experiment 12.