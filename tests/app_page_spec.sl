# The expected figures come from the original's seeder and service classes,
# worked out by hand: order 3 is 4 x 1,611 cents, 15% off, then 10% tax.
describe("GET /bench/app-page/:rows") do
  before_all() do
    OrderItem.delete_all
    Order.delete_all
    Customer.delete_all
    tiers = ["starter", "growth", "scale", "enterprise"]
    statuses = ["pending", "paid", "shipped", "cancelled"]
    for i in 1..4
      qty = i % 9 + 1
      Customer.create({ "id": i, "uuid": "uuid-#{i}", "name": "Customer #{str(i).lpad(5, "0")}", "tier": tiers[i % 4] })
      Order.create({
        "id": i,
        "customer_id": i,
        "customer_uuid": "uuid-#{i}",
        "code": "ORD-#{str(i).lpad(6, "0")}",
        "status": statuses[i % 4],
        "total_cents": qty * (1500 + i * 37),
        "qty": qty
      })
      2.times { |n| OrderItem.create({ "order_id": i, "sku": "SKU-#{i}-#{n}", "qty": 1, "unit_price_cents": 100 }) }
    end
  end

  test("lists the first orders with their customer, items and total") do
    response = get("/bench/app-page/3")
    assert_eq(res_status(response), 200)
    body = res_body(response)
    assert_contains(body, "<table data-count=\"3\">")
    assert_contains(body, "<td>ORD-000003</td>")
    assert_contains(body, "<td>Customer 00003</td>")
    assert_contains(body, "status-cancelled\" data-tier=\"enterprise\">")
    # 4 ordered, plus 2 lines
    assert_contains(body, "<td>6</td>")
    assert_contains(body, "<td>$60.25</td>")
    assert(!body.includes?("ORD-000004"))
  end

  test("marks the first, the even and the last rows") do
    body = res_body(get("/bench/app-page/3"))
    assert_contains(body, "class=\"border-b text-sm font-semibold\" data-row=\"1\"")
    assert_contains(body, "class=\"border-b text-sm bg-slate-50\" data-row=\"2\"")
    assert_contains(body, "class=\"border-b text-sm border-b-0\" data-row=\"3\"")
  end

  test("goes through the middleware, on both groups of routes") do
    assert_eq(res_header(get("/bench/app-page/1"), "x-bench"), "active")
    assert_eq(res_header(get("/admin/resource-190/7"), "x-route"), "resource-190")
  end

  test("answers the service graph as JSON") do
    summary = res_json(get("/bench/di?tier=scale&subtotal=1000"))["summary"]
    assert_eq(summary["total"], 990)
    assert_eq(summary["formatted"], "$9.90")
  end
end
