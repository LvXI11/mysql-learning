CREATE ROLE IF NOT EXISTS 'role_reader'@'localhost';
GRANT SELECT ON myemployees.* TO 'role_reader'@'localhost';

SELECT *
FROM mysql.USER;
GRANT 'role_reader'@'localhost' TO 'dcl_a'@'localhost';
SET DEFAULT ROLE 'role_reader'@'localhost' TO 'dcl_a'@'localhost';
SELECT *
FROM mysql.role_edges;
SHOW GRANTS FOR 'dcl_a'@'localhost';


-- ① 先把角色收掉，回到零权限
REVOKE 'role_reader'@'localhost' FROM 'dcl_a'@'localhost';
SHOW GRANTS FOR 'dcl_a'@'localhost';

-- ② 表级：只给 employees 表的查询权
GRANT SELECT ON myemployees.employees TO 'dcl_a'@'localhost';

-- ③ 列级：只给 3 列
REVOKE SELECT ON myemployees.employees FROM 'dcl_a'@'localhost';
GRANT SELECT(employee_id, first_name, salary) ON myemployees.employees TO 'dcl_a'@'localhost';
SHOW GRANTS FOR 'dcl_a'@'localhost';