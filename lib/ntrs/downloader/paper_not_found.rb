module NTRS
  module Downloader
    class PaperNotFound < Error
      def initialize message = 'no such citation on NTRS'
        super
      end
    end
  end
end
