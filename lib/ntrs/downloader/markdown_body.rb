module NTRS
  module Downloader
    # The body of metadata.md. NASA asks harvesters to cite NASA STI Compliance and
    # Distribution Services as the source, and to share the citation URL.
    class MarkdownBody
      def initialize metadata
        @metadata = metadata
      end

      def to_s
        <<~MARKDOWN

          # #{@metadata.title}

          #{authors_list}

          - Published: #{@metadata.published || @metadata.submitted}
          - Report type: #{@metadata.report_type}
          - Subjects: #{@metadata.subjects.join ', '}
          - NTRS: [#{@metadata.ntrs_id}](#{@metadata.ntrs_url})

          ## Abstract

          #{@metadata.abstract}

          Source: NASA STI Compliance and Distribution Services, via the NASA Technical Reports Server.
        MARKDOWN
      end

      private

      def authors_list
        @metadata.authors.map { |author| "- #{author_line author}" }.join "\n"
      end

      def author_line author
        return author.name if author.affiliations.empty?

        "#{author.name} (#{author.affiliations.join '; '})"
      end
    end
  end
end
