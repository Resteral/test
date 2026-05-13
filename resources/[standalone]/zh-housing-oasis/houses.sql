CREATE TABLE IF NOT EXISTS zh_houses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    owner_cid VARCHAR(50) DEFAULT NULL,
    group_name VARCHAR(50) DEFAULT NULL,
    label VARCHAR(100),
    entrance TEXT,
    price INT,
    interior_type VARCHAR(50),
    is_hideout BOOLEAN DEFAULT FALSE,
    last_login BIGINT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS zh_house_furniture (
    id INT AUTO_INCREMENT PRIMARY KEY,
    house_id INT,
    model VARCHAR(100),
    coords TEXT,
    rotation TEXT,
    FOREIGN KEY (house_id) REFERENCES zh_houses(id) ON DELETE CASCADE
);