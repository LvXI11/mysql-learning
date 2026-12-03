-- 学习索引

USE practice;

SHOW tables;

-- 方式① 建表时建索引
CREATE TABLE IF NOT EXISTS idx_demo (
id INT PRIMARY KEY AUTO_INCREMENT,
a INT,
b INT,
c VARCHAR(20),
INDEX idx_a (a),
UNIQUE KEY uk_b(b)
);


-- 方式② ALTER 补索引
ALTER TABLE idx_demo ADD INDEX idx_ab (a, b);

-- 方式③ CREATE INDEX
CREATE INDEX index_c ON idx_demo (c);

SHOW INDEX FROM idx_demo;



-- 降序索引（看 Collation 列：D = 降序，A = 升序）
CREATE INDEX idx_a_desc ON idx_demo (a DESC);


-- 隐藏索引（看 Visible 列：NO）
ALTER TABLE idx_demo ALTER INDEX index_c INVISIBLE;


-- 恢复
ALTER TABLE idx_demo ALTER INDEX index_c visible;

-- 删除（两种写法）
DROP INDEX index_c ON idx_demo;
ALTER TABLE idx_demo DROP INDEX idx_ab;
SHOW INDEX FROM idx_demo;