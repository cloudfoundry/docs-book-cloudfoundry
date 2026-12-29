require 'pathname'
require './rack_app'

# No mail client: the site has no feedback form, so /api/feedback returns 404.
site = Bookbinder::RackApp.new(Pathname('redirects.rb')).app

# Let Cloudflare keep pages and redirects for five minutes, so a deploy shows up
# soon. This replaces the hour that Bookbinder's app sets for pages; it sets
# nothing for redirects. Errors get no header.
run(lambda do |env|
  status, headers, body = site.call(env)
  headers['Cache-Control'] = 'max-age=300' if status < 400
  [status, headers, body]
end)
