# The rows of the original's BenchSeeder, value for value: 200 tags, 20,000
# customers, 20,000 orders and 40,000 items. Runs once, on empty tables.
const ORDERS = 20000
tiers = ["starter", "growth", "scale", "enterprise"]
statuses = ["pending", "paid", "shipped", "cancelled"]

if Order.count > 0
  print("already seeded: #{Order.count} orders")
else
  Tag.create_many((1 .. 200).map(&{ |i|
    {"id": i, "name": "tag-#{str(i).lpad(3, "0")}"}
  }))
  for offset in 0 ... (ORDERS / 1000)
    customers = []
    orders = []
    items = []
    for i in (offset * 1000 + 1) .. (offset * 1000 + 1000)
      uuid = "00000000-0000-4000-8000-#{str(i).lpad(12, "0")}"
      qty = i % 9 + 1
      unit = 1500 + i * 37 % 15000
      half = qty / 2
      sku = "SKU-#{str(i % 5000 + 1).lpad(5, "0")}"
      customers.push({
        "id": i,
        "uuid": uuid,
        "name": "Customer #{str(i).lpad(5, "0")}",
        "tier": tiers[i % 4]
      })
      orders.push({
        "id": i,
        "customer_id": i,
        "customer_uuid": uuid,
        "code": "ORD-#{str(i).lpad(6, "0")}",
        "status": statuses[i % 4],
        "total_cents": qty * unit,
        "qty": qty
      })
      items.push({
        "order_id": i,
        "sku": "#{sku}-A",
        "qty": half > 1 ? half : 1,
        "unit_price_cents": unit
      })
      items.push({
        "order_id": i,
        "sku": "#{sku}-B",
        "qty": qty - half,
        "unit_price_cents": unit + 250
      })
    end
    Customer.create_many(customers)
    Order.create_many(orders)
    OrderItem.create_many(items)
  end
  print("seeded #{Order.count} orders, #{Customer.count} customers, #{OrderItem.count} items")
end
