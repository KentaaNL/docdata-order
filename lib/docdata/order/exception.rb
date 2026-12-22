# frozen_string_literal: true

module Docdata
  module Order
    # Base class for all errors raised by this gem.
    class Exception < StandardError
    end

    # Raised when the Docdata API returns a SOAP fault or HTTP error.
    class RequestError < Exception
    end

    # Raised when the Docdata API cannot be reached (refused, timed out, SSL failure, etc.).
    class ConnectionError < Exception
    end
  end
end
