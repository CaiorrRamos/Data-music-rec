CREATE CONSTRAINT song_track_id_unique IF NOT EXISTS
FOR (s:Song) REQUIRE s.trackId IS UNIQUE;

CREATE CONSTRAINT user_id_unique IF NOT EXISTS
FOR (u:User) REQUIRE u.userId IS UNIQUE;

CREATE CONSTRAINT artist_name_unique IF NOT EXISTS
FOR (a:Artist) REQUIRE a.name IS UNIQUE;

CREATE CONSTRAINT tag_name_unique IF NOT EXISTS
FOR (t:Tag) REQUIRE t.name IS UNIQUE;

CREATE INDEX song_name_index IF NOT EXISTS
FOR (s:Song) ON (s.name);

