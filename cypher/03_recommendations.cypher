MATCH (u:User {userId: '<USER_ID>'})-[:LISTENED]->(s:Song)<-[:LISTENED]-(outro:User)-[r:LISTENED]->(rec:Song)
WHERE u <> outro AND NOT (u)-[:LISTENED]->(rec)
OPTIONAL MATCH (a:Artist)-[:CREATED]->(rec)
RETURN rec.trackId AS trackId,
       rec.name AS musica,
       a.name AS artista,
       count(DISTINCT outro) AS usuariosEmComum,
       sum(coalesce(r.playcount, 0)) AS scoreEscutas
ORDER BY usuariosEmComum DESC, scoreEscutas DESC
LIMIT 10;

MATCH (u:User {userId: '<USER_ID>'})-[:LISTENED]->(:Song)-[:HAS_TAG]->(t:Tag)<-[:HAS_TAG]-(rec:Song)
WHERE NOT (u)-[:LISTENED]->(rec)
OPTIONAL MATCH (a:Artist)-[:CREATED]->(rec)
RETURN rec.trackId AS trackId,
       rec.name AS musica,
       a.name AS artista,
       count(DISTINCT t) AS tagsEmComum
ORDER BY tagsEmComum DESC
LIMIT 10;

MATCH (u:User {userId: '<USER_ID>'})-[r:LISTENED]->(s:Song)<-[:CREATED]-(a:Artist)
RETURN a.name AS artista,
       count(DISTINCT s) AS faixasOuvidas,
       sum(coalesce(r.playcount, 0)) AS totalPlays
ORDER BY totalPlays DESC, faixasOuvidas DESC
LIMIT 10;

