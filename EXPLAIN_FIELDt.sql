USE myemployees;

-- ① 两表连接：注意有几行、id 是不是相同
EXPLAIN
SELECT e.first_name, d.department_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id 
WHERE e.salary > 10000;

SHOW INDEX FROM employees;
SHOW INDEX FROM departments;
-- ② 派生表：注意 select_type 和 table 列的变化
EXPLAIN
SELECT *
FROM (SELECT department_id, avg(salary) AS avg_sal
	  FROM employees 
	  GROUP BY department_id) t
WHERE avg_sal > 8000;


#explain type

-- ① system：建一张只有 1 行的表
CREATE TABLE one_row (id int PRIMARY KEY);
INSERT INTO one_row VALUES (1);
EXPLAIN SELECT * FROM one_row;

-- ② const：主键等值
EXPLAIN SELECT * FROM employees WHERE employee_id = 100;

-- ③ eq_ref：JOIN 到主键
EXPLAIN SELECT e.first_name, d.department_name
FROM employees e JOIN departments d ON e.department_id = d.department_id ;
#被优化器优化了，用主键的那个表变成驱动表了

USE practice;
-- ④ ref：普通索引等值
EXPLAIN SELECT * FROM big_emp WHERE name = 'emp12345';

-- ⑤ range：索引范围
EXPLAIN SELECT * FROM big_emp WHERE name LIKE 'emp12%';

-- ⑥ index：扫整棵索引（只查索引列 + 按索引列排序
EXPLAIN SELECT name FROM big_emp ORDER BY name;

-- ⑦ ALL：没有可用索引
EXPLAIN SELECT * FROM big_emp WHERE salary = 8000;

-- ① rows 是估算：看它和真实行数差多少
EXPLAIN SELECT * FROM big_emp WHERE dept_id = 5 AND salary > 8000;
SELECT count(*) FROM big_emp WHERE dept_id = 5 AND salary > 8000;

-- ② filtered 很低是什么样：条件区分度差
EXPLAIN SELECT * FROM big_emp WHERE dept_id = 5 AND salary > 9000;


EXPLAIN SELECT * FROM big_emp WHERE dept_id = 5 AND name LIKE 'emp1%';

-- ① 索引 idx_name(name)，但按 salary 排序 → 排序列没索引 → filesort？
EXPLAIN SELECT name, salary FROM big_emp ORDER BY salary LIMIT 10;

-- ② 按索引列排序 → 应该没有 filesort
EXPLAIN SELECT name FROM big_emp ORDER BY name LIMIT 10;