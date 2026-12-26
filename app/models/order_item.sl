class OrderItem < Model
  table("order_items")
  belongs_to("order")
end
