CREATE TABLE IF NOT EXISTS zh_houses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    owner_cid VARCHAR(50) DEFAULT NULL,
    group_name VARCHAR(50) DEFAULT NULL,
    coords VARCHAR(255),
    price INT,
    is_hideout BOOLEAN DEFAULT FALSE,
    last_login BIGINT DEFAULT 0
);