get("/", "bench#status")

# The routing table of a real application: 190 resources beside the bench.
(1 .. 190).each do |number|
  slug = "resource-#{str(number).lpad(3, "0")}"
  middleware(["bench_timing", "bench_header", "bench_role"], fn() {
    get("/admin/#{slug}", "bench#di")
    get("/admin/#{slug}/:id", "bench#di")
  })
end

middleware(["bench_timing", "bench_header", "bench_role", "bench_terminable"], fn() {
  get("/bench/di", "bench#di")
  get("/bench/blade/:rows", "bench#synthetic")
  get("/bench/blade-no-number/:rows", "bench#synthetic_plain")
  get("/bench/app-page/:rows", "bench#app_page")
})
