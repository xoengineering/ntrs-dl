module NTRS
  module Downloader
    class NotAvailable < Error
      def initialize message = 'NTRS has no public files for this citation'
        super
      end
    end
  end
end
