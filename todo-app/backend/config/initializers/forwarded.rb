# 接続元は X-Forwarded-For だけで見分ける。
# Rack の既定では Forwarded が優先されるが、これは入口が書き換えず、利用者の送った値が届くことがある。
Rack::Request.forwarded_priority = [ :x_forwarded ]
