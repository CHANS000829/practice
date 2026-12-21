--Part 0-1 

CREATE TABLE public."제약회사_제품판매_데이터" (
    "SaleID"              VARCHAR(20)   PRIMARY KEY,
    "SaleDate"            DATE          NOT NULL,
    "ProductGroupID"      VARCHAR(10),
    "ProductGroupName"    VARCHAR(50),
    "ProductID"           VARCHAR(10),
    "ProductName"         VARCHAR(100),
    "DosageForm"          VARCHAR(20),
    "Indication"          VARCHAR(100),
    "StandardUnitPrice"   INTEGER,
    "SalesDeptID"         VARCHAR(10),
    "SalesDeptName"       VARCHAR(50),
    "SalesRegion"         VARCHAR(20),
    "ManagerName"         VARCHAR(20),
    "CustomerID"          VARCHAR(10),
    "CustomerName"        VARCHAR(100),
    "CustomerType"        VARCHAR(30),
    "CustomerRegion"      VARCHAR(20),
    "CreditGrade"         VARCHAR(5),
    "SalesType"           VARCHAR(20),
    "SalesChannel"        VARCHAR(20),
    "Quantity"            INTEGER,
    "UnitPrice"           INTEGER,
    "DiscountRate"        NUMERIC(4,2),
    "SaleAmount"          BIGINT,
    "PaymentMethod"       VARCHAR(20),
    "PaymentStatus"       VARCHAR(20)
);


COPY public."제약회사_제품판매_데이터"
FROM 'C:/pgdata/sales_data.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

SELECT * FROM public."제약회사_제품판매_데이터";

SELECT COUNT(*) FROM public."제약회사_제품판매_데이터";

--Part 0-2 

CREATE TABLE product_groups (
    product_group_id   VARCHAR(10) PRIMARY KEY,
    product_group_name VARCHAR(100) NOT NULL
);


CREATE TABLE products (
    product_id           VARCHAR(10) PRIMARY KEY,
    product_group_id     VARCHAR(10) NOT NULL,
    product_name         VARCHAR(150) NOT NULL,
    dosage_form          VARCHAR(50),
    indication           VARCHAR(150),
    standard_unit_price  INTEGER,

    CONSTRAINT fk_products_group
        FOREIGN KEY (product_group_id)
        REFERENCES product_groups(product_group_id)
);

CREATE TABLE sales_departments (
    sales_dept_id   VARCHAR(10) PRIMARY KEY,
    sales_dept_name VARCHAR(100) NOT NULL,
    sales_region    VARCHAR(50),
    manager_name    VARCHAR(50)
);

CREATE TABLE customers (
    customer_id     VARCHAR(10) PRIMARY KEY,
    customer_name   VARCHAR(150) NOT NULL,
    customer_type   VARCHAR(50),
    customer_region VARCHAR(50),
    credit_grade    VARCHAR(5)
);


CREATE TABLE sales (
    sale_id          VARCHAR(20) PRIMARY KEY,
    sale_date        DATE NOT NULL,
    product_id       VARCHAR(10) NOT NULL,
    sales_dept_id    VARCHAR(10) NOT NULL,
    customer_id      VARCHAR(10) NOT NULL,
    sales_type       VARCHAR(50) NOT NULL,
    sales_channel    VARCHAR(50),
    quantity         INTEGER,
    unit_price       INTEGER,
    discount_rate    NUMERIC(6, 4),
    sale_amount      INTEGER,
    payment_method   VARCHAR(50),
    payment_status   VARCHAR(50),

    CONSTRAINT fk_sales_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id),

    CONSTRAINT fk_sales_department
        FOREIGN KEY (sales_dept_id)
        REFERENCES sales_departments(sales_dept_id),

    CONSTRAINT fk_sales_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);

-- 제품군 

INSERT INTO product_groups (
    product_group_id,
    product_group_name
)
SELECT DISTINCT ON (BTRIM("ProductGroupID"::text))
    BTRIM("ProductGroupID"::text),
    BTRIM("ProductGroupName"::text)
FROM public."제약회사_제품판매_데이터"
WHERE NULLIF(BTRIM("ProductGroupID"::text), '') IS NOT NULL
ORDER BY
    BTRIM("ProductGroupID"::text),
    BTRIM("ProductGroupName"::text);



-- 제품
INSERT INTO products (
    product_id,
    product_group_id,
    product_name,
    dosage_form,
    indication,
    standard_unit_price
)
SELECT DISTINCT ON (BTRIM("ProductID"::text))
    BTRIM("ProductID"::text),
    BTRIM("ProductGroupID"::text),
    BTRIM("ProductName"::text),
    NULLIF(BTRIM("DosageForm"::text), ''),
    NULLIF(BTRIM("Indication"::text), ''),
    NULLIF(BTRIM("StandardUnitPrice"::text), '')::INTEGER
FROM public."제약회사_제품판매_데이터"
WHERE NULLIF(BTRIM("ProductID"::text), '') IS NOT NULL
ORDER BY
    BTRIM("ProductID"::text),
    BTRIM("ProductName"::text);




--영업 부서 
INSERT INTO sales_departments (
    sales_dept_id,
    sales_dept_name,
    sales_region,
    manager_name
)
SELECT DISTINCT ON (BTRIM("SalesDeptID"::text))
    BTRIM("SalesDeptID"::text),
    BTRIM("SalesDeptName"::text),
    NULLIF(BTRIM("SalesRegion"::text), ''),
    NULLIF(BTRIM("ManagerName"::text), '')
FROM public."제약회사_제품판매_데이터"
WHERE NULLIF(BTRIM("SalesDeptID"::text), '') IS NOT NULL
ORDER BY
    BTRIM("SalesDeptID"::text),
    BTRIM("SalesDeptName"::text);




-- 거래처 
INSERT INTO customers (
    customer_id,
    customer_name,
    customer_type,
    customer_region,
    credit_grade
)
SELECT DISTINCT ON (BTRIM("CustomerID"::text))
    BTRIM("CustomerID"::text),
    BTRIM("CustomerName"::text),
    NULLIF(BTRIM("CustomerType"::text), ''),
    NULLIF(BTRIM("CustomerRegion"::text), ''),
    NULLIF(BTRIM("CreditGrade"::text), '')
FROM public."제약회사_제품판매_데이터"
WHERE NULLIF(BTRIM("CustomerID"::text), '') IS NOT NULL
ORDER BY
    BTRIM("CustomerID"::text),
    BTRIM("CustomerName"::text);




-- 판매
INSERT INTO sales (
    sale_id,
    sale_date,
    product_id,
    sales_dept_id,
    customer_id,
    sales_type,
    sales_channel,
    quantity,
    unit_price,
    discount_rate,
    sale_amount,
    payment_method,
    payment_status
)
SELECT
    BTRIM("SaleID"::text),
    NULLIF(BTRIM("SaleDate"::text), '')::DATE,
    BTRIM("ProductID"::text),
    BTRIM("SalesDeptID"::text),
    BTRIM("CustomerID"::text),
    BTRIM("SalesType"::text),
    NULLIF(BTRIM("SalesChannel"::text), ''),
    NULLIF(BTRIM("Quantity"::text), '')::INTEGER,
    NULLIF(BTRIM("UnitPrice"::text), '')::INTEGER,
    NULLIF(BTRIM("DiscountRate"::text), '')::NUMERIC(6, 4),
    NULLIF(BTRIM("SaleAmount"::text), '')::INTEGER,
    NULLIF(BTRIM("PaymentMethod"::text), ''),
    NULLIF(BTRIM("PaymentStatus"::text), '')
FROM public."제약회사_제품판매_데이터"
WHERE NULLIF(BTRIM("SaleID"::text), '') IS NOT NULL;



-- Part 0-3 

SELECT * FROM product_groups;
SELECT * FROM products;
SELECT * FROM sales_departments;
SELECT * FROM customers;
SELECT * FROM sales;




--Part 0-4 준비 결과 확인 

SELECT '원본_제약회사_제품판매_데이터' AS table_name, COUNT(*) AS row_count 
FROM public."제약회사_제품판매_데이터" 

UNION ALL 

SELECT 'product_groups', COUNT(*) 
FROM product_groups 

UNION ALL 

SELECT 'products', COUNT(*) 
FROM products 

UNION ALL 

SELECT 'sales_departments', COUNT(*) 
FROM sales_departments 

UNION ALL 

SELECT 'customers', COUNT(*) 
FROM customers 

UNION ALL 

SELECT 'sales', COUNT(*) 
FROM sales 

ORDER BY table_name;


-- Part 1-1 

SELECT sale_id, sale_date, product_id, sales_dept_id, customer_id, sales_type, sale_amount, payment_status 
FROM sales
WHERE sale_date >= '2025-04-01' AND sale_date < '2025-07-01' AND sales_type <> '반품' AND sale_amount >= 500000 
ORDER BY sale_amount DESC, sale_date DESC;


-- Part 1-2 

SELECT sale_id, sale_date, product_id, sales_dept_id, customer_id, sales_type, sale_amount, payment_status 
FROM sales
WHERE sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품' AND sale_amount >= 500000 
ORDER BY sale_amount DESC, sale_date DESC;


-- Part 2-1 

SELECT s.product_id, p.product_name, COUNT(sale_id) AS transaction_count, SUM(quantity) AS total_quantity, SUM(sale_amount) AS total_sales_amount, ROUND(AVG(sale_amount),2) as avg_sales_amount
FROM sales s
JOIN products p 
ON s.product_id = p.product_id 
WHERE sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품' 
GROUP BY s.product_id, p.product_id
ORDER BY total_sales_amount DESC;	


-- Part 2-2 

SELECT s.sales_dept_id, sales_dept_name, sales_region, COUNT(sale_id) AS transaction_count, SUM(quantity) AS total_quantity, SUM(sale_amount) AS total_sales_amount, ROUND(AVG(sale_amount),2) AS avg_sales_amount
FROM sales s 
JOIN sales_departments d 
ON s.sales_dept_id = d.sales_dept_id
WHERE sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품'
GROUP BY s.sales_dept_id, d.sales_dept_id, sales_dept_name, sales_region
ORDER BY total_sales_amount DESC;


-- Part 2-3 

-- 총판매금액이 가장 높은 제품은 '리피다운정 20mg'으로 가장 높은 거래건수인 9건과 가장 높은 판매수량인 656개가 판매되었다.
-- 가장 높은 실적을 거둔 호남영업팀의 거래건수는 26건 총판매금액은 3천449만967원이다. 평균 판매금액은 이에따라 132만6575원이며 가장 낮은 실적을 거둔 강원영업팀의 거래횟수는 16건, 총판매금액은 989만 5165원이다. 평균 판매금액은 61만 8447원이다.
-- 이를 통해 호남영업팀과 강원영업팀의 총판매금액 차이는 2천 459만 5802원이 나며 평균 판매금액 역시 70만8128원이 난다. 거래횟수는 10번이 차이나지만 평균 판매금액에서 차이나는 것을 보아 호남영업팀이 단순히 거래량이 많아 실적을 올린 것은 아니라고 할 수 있다.


-- Part 2-4 

-- HAVING에서 SELECT에서 붙인 별칭을 사용하지 못한다. 별칭은 SELECT 결과가 만들어진 뒤에 붙는 이름인데, HAVING은 그보다 먼저 실행되기 때문

SELECT s.sales_dept_id, sales_dept_name, sales_region, COUNT(sale_id) AS transaction_count, SUM(quantity) AS total_quantity, SUM(sale_amount) AS total_sales_amount, ROUND(AVG(sale_amount),2) AS avg_sales_amount
FROM sales s 
JOIN sales_departments d 
ON s.sales_dept_id = d.sales_dept_id
WHERE sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품'
GROUP BY s.sales_dept_id, d.sales_dept_id, sales_dept_name, sales_region
HAVING SUM(sale_amount) >= 30000000
ORDER BY total_sales_amount DESC;


-- Part 3-1

SELECT sale_id, sale_date, product_name, customer_name, customer_type, customer_region, sales_type, quantity, sale_amount, payment_status
FROM sales s 
JOIN products p 
ON s.product_id = p.product_id 
JOIN customers c
ON s.customer_id = c.customer_id
WHERE sale_amount > (SELECT AVG(sale_amount) FROM sales WHERE sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품' ) AND sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품'
ORDER BY sale_amount DESC, sale_date DESC;


-- Part 3-2 

SELECT sale_id, sale_date, product_name, customer_name, customer_type, customer_region, sales_type, quantity, sale_amount, payment_status, (SELECT ROUND(AVG(sale_amount),2) FROM sales WHERE sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품') AS avg_sale_amount, ROUND(sale_amount - (SELECT ROUND(AVG(sale_amount),2) FROM sales WHERE sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품'),2) AS difference_from_avg
FROM sales s 
JOIN products p 
ON s.product_id = p.product_id 
JOIN customers c
ON s.customer_id = c.customer_id
WHERE sale_amount > (SELECT AVG(sale_amount) FROM sales WHERE sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품' ) AND sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품'
ORDER BY sale_amount DESC, sale_date DESC;


-- Part 4-1 

CREATE VIEW base_sales AS 
SELECT sale_id, sale_date, s.product_id, product_name, product_group_name, s.sales_dept_id, sales_dept_name, customer_name, customer_type, customer_region, sales_type, quantity, sale_amount, payment_status
FROM sales s 
JOIN products p
ON s.product_id = p.product_id 
JOIN product_groups g 
ON p.product_group_id = g.product_group_id 
JOIN customers c
ON s.customer_id = c.customer_id 
JOIN sales_departments d 
ON d.sales_dept_id = s.sales_dept_id 
WHERE sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품';

SELECT *
FROM base_sales
ORDER BY sale_date ASC , sale_id ASC;

-- 결합 전 거래 건수: 140
SELECT COUNT(*) FROM sales WHERE sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품';

-- 결합 후 거래 건수: 140 
SELECT COUNT(*) FROM base_sales;

-- 중복 거래 여부: 고유 sale_id 개수는 140개 base_sales의 전체 행수는 140개 
SELECT COUNT(*) FROM base_sales;
SELECT COUNT(DISTINCT sale_id) FROM base_sales;

-- NULL 여부 : 없음 
SELECT product_name, product_group_name, customer_name, sales_dept_name, sale_amount
FROM base_sales
WHERE product_name IS NULL OR product_group_name IS NULL OR customer_name IS NULL OR sales_dept_name IS NULL OR sale_amount IS NULL;

-- 판매금액 일치 여부 : 일치한다. 

SELECT SUM(sale_amount)
FROM sales
WHERE sale_date BETWEEN '2025-04-01' AND '2025-06-30' AND sales_type <> '반품';

SELECT SUM(sale_amount)
FROM base_sales;

--1. PK(기본키)는 한 행을 유일하게 구분하는 열이며 FK(외래키)는 다른 테이블의 PK를 가리키는 열이다. products 테이블 같은 경우 PK인 product_id로 JOIN을, product_groups는 (역시 PK인) product_group_id로 JOIN을, customers테이블은 PK인 customer_id로, sales_departments 역시도 PK인 sales_dept_id로 JOIN을 하였다. 이렇게 FK가 PK를 가리키니까 한 거래에 한 행만 남는다. 
--2. INNER JOIN은 양쪽에 짝이 있는 행만 남긴다. 그에 반면 LEFT JOIN은 오른쪽 테이블에서 가져오는 열이 NULL이 된다. 이번 분석 데이터에서 짝이 없는 거래가 0건이므로 INNER JOIN으로도 빠지는 거래가 없었고, 분석에 필요한 정보가 모두 있는 거래만 집계하기 위해 INNER JOIN을 사용했다 
--3. 반품은 판매를 되돌리는 거래라서 보통 수량과 금액이 음수로 들어간다. 또한 반품을 포함했을 때 값이 총 판매에서 순 판매로 바뀐다. 실적 분석은 판매 활동의 규모를 보는 목적이기에, 반품이 섞이면 판매 성과와 반품 문제가 한 숫자에 뭉쳐서 판단이 어려워진다. 
--4. 결합 전과 결합 후 거래 건수는 둘 다 140으로 같다. 이는 JOIN에서 행이 빠지지 않았다는 뜻이다. 고유 sale_id 개수와 전체 행 수 역시 둘 다 140으로 같으며 이는 중복이 없다는 것으로 볼 수 있다. NULL건수는 0이었으므로 매칭되지 않은 열은 없었다. 같은 필터에서 결합 전 판매금액 합계는 164,379,915이고, 결합 후 합계도 164,379,915로 같다. 따라서 JOIN 과정에서 금액이 바뀌거나 빠진 거래는 없다


-- Part 5-1 

SELECT sale_id, sale_date, sales_dept_name, product_name, sale_amount, ROUND(AVG(sale_amount) OVER (PARTITION BY sales_dept_id),2) AS dept_avg_sales , SUM(sale_amount) OVER (PARTITION BY sales_dept_id) AS dept_total_sales, ROUND(sale_amount - AVG(sale_amount) OVER (PARTITION BY sales_dept_id),2) AS sales_diff, ROUND((sale_amount::NUMERIC * 100 / SUM(sale_amount) OVER (PARTITION BY sales_dept_id)),2) AS sales_ratio, 
CASE WHEN sale_amount - AVG(sale_amount) OVER (PARTITION BY sales_dept_id) > 0 THEN '평균 초과'
WHEN sale_amount - AVG(sale_amount) OVER (PARTITION BY sales_dept_id) = 0 THEN '평균 동일'
ELSE '평균 미만' END AS sales_level
FROM base_sales
ORDER BY sales_dept_id ASC, sale_amount DESC, sale_id ASC;

-- 위 쿼리의 결과 행수는 140행이며 이는 base_sales의 행 수와 동일하다 


SELECT sale_id, sale_date, sales_dept_name, product_name, sale_amount, ROUND(AVG(sale_amount) OVER (PARTITION BY sales_dept_id),2) AS dept_avg_sales , SUM(sale_amount) OVER (PARTITION BY sales_dept_id) AS dept_total_sales, ROUND(sale_amount - AVG(sale_amount) OVER (PARTITION BY sales_dept_id),2) AS sales_diff, ROUND((sale_amount::NUMERIC * 100 / SUM(sale_amount) OVER (PARTITION BY sales_dept_id)),2) AS sales_ratio, 
CASE WHEN sale_amount - AVG(sale_amount) OVER (PARTITION BY sales_dept_id) > 0 THEN '평균 초과'
WHEN sale_amount - AVG(sale_amount) OVER (PARTITION BY sales_dept_id) = 0 THEN '평균 동일'
ELSE '평균 미만' END AS sales_level
FROM base_sales
ORDER BY dept_total_sales DESC;


-- 평균 거래 판매금액이 가장 높은 영업부서는 충청영업팀으로 평균 판매금액은 1,560,650.13이다. 이에 반해 가장 낮은 영업부서는 강원영업팀으로 평균 판매금액은 618,447.81이다. 
-- 수도권 병원 2팀의 판매 비중이 가장 높은 거래는 프로바이오캡슐이며 해당 상품의 거래는 19.98%를 차지한다, 즉 약 20%이다. 다른 부서들과 비교했을 때(예: 수도권병원1팀의 가스트론캡슐은 5.1% 차지한다.) 이는 현저히 높은 비중이며, 이렇게 비중이 높은 상황에서 원자재의 가격의 상승이나, 내수가 위축되는 상황이 발생할 경우 수도권병원2팀의 실적이 크게 휘청일 수 있다. 
-- 평균 거래 판매금액이 가장 높은 영업부서는 충청영업팀으로 평균금액은 1,560,650.13원이다. 전체 판매금액은 호남영업팀이 가장 높고, 그 금액은 34,490,967원이다. 이는 호남영업팀은 높은 거래건수와 건당금액이 적은 것이 함께 작용했음을 뜻하고 그에 비해 충청영업팀은 비교적 높은 건당 금액으로 평균이 비교적 높다. 
-- 평균 거래 판매금액이라는 지표는 거래건수에 크게 흔들리고, 또한 전체 판매금액에는 원가와 비용이 들어가 있지 않아 그 부서의 진짜 영업이익율을 알 수 없다.


-- Part 6-1 

WITH temp_table AS (
SELECT sales_dept_id, sales_dept_name, product_id, product_name,SUM(sale_amount) AS product_sales, DENSE_RANK() OVER (PARTITION BY sales_dept_id ORDER BY SUM(sale_amount) DESC) AS product_rank, ROUND(SUM(sale_amount::NUMERIC)*100/SUM(SUM(sale_amount)) OVER (PARTITION BY sales_dept_id),2) AS product_sales_ratio
FROM base_sales 
GROUP BY product_id, sales_dept_id, sales_dept_name, product_name
ORDER BY sales_dept_id ASC, product_rank ASC, product_id ASC
)
SELECT * 
FROM temp_table 
WHERE product_rank <= 3;


-- (수도권병원1팀 - 인펙트주) , (수도권병원2팀 - 프로바이오캡슐), (영남영업팀 - 글루코밸런스정), (호남영업팀 - 인펙트주), (충청영업팀 - 인펙트주), (강원영업팀 - 리피다운정 20mg), (온라인사업팀 - 리피다운정 20mg)
-- 리피다운정 20mg은 4개의 부서에서 등장한다. 강원과 온라인사업팀에서 1위, 영남에서 2위, 호남에서 3위이다. 인펙트주는 3개 부서에서 1위이다. 수도권병원1팀, 호남, 충청팀에서 1위를 달성했다. 
-- 1위 행의 product_sales_ratio중 가장 큰 값은 온라인사업팀의 리피다운정 20mg이며 28.08%이다. 집중도가 높을 경우 해당 제품이 흔들리면 부서 실적 전체가 크게 흔들릴 수 있다. 당장 제품이 잘 팔리는 동안 실적이 안정적으로 보일 수 있으나 이 기간동안 과도하게 집중된 집중도를 다른 곳에 분산시키면 특정 제품의 변동이 부서 실적에 주는 충격이 줄어들 수 있기에 좋은 판단이라고 생각된다.  
-- 판매금액이 높다고 수익성이 높은 제품이라고 할 수 없다, 왜냐하면 판매금액은 매출이라서 이익을 말해주지 않기 때문이다. 따라서 원가나 비용 정보가 표에 추가로 필요하다. 




