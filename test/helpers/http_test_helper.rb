require "net/http"

# Replaces Net::HTTP.start for the length of a block, so no test reaches the network.
module HttpTestHelper
  # Calls the handler with the arguments of Net::HTTP.start; its result is the result of start.
  def with_http_start(handler)
    original = Net::HTTP.method(:start)
    Net::HTTP.define_singleton_method(:start) { |*args, **options, &_block| handler.call(*args, **options) }
    yield
  ensure
    Net::HTTP.define_singleton_method(:start, original)
  end
end
