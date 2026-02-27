
CREATE TABLE Products (
    product_id INT IDENTITY PRIMARY KEY,
    product_name NVARCHAR(30),
    price DECIMAL(5, 2),
    stock INT DEFAULT 0,
    created_date DATE DEFAULT GETDATE()
);

INSERT INTO Products (product_name, price, stock)
VALUES ('Laptop', 999.99, 10),
       ('Mouse', 25.00, 100),
       ('Keyboard', 75.00, 50);

SELECT * FROM Products;


--@MehsulID və @YeniQiymet adlı iki dəyişən (DECLARE) təyin etsin.
DECLARE @MehsulID INT = 1;
DECLARE @YeniQiymet DECIMAL(5, 2) = 950.00;

--IF-ELSE vasitəsilə yoxlasın: Əgər yeni qiymət 0-dan kiçikdirsə, "Səhv qiymət" mesajı çıxarsın.
--Əks halda, UPDATE əməliyyatı icra etsin və OUTPUT INSERTED.* vasitəsilə dəyişmiş məlumatı ekrana çıxarsın.
IF @YeniQiymet < 0
    PRINT('Səhv Qiymət');
ELSE
BEGIN
    UPDATE Products
    SET price = @YeniQiymet
    OUTPUT INSERTED.*
    WHERE @MehsulID = product_id;
END


--CASE istifadə edərək məhsulun qiymətinə görə "Ucuz", "Orta", "Baha" kateqoriyasını göstərən bir SELECT sorğusu yazın.
SELECT product_id, product_name, price,
CASE WHEN price < 50 THEN 'Ucuz'
     WHEN price BETWEEN 50 AND 200 THEN 'Orta'
     ELSE 'Baha'
END AS 'Qiymet Kateqoriyasi'
FROM Products;


--WHILE dövrü yaradın:
--1-dən 20-yə qədər rəqəmləri çap etsin.
DECLARE @counter INT = 0;

WHILE (@counter < 20)
BEGIN
    SET @counter = @counter + 1;
    PRINT(@counter)
END


--IF vasitəsilə yoxlayın: Əgər rəqəm 5-dir fərqlidirsə CONTINUE etsin, rəqəm 15-ə çatanda BREAK ilə dövrü dayandırsın.
DECLARE @counter INT = 0;

WHILE (@counter < 20)
BEGIN
    SET @counter = @counter + 1;

    IF @counter = 5
        CONTINUE;

    PRINT(@counter)

    IF @counter = 15
        BREAK;
END


--GOTO komandasından istifadə edərək dövr bitdikdən sonra xüsusi bir PRINT 'Əməliyyat tamamlandı' blokuna keçid edin.
DECLARE @counter INT = 0;

WHILE (@counter < 20)
BEGIN
    SET @counter = @counter + 1;

    IF @counter = 5
        CONTINUE;

    PRINT(@counter)

    IF @counter = 15
        BREAK;
END

GOTO Msg;

Msg:
PRINT('Əməliyyat tamamlandı');


--View: vw_SifarisDetallari adlı bir View yaradın. Bu View Orders, Customers və Products cədvəllərini birləşdirərək müştəri adını və
--aldığı məhsulu göstərməlidir.
CREATE TABLE Customers (
    customer_id INT IDENTITY PRIMARY KEY,
    customer_name NVARCHAR(30),
    email NVARCHAR(30),
    created_date DATE DEFAULT GETDATE()
);

CREATE TABLE Orders (
    order_id INT IDENTITY PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT,
    order_date DATE DEFAULT GETDATE(),

    CONSTRAINT fk_customer
    FOREIGN KEY (customer_id)
    REFERENCES Customers(customer_id),

    CONSTRAINT fk_product
    FOREIGN KEY (product_id)
    REFERENCES Products(product_id)
);

INSERT INTO Customers (customer_name, email)
VALUES ('Ali Garahsli', 'aligarashli@mail.com'),
       ('Araz Mammadli', 'arazm.com');

INSERT INTO Orders (customer_id, product_id, quantity)
VALUES (1,1,1),
       (1,2,2),
       (2,3,1);

CREATE VIEW vw_SifarisDetallari AS
SELECT o.order_id, o.order_date, o.quantity,
       c.customer_id, c.customer_name,
       p.product_id, p.product_name, p.price
FROM Orders o
INNER JOIN Customers c
ON o.customer_id = c.customer_id
INNER JOIN Products p
ON p.product_id = o.product_id;


--SP: sp_MusteriSifarisi adlı bir Procedure yaradın. Parametr olaraq @MusteriID qəbul etsin və həmin müştərinin son 1 ayda etdiyi sifarisləri
--yuxarıdakı View-dan istifadə edərək geri qaytarsın.
CREATE PROCEDURE sp_MusteriSifarisi @MusteriID INT AS
BEGIN
SELECT * FROM vw_SifarisDetallari
WHERE customer_id = @MusteriID AND
      order_date >= DATEADD(MONTH, -1, GETDATE())
END;

EXEC sp_MusteriSifarisi @MusteriID = 1;

DROP PROCEDURE sp_MusteriSifarisi;