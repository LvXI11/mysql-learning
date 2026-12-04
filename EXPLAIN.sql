#EXPLAIN 实操



-- 第 1 步：造 10 万行表
USE practice;

CREATE TABLE big_emp (
id		INT PRIMARY KEY AUTO_INCREMENT,
name	VARCHAR(20),
dept_id	INT,
salary  DECIMAL(10, 2),
hire_date date 
) ENGINE = InnoDB;

SET SESSION cte_max_recursion_depth = 200000;

INSERT INTO big_emp (name, dept_id, salary, hire_date)
WITH RECURSIVE seq(n) AS (
SELECT 1
UNION ALL
SELECT n + 1 FROM seq WHERE n < 100000
)
SELECT CONCAT('emp', n), n % 20, 5000 + (n % 5000), DATE_ADD('2020-01-01', INTERVAL (n % 1500) DAY)
FROM seq;

SELECT count(*) AS 总行数 FROM big_emp ;


-- 第 2 步：建两个索引
CREATE INDEX idx_name ON big_emp (name);
CREATE INDEX idx_dept_salary ON big_emp (dept_id, salary);

-- 第 3 步：跑 6 条 EXPLAIN（一条一条跑，肉眼看差异

-- ① 等值 + 索引列
EXPLAIN SELECT * FROM big_emp WHERE name LIKE 'emp77777';#1ms

-- ② 前缀匹配（LIKE 'xxx%'）
EXPLAIN SELECT * FROM big_emp WHERE name LIKE 'emp777%';#2ms

-- ③ 前导模糊（LIKE '%xxx'）
EXPLAIN SELECT * FROM big_emp WHERE name LIKE '%7777';#1ms

-- ④ 对索引列用函数
EXPLAIN SELECT * FROM big_emp WHERE left(name, 7) = 'emp7777';#0ms

-- ⑤ 只查索引列（覆盖索引）
EXPLAIN SELECT name FROM big_emp WHERE name = 'emp77777';#1ms

-- ⑥ 隐式类型转换（name 是 VARCHAR，却传数字
EXPLAIN SELECT * FROM big_emp WHERE name = 77777;#1ms
