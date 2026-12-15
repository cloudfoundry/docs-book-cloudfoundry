require 'pathname'
require './rack_app'

# No mail client: the site has no feedback form, so /api/feedback returns 404.
run Bookbinder::RackApp.new(Pathname('redirects.rb')).app
