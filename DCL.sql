SELECT *
FROM mysql.USER;

SELECT USER, host, plugin
FROM mysql.USER WHERE USER = 'dcl_a';

Grants FOR 'dcl_a'@'%'
GRANT USAGE ON *.* TO `dcl_a`@'%';

SHOW GRANTS FOR 'dcl_a'@'localhost';
SHOW GRANTS FOR 'dcl_a'@'%';

#Q1 · 一条语句建 3 个用户 u1@localhost、u2@%、u3@192.168.1.%，密码统一 'qwer'
CREATE USER 'u1'@'localhost' IDENTIFIED BY 'qwer',
'u2'@'%' IDENTIFIED BY 'qwer',
'u3'@'192.168.1.%' IDENTIFIED BY 'qwer';

SELECT USER, host, plugin
FROM mysql.USER WHERE USER IN ('u1', 'u2', 'u3');

#Q2 · 改密码并验证 把 u1 密码改成 U1new123，然后在 PowerShell 里用新密码登录
ALTER USER 'u1'@'localhost' IDENTIFIED BY '1234';

#Q3 · 改名 把 u2@% 改成 u2new@%
RENAME USER 'u2'@'%' TO 'u2new'@'%';
SELECT USER, host
FROM mysql.USER
WHERE USER LIKE 'u2%';

#Q4 · 锁定账号 先锁 u1，再登录一次，然后解锁再登录
ALTER USER 'u1'@'localhost' ACCOUNT LOCK;
SELECT USER, host, account_locked
FROM mysql.user 
WHERE USER = 'u1';
ALTER USER 'u1'@'localhost' ACCOUNT UNLOCK;
#ERROR 3118 (HY000): Access denied for user 'u1'@'localhost'. Account is locked.


#Q5 . 删除用户 一条语句删掉 u1 和 u2new
DROP USER 'u1'@'localhost' , 'u2new'@'%';
SELECT user, host FROM mysql.user WHERE user IN ('u1','u2','u3');
SELECT user, host FROM mysql.user WHERE user IN ('u1','u2new');

#Q6 · 看账号状态
SHOW CREATE USER 'u3'@'192.168.1.%';