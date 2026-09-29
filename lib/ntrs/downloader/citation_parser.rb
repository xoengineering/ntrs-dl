require 'json'

module NTRS
  module Downloader
    # Parses an NTRS citation (https://ntrs.nasa.gov/api/citations/<id>)
    class CitationParser
      BASE_URL = 'https://ntrs.nasa.gov'.freeze

      Download = Data.define :name, :original, :fulltext

      def initialize json
        @citation = JSON.parse json
      end

      def metadata
        Metadata.new(
          ntrs_id:        @citation.fetch('id').to_s,
          ntrs_url:       "#{BASE_URL}/citations/#{@citation.fetch('id')}",
          title:          @citation['title'],
          authors:        authors,
          abstract:       @citation['abstract'],
          published:      date_of(Array(@citation['publications']).first&.fetch('publicationDate', nil)),
          submitted:      date_of(@citation['submittedDate']),
          subjects:       Array(@citation['subjectCategories']),
          report_type:    @citation['stiTypeDetails'],
          center:         @citation.dig('center', 'name'),
          report_numbers: report_numbers,
          distribution:   @citation['distribution'],
          copyright:      @citation.dig('copyright', 'determinationType')
        )
      end

      def downloads
        Array(@citation['downloads']).map do |download|
          links = download.fetch 'links', {}

          Download.new(
            name:     download.fetch('name'),
            original: absolute(links['original'] || links['pdf']),
            fulltext: absolute(links['fulltext'])
          )
        end
      end

      # NASA only allows public citations to be harvested, and some list no files
      def available?
        @citation['distribution'] == 'PUBLIC' && @citation['downloadsAvailable'] == true && downloads.any?
      end

      private

      def authors
        Array(@citation['authorAffiliations']).sort_by { it['sequence'].to_i }.map do |affiliation|
          meta         = affiliation.fetch 'meta', {}
          organization = meta.dig 'organization', 'name'

          DL::Core::Author.new name: meta.dig('author', 'name'), affiliations: Array(organization)
        end
      end

      # otherReportNumbers repeats each number with a "Report Number: " label
      def report_numbers
        Array(@citation['otherReportNumbers']).map { it.delete_prefix 'Report Number: ' }.uniq
      end

      def date_of timestamp
        timestamp&.slice 0, 10
      end

      def absolute path
        path && "#{BASE_URL}#{path}"
      end
    end
  end
end
