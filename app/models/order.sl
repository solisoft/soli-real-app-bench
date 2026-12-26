class Order < Model
  table("orders")
  belongs_to("customer")
  has_many("items", class_name: "OrderItem", foreign_key: "order_id")
end
