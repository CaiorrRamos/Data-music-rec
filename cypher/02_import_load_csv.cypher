LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/CaiorrRamos/Data-music-rec/main/Music%20Info.csv' AS row
WITH row WHERE row.track_id IS NOT NULL AND trim(row.track_id) <> ''
MERGE (s:Song {trackId: trim(row.track_id)})
SET s.name = row.name,
    s.year = toInteger(row.year),
    s.durationMs = toInteger(row.duration_ms),
    s.spotifyId = row.spotify_id,
    s.spotifyPreviewUrl = row.spotify_preview_url,
    s.genre = CASE WHEN row.genre IS NULL OR trim(row.genre) = '' THEN null ELSE trim(row.genre) END,
    s.danceability = toFloat(row.danceability),
    s.energy = toFloat(row.energy),
    s.valence = toFloat(row.valence),
    s.tempo = toFloat(row.tempo),
    s.acousticness = toFloat(row.acousticness)
WITH s, row WHERE row.artist IS NOT NULL AND trim(row.artist) <> ''
MERGE (a:Artist {name: trim(row.artist)})
MERGE (a)-[:CREATED]->(s)
WITH s, row
FOREACH (rawTag IN CASE
    WHEN row.tags IS NULL OR trim(row.tags) = '' THEN []
    ELSE [t IN split(row.tags, ',') | trim(t)]
  END |
  FOREACH (_ IN CASE WHEN rawTag <> '' THEN [1] ELSE [] END |
    MERGE (tg:Tag {name: rawTag})
    MERGE (s)-[:HAS_TAG]->(tg)
  )
);

LOAD CSV WITH HEADERS FROM 'https://raw.githubusercontent.com/CaiorrRamos/Data-music-rec/main/User%20Listening%20History.csv' AS row
CALL (row) {
  WITH row WHERE row.user_id IS NOT NULL AND row.track_id IS NOT NULL
  MATCH (s:Song {trackId: trim(row.track_id)})
  MERGE (u:User {userId: trim(row.user_id)})
  MERGE (u)-[r:LISTENED]->(s)
  ON CREATE SET r.playcount = toInteger(row.playcount)
  ON MATCH SET r.playcount = coalesce(r.playcount, 0) + toInteger(row.playcount)
} IN TRANSACTIONS OF 1000 ROWS;

