module NTRS
  module Downloader
    # Synthesized from the citation metadata. NTRS has no BibTeX export.
    class Bibtex
      def initialize metadata
        @metadata = metadata
      end

      def to_s
        <<~BIBTEX
          @techreport{#{key},
            title={#{@metadata.title}},
            author={#{authors}},
            institution={#{institution}},
            year={#{year}},
            number={#{@metadata.report_numbers.first}},
            type={#{@metadata.report_type}},
            url={#{@metadata.ntrs_url}},
          }
        BIBTEX
      end

      def key
        title_word = DL::Core::Slug.new(@metadata.title).to_s.split('-').first

        "#{surname}#{year}#{title_word}"
      end

      private

      def authors
        @metadata.authors.map(&:name).join ' and '
      end

      def institution
        @metadata.authors.flat_map(&:affiliations).uniq.join ' and '
      end

      # "Schneider, L. E." and "Lynn E. Schneider" both give a lowercase surname
      def surname
        first_author = @metadata.authors.first
        return 'anonymous' if first_author.nil?

        name = first_author.name
        last = name.include?(',') ? name.split(',').first : name.split.last
        last.downcase.gsub(/[^a-z]/, '')
      end

      def year
        (@metadata.published || @metadata.submitted).to_s[0, 4]
      end
    end
  end
end
