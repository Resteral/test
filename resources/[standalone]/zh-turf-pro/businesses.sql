CREATE TABLE IF NOT EXISTS zh_businesses (
    id VARCHAR(50) PRIMARY KEY,
    owner_cid VARCHAR(50) DEFAULT NULL,
    wealth INT DEFAULT 0,
    threat_count INT DEFAULT 0,
    last_threat_time BIGINT DEFAULT 0,
    threatened_by VARCHAR(50) DEFAULT NULL,
    last_played BIGINT DEFAULT 0,
    is_auctioned BOOLEAN DEFAULT FALSE
);