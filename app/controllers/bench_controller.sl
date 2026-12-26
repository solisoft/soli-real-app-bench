# Soli gives a page back without rendering it when the same view gets the same
# plain data. Laravel renders each time, so this app does too: an object in the
# view's data turns that cache off. BENCH_PAGE_CACHE=on leaves it on.
const PAGE_CACHE = getenv("BENCH_PAGE_CACHE") == "on"

class BenchController < Controller
  static {
    this.layout = false
    this.terminated = 0
    this.after_action = fn(req, response) {
      header = req["bench_header"]
      response["headers"][header[0]] = header[1] if header.present?
      BenchController.terminated += 1 if req["bench_terminable"]
      response
    }
  }

  # GET /
  def status
    render_json({"status": "ok"})
  end

  # GET /bench/di
  def di
    tier = req["query"]["tier"] ?? "enterprise"
    subtotal = int(req["query"]["subtotal"] ?? "125000")
    render_json({
      "ok": true,
      "matched": req["bench_matched"],
      "summary": OrderSummaryService.build().summarize(subtotal, tier)
    })
  end

  # GET /bench/app-page/:rows
  def app_page
    summary = OrderSummaryService.build()
    @grand_total = 0
    @rows = Order.includes("customer", "items").order("id").limit(@_row_count()).all.map do |order|
      calc = summary.summarize(order.total_cents, order.customer&.tier ?? "starter")
      @grand_total += calc["total"]
      {
        "id": order.id,
        "code": order.code,
        "customer": order.customer&.name ?? "Unknown",
        "tier": order.customer&.tier ?? "starter",
        "status": order.status,
        "qty": order.qty + order["items"].length,
        "amount": calc["total"] / 100.0
      }
    end
    @summary = summary unless PAGE_CACHE
    render("bench/orders")
  end

  # GET /bench/blade/:rows
  def synthetic
    @rows = @_synthetic_rows(@_row_count())
    @summary = OrderSummaryService.build() unless PAGE_CACHE
    render("bench/orders")
  end

  # GET /bench/blade-no-number/:rows
  def synthetic_plain
    @rows = @_synthetic_rows(@_row_count())
    @summary = OrderSummaryService.build() unless PAGE_CACHE
    render("bench/orders_no_number")
  end

  private

  def _row_count
    int(req["params"]["rows"])
  end

  def _synthetic_rows(count)
    statuses = ["pending", "paid", "shipped", "cancelled"]
    tiers = ["starter", "growth", "scale", "enterprise"]
    (1 .. count).map do |i|
      qty = i % 9 + 1
      {
        "id": i,
        "code": "ORD-#{str(i).lpad(6, "0")}",
        "customer": "Customer #{str(i).lpad(5, "0")}",
        "tier": tiers[i % 4],
        "status": statuses[i % 4],
        "qty": qty,
        "amount": qty * (1500 + i * 37 % 15000) / 100.0
      }
    end
  end
end
