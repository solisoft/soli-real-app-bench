def up(db)
  db.create_table(
    "customers",
    {
      "id": "pk",
      "uuid": {
        "type": "string",
        "limit": 36,
        "null": false
      },
      "name": {
        "type": "string",
        "limit": 120,
        "null": false
      },
      "tier": {
        "type": "string",
        "limit": 20,
        "null": false
      },
      "timestamps": true
    }
  )
  db.add_index("customers", ["uuid"], {"unique": true})
  db.add_index("customers", ["tier"])

  db.create_table(
    "orders",
    {
      "id": "pk",
      "customer_id": {"type": "bigint", "null": false},
      "customer_uuid": {
        "type": "string",
        "limit": 36,
        "null": false
      },
      "code": {
        "type": "string",
        "limit": 32,
        "null": false
      },
      "status": {
        "type": "string",
        "limit": 20,
        "null": false
      },
      "total_cents": {"type": "integer", "null": false},
      "qty": {"type": "integer", "null": false},
      "timestamps": true
    }
  )
  db.add_index("orders", ["customer_id"])
  db.add_index("orders", ["customer_uuid"])
  db.add_index("orders", ["code"], {"unique": true})
  db.add_index("orders", ["status"])

  db.create_table(
    "order_items",
    {
      "id": "pk",
      "order_id": {"type": "bigint", "null": false},
      "sku": {
        "type": "string",
        "limit": 32,
        "null": false
      },
      "qty": {"type": "integer", "null": false},
      "unit_price_cents": {"type": "integer", "null": false},
      "timestamps": true
    }
  )
  db.add_index("order_items", ["order_id"])

  db.create_table(
    "tags",
    {
      "id": "pk",
      "name": {
        "type": "string",
        "limit": 40,
        "null": false
      },
      "timestamps": true
    }
  )
  db.add_index("tags", ["name"], {"unique": true})

  # No model reads it on the measured pages; its key is the pair of ids.
  db.execute(
    "CREATE TABLE order_tag (order_id BIGINT NOT NULL, tag_id BIGINT NOT NULL, PRIMARY KEY (order_id, tag_id))"
  )
  db.add_index("order_tag", ["tag_id"])
end

def down(db)
  ["order_tag", "tags", "order_items", "orders", "customers"].each { |name| db.drop_table(name) }
end
