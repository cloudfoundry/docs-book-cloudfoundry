# Loaded into Bookbinder and Middleman through RUBYOPT (see ci/build-site.sh).
#
# Bookbinder 10.1.18 pins Middleman 4.1.10, which needs Active Support 4.2.
# Both use Ruby features that Ruby 2.6 marks as deprecated and later releases
# remove: ::Fixnum (gone in Ruby 3.2) and BigDecimal.new (gone in bigdecimal
# 2.0, the version that ships with Ruby 2.7). Define both again, without the
# warnings, so a newer Ruby in the build image does not break on them.
#
# NOTE: this covers only these two. Moving the build to a newer Ruby may turn
# up more; the lasting fix is a Bookbinder that allows newer Middleman.

Object.send(:remove_const, :Fixnum) if Object.const_defined?(:Fixnum)
Fixnum = Integer

require 'bigdecimal'
class << BigDecimal
  def new(*args)
    BigDecimal(*args)
  end
end
