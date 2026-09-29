module NTRS
  module Downloader
    class Path
      def initialize metadata
        @metadata = metadata
      end

      def to_s
        [date_dir, subject, "#{@metadata.ntrs_id}-#{slug}"].join '/'
      end

      private

      # 1970-01-06 becomes 1970/01/06
      def date_dir
        date = @metadata.published || @metadata.submitted
        date.to_s.split('-').join '/'
      end

      # the first subject category, e.g. "Space Sciences" becomes space-sciences
      def subject
        first = @metadata.subjects.first
        return 'uncategorized' if first.nil?

        DL::Core::Slug.new(first).to_s
      end

      def slug
        DL::Core::Slug.new(@metadata.title).to_s
      end
    end
  end
end
