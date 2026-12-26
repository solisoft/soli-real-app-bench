# The six classes of the original's service graph. Laravel's container builds
# them for each request; here the constructors do.
class AuditStamp
  def tag
    "audit-v1"
  end
end

class CurrencyFormatter
  def format_cents(cents)
    "$#{cents / 100}.#{str(cents % 100).lpad(2, "0")}"
  end
end

class TaxCalculator
  new(audit)
    @audit = audit
  end

  def tax(subtotal)
    subtotal * 10 / 100
  end
end

class DiscountPolicy
  new(audit)
    @audit = audit
  end

  def discount(subtotal, tier)
    match tier {
      "enterprise" => subtotal * 15 / 100,
      "scale" => subtotal * 10 / 100,
      "growth" => subtotal * 5 / 100,
      _ => 0,
    }
  end
end

class PricingEngine
  new(tax, discount, formatter)
    @tax = tax
    @discount = discount
    @formatter = formatter
  end

  def compute(subtotal, tier)
    discount = @discount.discount(subtotal, tier)
    tax = @tax.tax(subtotal - discount)
    total = subtotal - discount + tax
    {
      "subtotal": subtotal,
      "discount": discount,
      "tax": tax,
      "total": total,
      "formatted": @formatter.format_cents(total)
    }
  end
end

class OrderSummaryService
  new(pricing, audit, formatter)
    @pricing = pricing
    @audit = audit
    @formatter = formatter
  end

  static def build
    formatter = CurrencyFormatter.new
    pricing = PricingEngine.new(TaxCalculator.new(AuditStamp.new), DiscountPolicy.new(AuditStamp.new), formatter)
    OrderSummaryService.new(pricing, AuditStamp.new, CurrencyFormatter.new)
  end

  def summarize(subtotal, tier)
    calc = @pricing.compute(subtotal, tier)
    calc["audit"] = @audit.tag
    calc
  end
end
