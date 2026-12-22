# Sistema de Recomendação Musical com Base em grafos

Projeto desenvolvido para o desafio da DIO em parceria com a NEO4J.  O objetivo é modelar um catálogo musical e o histórico de escutas em um banco de dados orientado a grafos (**Neo4j Aura**) e gerar recomendações personalizadas utilizando **Cypher**.

---

## Por que Bancos de Dados em Grafos?

Em sistemas de recomendação, o valor está nas **conexões** (usuário → música → tag/artista ← outro usuário). Em bancos relacionais, consultas multi-salto (filtragem colaborativa e similaridade por tags) exigem múltiplos `JOINs` custosos. Com o Neo4j e Cypher, a travessia do grafo expressa essas relações de forma nativa, legível e performática.

---

## Modelo do Grafo

O desenvolvimento seguiu uma abordagem iterativa: partimos de uma modelagem conceitual no **Arrows.app** e a refinamos após a inspeção dos arquivos reais do Kaggle (`Music Info.csv` e `User Listening History.csv`).

### 1. Rascunho Conceitual (Arrows.app)
Modelo idealizado inicialmente com nós `User`, `Song`, `Artist`, `Genre` e `Country`, além das interações `FOLLOW`, `Listened`, `Liked`, `CREATED` e `HAS_GENRE`.



<img src="Images/arrows-initial-model.png" alt="Modelo Conceitual no Arrows.app" width="700" />


### 2. Esquema Real Implementado (Neo4j Aura)
Visualização gerada diretamente no Neo4j (`CALL db.schema.visualization()`), refletindo apenas os dados existentes e confiáveis no dataset:

<img src="Images/neo4j-schema.png" alt="Esquema Real no Neo4j Aura" width="700" />

- **Nós:**
  - `User` (`userId` — único)
  - `Song` (`trackId` — único, além de `name`, `year`, `durationMs`, `spotifyId`, `spotifyPreviewUrl`, `genre`, `danceability`, `energy`, `valence`, `tempo`, `acousticness`)
  - `Artist` (`name` — único)
  - `Tag` (`name` — único)
- **Relacionamentos:**
  - `(:Artist)-[:CREATED]->(:Song)`
  - `(:Song)-[:HAS_TAG]->(:Tag)`
  - `(:User)-[:LISTENED {playcount}]->(:Song)`

> **Decisões de modelagem (Conceitual → Real):**
> - `Country`, `FOLLOW` e `Liked` foram removidos por não existirem no dataset real.
> - `Genre` (`HAS_GENRE`) foi substituído por `Tag` (`HAS_TAG`) porque a coluna `genre` tinha mais de 50% de valores nulos, enquanto `tags` possuía muito mais cobertura para recomendações por conteúdo.

---

## Troubleshooting e Desafios Enfrentados

1. **Arquivo `User Listening History.csv` excedendo o limite do GitHub:**
   - **Problema:** O arquivo completo ultrapassava o limite de upload via navegador/repositório.
   - **Solução:** Criação de um script de pré-processamento (`scripts/make_sample.py`) para filtrar apenas os `track_id` existentes no `Music Info.csv` e gerar um recorte representativo, mantendo a URL pública compatível com `LOAD CSV`.

2. **URL do GitHub (`/blob/` vs `raw.githubusercontent.com`):**
   - **Problema:** O `LOAD CSV` do Neo4j Aura exige o CSV bruto via HTTPS público; links com `/blob/main/` retornam HTML.
   - **Solução:** Conversão das URLs para o formato `https://raw.githubusercontent.com/CaiorrRamos/Data-music-rec/main/...`.

3. **Aviso de depreciação no Cypher (`01N00: Feature deprecated`):**
   - **Problema:** O uso de `CALL { WITH row ... }` em transações exibiu alerta de sintaxe depreciada na versão atual do Aura.
   - **Solução:** Atualização para a cláusula de escopo explícita `CALL (row) { ... } IN TRANSACTIONS OF 1000 ROWS`.

4. **Limite lógico do Neo4j Aura Free (`50N00` — 400.000 relacionamentos):**
   - **Problema:** A tentativa de materializar arestas derivadas `FAVORITE_ARTIST` (`102.977` novas relações) atingiria `493.483` relacionamentos, ultrapassando o teto de `400.000` do plano gratuito.
   - **Solução:** Dispensa da materialização dessas arestas extras. O cálculo de afinidade por artista passou a ser resolvido em tempo de consulta no próprio Cypher via agregação sobre `[:LISTENED]` e `[:CREATED]`.

---

## Perguntas de Negócio e Queries Cypher

As consultas completas estão em `cypher/03_recommendations.cypher`:

1. **Quais músicas recomendar para um usuário com base em ouvintes com gostos semelhantes?** (Filtragem colaborativa via `LISTENED` + ranking por `playcount`).
2. **Quais faixas similares recomendar para um usuário com base nas tags que ele mais ouve?** (Recomendação baseada em conteúdo via `HAS_TAG`).
3. **Quais artistas têm maior engajamento no histórico de um usuário?** (Agregação dinâmica substituindo `FAVORITE_ARTIST`).

---

## Estrutura do Repositório

```text
Data-music-rec/
├── README.md
├── Music Info.csv
├── User Listening History.csv
├── images/
│   ├── arrows-initial-model.png
│   └── neo4j-schema.png
├── cypher/
│   ├── 01_constraints_indexes.cypher
│   ├── 02_import_load_csv.cypher
│   ├── 03_recommendations.cypher
│   └── 04_validation.cypher
└── scripts/
    └── make_sample.py
