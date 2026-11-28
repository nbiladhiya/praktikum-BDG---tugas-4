// ============================================================
// setup.cypher - Dataset Florist (Neo4j)
// Catatan: untuk Neo4j Aura, ganti 'file:///' dengan URL raw GitHub,
// contoh: 'https://raw.githubusercontent.com/<user>/<repo>/main/'
// ============================================================

// 1. Constraint
CREATE CONSTRAINT flower_id   IF NOT EXISTS FOR (n:Flower)   REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT bouquet_id  IF NOT EXISTS FOR (n:Bouquet)  REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT occasion_id IF NOT EXISTS FOR (n:Occasion) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT supplier_id IF NOT EXISTS FOR (n:Supplier) REQUIRE n.id IS UNIQUE;
CREATE CONSTRAINT customer_id IF NOT EXISTS FOR (n:Customer) REQUIRE n.id IS UNIQUE;

// 2. Node
LOAD CSV WITH HEADERS FROM 'file:///flowers.csv' AS r
MERGE (n:Flower {id: toInteger(r.id)})
SET n.name = r.name, n.color = r.color, n.type = r.type,
    n.price_per_stem = toInteger(r.price_per_stem);

LOAD CSV WITH HEADERS FROM 'file:///bouquets.csv' AS r
MERGE (n:Bouquet {id: toInteger(r.id)})
SET n.name = r.name, n.price = toInteger(r.price), n.type = r.type;

LOAD CSV WITH HEADERS FROM 'file:///occasions.csv' AS r
MERGE (n:Occasion {id: toInteger(r.id)})
SET n.name = r.name;

LOAD CSV WITH HEADERS FROM 'file:///suppliers.csv' AS r
MERGE (n:Supplier {id: toInteger(r.id)})
SET n.name = r.name, n.city = r.city;

LOAD CSV WITH HEADERS FROM 'file:///customers.csv' AS r
MERGE (n:Customer {id: toInteger(r.id)})
SET n.name = r.name, n.city = r.city;

// 3. Relasi
LOAD CSV WITH HEADERS FROM 'file:///bouquet_flowers.csv' AS r
MATCH (b:Bouquet {id: toInteger(r.bouquet_id)}), (f:Flower {id: toInteger(r.flower_id)})
MERGE (b)-[x:CONTAINS]->(f)
SET x.quantity = toInteger(r.quantity);

LOAD CSV WITH HEADERS FROM 'file:///bouquet_occasions.csv' AS r
MATCH (b:Bouquet {id: toInteger(r.bouquet_id)}), (o:Occasion {id: toInteger(r.occasion_id)})
MERGE (b)-[:FOR_OCCASION]->(o);

LOAD CSV WITH HEADERS FROM 'file:///flower_suppliers.csv' AS r
MATCH (f:Flower {id: toInteger(r.flower_id)}), (s:Supplier {id: toInteger(r.supplier_id)})
MERGE (s)-[:SUPPLIES]->(f);

LOAD CSV WITH HEADERS FROM 'file:///flower_pairs.csv' AS r
MATCH (a:Flower {id: toInteger(r.source_id)}), (b:Flower {id: toInteger(r.target_id)})
MERGE (a)-[x:RELATED_TO]->(b)
SET x.relation = r.relation;

LOAD CSV WITH HEADERS FROM 'file:///orders.csv' AS r
MATCH (c:Customer {id: toInteger(r.customer_id)}), (b:Bouquet {id: toInteger(r.bouquet_id)})
MERGE (c)-[x:ORDERED {date: date(r.order_date)}]->(b);

// 4. Verifikasi (harus: 59 node, 139 relasi)
MATCH (n) RETURN count(n) AS jumlah_node;
MATCH ()-[r]->() RETURN count(r) AS jumlah_relasi;

// 5. Kandidat query untuk Explorer
// Q1: Buket untuk suatu acara beserta bunganya
MATCH (o:Occasion {name:'Valentine'})<-[:FOR_OCCASION]-(b:Bouquet)-[c:CONTAINS]->(f:Flower)
RETURN o, b, c, f;

// Q2: Pemasok dan bunga yang mereka suplai
MATCH (s:Supplier)-[r:SUPPLIES]->(f:Flower)
RETURN s, r, f;

// Q3: Riwayat pesanan pelanggan
MATCH (c:Customer)-[r:ORDERED]->(b:Bouquet)
RETURN c, r, b;
