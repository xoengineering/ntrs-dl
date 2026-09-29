require 'uri'

module NTRS
  module Downloader
    # An NTRS citation ID: eleven digits, starting with a year (19700020471).
    class Identifier
      class Invalid < Error; end

      ID   = /\A\d{11}\z/
      PATH = %r{\A(?:/api)?/citations/(\d{11})(?:/|\z)}

      attr_reader :id, :input

      def initialize input
        @input = input
        @id    = parse input.to_s.strip
        raise Invalid, "not an NTRS identifier: #{input}" if @id.nil?
      end

      def to_s = id

      private

      def parse text
        return text if ID.match? text

        uri = URI.parse(text.include?('://') ? text : "https://#{text}")
        return unless uri.host == 'ntrs.nasa.gov'

        PATH.match(uri.path.to_s)&.captures&.first
      rescue URI::InvalidURIError
        nil
      end
    end
  end
end
