class Customer < Model
  table("customers")
  has_many("orders")
end
