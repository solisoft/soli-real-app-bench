# order: 10
# scope_only: true
def bench_timing(req)
  path = req["path"]
  req["bench_matched"] = true if path.starts_with?("/bench/") || path.starts_with?("/admin/")
  req
end

# The header the reply carries. BenchController's after_action writes it.
# order: 20
# scope_only: true
def bench_header(req)
  path = req["path"]
  req["bench_header"] = path.starts_with?("/admin/") ? ["X-Route", path.split("/")[2]] : ["X-Bench", "active"]
  req
end

# order: 30
# scope_only: true
def bench_role(req)
  req["bench_role"] = "admin"
  req
end

# Asks for work after the action, as Laravel's terminable middleware does.
# order: 40
# scope_only: true
def bench_terminable(req)
  req["bench_terminable"] = true
  req
end
