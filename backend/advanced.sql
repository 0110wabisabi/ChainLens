CREATE OR REPLACE VIEW cl_service_stats AS
SELECT s.id, s.name, s.active_id,
  COUNT(DISTINCT n.version_id) AS versions,
  (SELECT COUNT(*) FROM cl_edge e WHERE e.snapshot_id=s.active_id) AS edges,
  (SELECT COUNT(*) FROM cl_finding f WHERE f.snapshot_id=s.active_id AND f.active=1) AS findings
FROM cl_service s LEFT JOIN cl_node n ON s.active_id=n.snapshot_id
GROUP BY s.id, s.name, s.active_id;

CREATE PROCEDURE IF NOT EXISTS cl_service_report(IN target_id INT)
READS SQL DATA
SELECT * FROM cl_service_stats WHERE target_id IS NULL OR id=target_id ORDER BY id;

CREATE TRIGGER IF NOT EXISTS cl_activation_trigger AFTER UPDATE ON cl_service
FOR EACH ROW
INSERT INTO cl_activation(service_id,old_id,new_id,created_at)
SELECT NEW.id,OLD.active_id,NEW.active_id,DATE_FORMAT(UTC_TIMESTAMP(6),'%Y-%m-%dT%H:%i:%s.%fZ')
WHERE NOT (OLD.active_id <=> NEW.active_id) AND NEW.active_id IS NOT NULL;
