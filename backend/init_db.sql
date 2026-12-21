-- ChainLens | MySQL 8.0.29+ | select a new database first

CREATE TABLE cl_advisory (
	code VARCHAR(128) NOT NULL, 
	aliases JSON NOT NULL, 
	summary TEXT NOT NULL, 
	score FLOAT, 
	severity VARCHAR(10) NOT NULL, 
	published VARCHAR(40), 
	source VARCHAR(30) NOT NULL, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	UNIQUE (code)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE INDEX ix_cl_advisory_severity ON cl_advisory (severity);

CREATE TABLE cl_package (
	ecosystem VARCHAR(16) NOT NULL, 
	name VARCHAR(220) NOT NULL, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	UNIQUE (ecosystem, name)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE TABLE cl_service (
	name VARCHAR(150) NOT NULL, 
	active_id INTEGER, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	UNIQUE (name)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE TABLE cl_source_record (
	source VARCHAR(32) NOT NULL, 
	url VARCHAR(500) NOT NULL, 
	digest VARCHAR(64) NOT NULL, 
	payload JSON NOT NULL, 
	summary VARCHAR(500) NOT NULL, 
	etag VARCHAR(255), 
	fetched_at VARCHAR(30) NOT NULL, 
	checked_at VARCHAR(30) NOT NULL, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	UNIQUE (source, digest)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE INDEX ix_cl_source_record_checked_at ON cl_source_record (checked_at);

CREATE TABLE cl_snapshot (
	service_id INTEGER NOT NULL, 
	digest VARCHAR(64) NOT NULL, 
	document JSON NOT NULL, 
	created_at VARCHAR(30) NOT NULL, 
	synced_at VARCHAR(30), 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	UNIQUE (service_id, digest), 
	FOREIGN KEY(service_id) REFERENCES cl_service (id)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE TABLE cl_version (
	package_id INTEGER NOT NULL, 
	version VARCHAR(100) NOT NULL, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	UNIQUE (package_id, version), 
	FOREIGN KEY(package_id) REFERENCES cl_package (id)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE TABLE cl_activation (
	service_id INTEGER NOT NULL, 
	old_id INTEGER, 
	new_id INTEGER NOT NULL, 
	created_at VARCHAR(30) NOT NULL, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	FOREIGN KEY(service_id) REFERENCES cl_service (id), 
	FOREIGN KEY(old_id) REFERENCES cl_snapshot (id), 
	FOREIGN KEY(new_id) REFERENCES cl_snapshot (id)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE TABLE cl_batch (
	snapshot_id INTEGER, 
	kind VARCHAR(50) NOT NULL, 
	status VARCHAR(20) NOT NULL, 
	count INTEGER NOT NULL, 
	message VARCHAR(500) NOT NULL, 
	created_at VARCHAR(30) NOT NULL, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	FOREIGN KEY(snapshot_id) REFERENCES cl_snapshot (id)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE INDEX ix_cl_batch_created_at ON cl_batch (created_at);

CREATE TABLE cl_finding (
	snapshot_id INTEGER NOT NULL, 
	version_id INTEGER NOT NULL, 
	advisory_id INTEGER NOT NULL, 
	evidence JSON NOT NULL, 
	active BOOL NOT NULL, 
	state VARCHAR(16) NOT NULL, 
	created_at VARCHAR(30) NOT NULL, 
	revision INTEGER NOT NULL, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	UNIQUE (snapshot_id, version_id, advisory_id), 
	CHECK (state IN ('OPEN','TRIAGE','FIXED','DISMISSED')), 
	FOREIGN KEY(snapshot_id) REFERENCES cl_snapshot (id), 
	FOREIGN KEY(version_id) REFERENCES cl_version (id), 
	FOREIGN KEY(advisory_id) REFERENCES cl_advisory (id)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE INDEX ix_active ON cl_finding (snapshot_id, active);

CREATE TABLE cl_node (
	snapshot_id INTEGER NOT NULL, 
	ref VARCHAR(255) NOT NULL, 
	version_id INTEGER, 
	license VARCHAR(255) NOT NULL, 
	description TEXT NOT NULL, 
	declared BOOL NOT NULL, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	UNIQUE (snapshot_id, ref), 
	FOREIGN KEY(snapshot_id) REFERENCES cl_snapshot (id), 
	FOREIGN KEY(version_id) REFERENCES cl_version (id)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE INDEX ix_cl_node_version_id ON cl_node (version_id);

CREATE TABLE cl_ticket (
	snapshot_id INTEGER NOT NULL, 
	rule VARCHAR(50) NOT NULL, 
	ref VARCHAR(255) NOT NULL, 
	state VARCHAR(16) NOT NULL, 
	revision INTEGER NOT NULL, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	UNIQUE (snapshot_id, rule, ref), 
	CHECK (state IN ('OPEN','DONE')), 
	FOREIGN KEY(snapshot_id) REFERENCES cl_snapshot (id)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE TABLE cl_edge (
	snapshot_id INTEGER NOT NULL, 
	src VARCHAR(255) NOT NULL, 
	dst VARCHAR(255) NOT NULL, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	UNIQUE (snapshot_id, src, dst), 
	FOREIGN KEY(snapshot_id, src) REFERENCES cl_node (snapshot_id, ref), 
	FOREIGN KEY(snapshot_id, dst) REFERENCES cl_node (snapshot_id, ref)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE INDEX ix_reverse ON cl_edge (snapshot_id, dst);

CREATE TABLE cl_event (
	finding_id INTEGER, 
	ticket_id INTEGER, 
	before_state VARCHAR(16) NOT NULL, 
	after_state VARCHAR(16) NOT NULL, 
	actor VARCHAR(60) NOT NULL, 
	note VARCHAR(500) NOT NULL, 
	created_at VARCHAR(30) NOT NULL, 
	id INTEGER NOT NULL AUTO_INCREMENT, 
	PRIMARY KEY (id), 
	CHECK ((finding_id IS NULL) <> (ticket_id IS NULL)), 
	FOREIGN KEY(finding_id) REFERENCES cl_finding (id), 
	FOREIGN KEY(ticket_id) REFERENCES cl_ticket (id)
) ENGINE=InnoDB CHARSET=utf8mb4 COLLATE utf8mb4_bin;

CREATE INDEX ix_cl_event_created_at ON cl_event (created_at);
