
CREATE DATABASE IF NOT EXISTS practice DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE practice;

DROP TABLE IF EXISTS sales;
CREATE TABLE sales (
  id        INT PRIMARY KEY AUTO_INCREMENT,
  emp_name  VARCHAR(20)   NOT NULL,          -- 销售员
  region    VARCHAR(10)   NULL,              -- 大区，故意允许 NULL
  product   VARCHAR(20)   NOT NULL,          -- 产品
  amount    DECIMAL(10,2) NOT NULL,          -- 金额
  sale_date DATE          NOT NULL,          -- 销售日期
  KEY idx_region_date (region, sale_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO sales (emp_name, region, product, amount, sale_date) VALUES
('张伟','华东','A',1200.00,'2026-01-15'),
('张伟','华东','B',1500.00,'2026-02-10'),
('张伟','华东','A', 900.00,'2026-03-05'),
('张伟','华东','C', 600.00,'2026-03-22'),
('李娜','华东','A', 800.00,'2026-01-20'),
('李娜','华东','B',1000.00,'2026-02-18'),
('李娜','华东','C',1000.00,'2026-03-12'),
('王强','华北','A',1000.00,'2026-01-08'),
('王强','华北','B', 700.00,'2026-02-25'),
('王强','华北','A',1000.00,'2026-03-28'),
('赵敏','华北','C',1500.00,'2026-01-30'),
('赵敏','华北','A',1500.00,'2026-02-14'),
('赵敏','华北','B',1200.00,'2026-03-09'),
('刘洋','华南','A', 600.00,'2026-01-11'),
('刘洋','华南','C', 900.00,'2026-02-22'),
('刘洋','华南','B',1100.00,'2026-03-17'),
('陈晨','华南','A', 300.00,'2026-01-19'),
('陈晨','华南','B', 500.00,'2026-02-06'),
('陈晨','华南','C', 700.00,'2026-03-30'),
('周涛',NULL  ,'A', 400.00,'2026-02-11');


SELECT *
FROM sales;

DESC sales;

SELECT COUNT(*) AS 总行数, COUNT(region) AS 有大区的行数, COUNT(DISTINCT emp_name) AS 人数
FROM sales;

-- ① GROUP BY：折叠成每组一行
SELECT region, SUM(amount) AS 大区总额, COUNT(*) AS 单数
FROM sales 
GROUP BY region;

-- ② OVER()：20 行全部保留，组内统计挂在每行旁边
SELECT id, emp_name, region, amount,
	   SUM(amount) OVER ()				AS 全表总额,
	   SUM(amount) OVER (PARTITION BY region) AS 全区总额,
	   COUNT(*) OVER (PARTITION BY region) AS 本区单数
FROM sales 
ORDER BY region, sale_date ;

-- ③ 加了 ORDER BY 就变成"累计"，注意这是默认行为
SELECT id, region, emp_name, sale_date, amount,
       SUM(amount) OVER (PARTITION BY region ORDER BY sale_date) AS 本区累计
FROM sales
ORDER BY region, sale_date;


SELECT emp_name, sale_date, amount,
       SUM(amount) OVER (PARTITION BY region ORDER BY sale_date)      AS 日期升序累计,
       SUM(amount) OVER (PARTITION BY region ORDER BY sale_date DESC) AS 日期降序累计,
       SUM(amount) OVER (PARTITION BY region ORDER BY amount DESC)    AS 金额降序累计
FROM sales
WHERE region = '华东'
ORDER BY sale_date;






-- ① 三兄弟对比
SELECT id, emp_name, region, amount,
	   ROW_NUMBER() OVER (ORDER BY amount DESC) AS rn,
	   RANK()		OVER (ORDER BY amount DESC) AS rk,
	   DENSE_RANK() OVER (ORDER BY amount DESC) AS drk
FROM sales
ORDER BY amount DESC, id;

-- ② 区内排名

SELECT id, region, emp_name, amount,
	   RANK() OVER (PARTITION BY region ORDER BY amount DESC) AS 区内排名
FROM sales 
ORDER BY region, 区内排名;

-- ③ 每个大区最高那一笔（RANK 版）

SELECT *
FROM (SELECT id, region, emp_name, amount,
			  RANK() OVER (PARTITION BY region ORDER BY amount DESC) AS rk
	  FROM sales) t
WHERE rk = 1
ORDER BY region;

-- ④ 换成 ROW_NUMBER 再来一次

SELECT *
FROM (SELECT id, region, emp_name, amount,
			  ROW_NUMBER() OVER (PARTITION BY region ORDER BY amount DESC) AS rk
	  FROM sales) t
WHERE rk = 1
ORDER BY region;



-- ① LAG / LEAD：每人按日期看上一笔、下一笔，算环比

SELECT emp_name, sale_date, amount,
		LAG(amount) OVER (PARTITION BY emp_name ORDER BY sale_date) AS 上一笔,
		LEAD(amount) OVER (PARTITION BY emp_name ORDER BY sale_date) AS 下一笔,
		amount - LAG(amount) OVER (PARTITION BY emp_name ORDER BY sale_date) AS 环比差
FROM sales 
ORDER BY emp_name, sale_date;

-- ② NTILE(3)：按金额把 20 笔分成 3 档（1 = 金额最高那档）

SELECT id, emp_name, amount, NTILE(3) OVER (ORDER BY amount DESC) AS 挡位
FROM sales 
ORDER BY 挡位, amount DESC;

-- ③ ROWS BETWEEN：累计 + 近 3 笔移动平均

SELECT sale_date, amount,
		SUM(amount) OVER (ORDER BY sale_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW ) AS 累计,
		ROUND(AVG(amount) OVER (ORDER BY sale_date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS 近3笔均
FROM sales 
ORDER BY sale_date;

-- ④ 占比（最实用的一招：不用子查询、不用 GROUP BY 再 JOIN 回去

SELECT id, region, amount,
		ROUND(amount / SUM(amount) OVER (PARTITION BY region) * 100, 2) AS 占本区比,
		ROUND(amount / SUM(amount) OVER () * 100, 2) AS 占全表比
FROM sales 
ORDER BY region, amount DESC;
