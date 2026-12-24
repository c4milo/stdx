<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Order {{$.number}}</title><link rel="stylesheet" href="/style.css"></head><body><header><a href="/">A shop</a><nav><a href="/orders">Orders</a><a href="/account">Account</a><a href="/help">Help</a></nav></header><main><h1>Order {{$.number}}</h1><p>Hello {{$.customer.name}}, thank you for your order. We send you a message when it leaves our warehouse.</p>
@if ($.is_late)
<p class="late">It arrives later than planned.</p>
@end
@if ($.note)
<blockquote>{{$.note}}</blockquote>
@end
<table class="items"><tr><th>Item</th><th>Count</th><th>Price</th></tr>
@for ($.items) |item| {
<tr><td>{{item.name}}</td><td>{{item.count}}</td><td>{{item.price}}</td></tr>
}
</table><p>Questions? <a href="mailto:help@shop.example">Write to us</a>, and name the order.</p></main><footer><p>A shop, 1 Main Street</p></footer></body></html>
