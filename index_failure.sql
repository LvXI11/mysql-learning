USE practice;

SHOW INDEX FROM big_emp;
-- ① 缺最左前缀：salary 是联合索引第 2 列，单查它
EXPLAIN SELECT * FROM big_emp WHERE salary = 8000;

-- ② 对索引列用函数
EXPLAIN SELECT * FROM big_emp WHERE LEFT(name, 5) = 'emp12';

-- ③ 隐式类型转换（name 是 VARCHAR，传数字）
EXPLAIN SELECT * FROM big_emp WHERE name = 12345;

-- ④ OR 连了没有索引的列（salary 单独没索引）
EXPLAIN SELECT * FROM big_emp WHERE name = 'emp5' OR salary = 8000;

-- ⑤ 优化器觉得不划算：范围覆盖全表
EXPLAIN SELECT * FROM big_emp WHERE dept_id > 0;

-- ⑥ 对照：前缀匹配（不写函数）
EXPLAIN SELECT * FROM big_emp WHERE name LIKE 'emp12%';

-- ⑦ 对照：传字符串（不触发转换）
EXPLAIN SELECT * FROM big_emp WHERE name = 'emp12345';