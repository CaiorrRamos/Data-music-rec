MATCH (n)
RETURN labels(n) AS labels, count(n) AS total
ORDER BY total DESC;

MATCH ()-[r]->()
RETURN type(r) AS tipo, count(r) AS total
ORDER BY total DESC;

MATCH (u:User)-[r:LISTENED]->(s:Song)
RETURN u.userId AS userId, count(r) AS faixasOuvidas
ORDER BY faixasOuvidas DESC
LIMIT 5;

CALL db.schema.visualization();

