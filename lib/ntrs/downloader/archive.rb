require 'fileutils'

module NTRS
  module Downloader
    class Archive
      def initialize identifier, root:, client: Client.new
        @identifier = identifier
        @root       = root
        @client     = client
      end

      # Downloads into <paper>.partial/ and
      # renames it into place only once everything succeeded.
      # An existing paper folder is always complete and is skipped.
      def run
        raise NotAvailable unless parser.available?
        return paper_dir if Dir.exist? paper_dir

        FileUtils.rm_rf staging_dir
        FileUtils.mkdir_p staging_dir

        download_files
        write_citation
        write_sidecars

        File.rename staging_dir, paper_dir
        paper_dir
      end

      private

      def citation
        @citation ||= fetch_citation
      end

      def fetch_citation
        @client.get("https://ntrs.nasa.gov/api/citations/#{@identifier}").to_s
      rescue DL::Core::HTTPError => e
        raise PaperNotFound if e.status == 404

        raise
      end

      def parser
        @parser ||= CitationParser.new citation
      end

      def metadata
        @metadata ||= parser.metadata
      end

      def paper_dir
        @paper_dir ||= File.join @root, Path.new(metadata).to_s
      end

      # a sibling of paper_dir, so the rename is a single atomic step
      def staging_dir
        "#{paper_dir}.partial"
      end

      # each file under its NTRS name, plus its plaintext when NTRS has it.
      # File.basename keeps a name from the JSON from pointing outside the folder.
      def download_files
        parser.downloads.each do |download|
          File.binwrite File.join(staging_dir, File.basename(download.name)), @client.get(download.original).to_s
          download_fulltext download
        end
      end

      def download_fulltext download
        return if download.fulltext.nil?

        text_name = "#{File.basename(download.name, '.*')}.txt"
        File.write File.join(staging_dir, text_name), @client.get(download.fulltext).to_s
      rescue DL::Core::HTTPError => e
        raise unless e.status == 404
      end

      # NTRS's own citation record, verbatim
      def write_citation
        File.write File.join(staging_dir, 'ntrs.json'), citation
      end

      def write_sidecars
        body = MarkdownBody.new(metadata).to_s
        key  = Bibtex.new(metadata).key

        DL::Core::Sidecar::Markdown.new(metadata, body:, extras: { bibtex_key: key }).write to: staging_dir
        DL::Core::Sidecar::YAML.new(metadata).write to: staging_dir
        DL::Core::Sidecar::JSON.new(metadata).write to: staging_dir
        File.write File.join(staging_dir, 'metadata.bib'), Bibtex.new(metadata).to_s
      end
    end
  end
end
