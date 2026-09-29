require 'tmpdir'

RSpec.describe NTRS::Downloader::Archive do
  let(:client)     { NTRS::Downloader::Client.new(rate_limit: 0) }
  let(:identifier) { NTRS::Downloader::Identifier.new '19700020471' }
  let(:paper_dir)  { '1970/01/06/space-sciences/19700020471-operation-lion-report-for-network-alert-during-apollo-12' }

  let(:citation_url) { 'https://ntrs.nasa.gov/api/citations/19700020471' }
  let(:pdf_url)      { 'https://ntrs.nasa.gov/api/citations/19700020471/downloads/19700020471.pdf' }
  let(:text_url)     { 'https://ntrs.nasa.gov/api/citations/19700020471/downloads/19700020471.txt' }
  let(:citation)     { File.read 'spec/fixtures/http/citation-19700020471.json' }
  let(:pdf)          { File.binread 'spec/fixtures/http/pdf-19700020471.pdf' }
  let(:text)         { File.read 'spec/fixtures/http/text-19700020471.txt' }

  before do
    stub_request(:get, citation_url).to_return(status: 200, body: citation)
    stub_request(:get, pdf_url).to_return(status: 200, body: pdf)
    stub_request(:get, text_url).to_return(status: 200, body: text)
  end

  def run_in root, input = identifier
    described_class.new(input, root: root, client: client).run
  end

  describe '#run' do
    it 'writes the PDF, its plaintext, the citation JSON, and four sidecars' do
      Dir.mktmpdir do |root|
        dir = run_in root

        expect(dir).to eq File.join(root, paper_dir)
        expect(File.binread(File.join(dir, '19700020471.pdf'))).to eq pdf
        expect(File.read(File.join(dir, '19700020471.txt'))).to    eq text
        expect(File.read(File.join(dir, 'ntrs.json'))).to          eq citation
        %w[metadata.md metadata.yaml metadata.json metadata.bib].each do |name|
          expect(File).to exist File.join(dir, name)
        end
      end
    end

    it 'credits NASA STI and links the citation URL in the Markdown body' do
      Dir.mktmpdir do |root|
        markdown = File.read File.join(run_in(root), 'metadata.md')

        expect(markdown).to include 'NASA STI Compliance and Distribution Services'
        expect(markdown).to include 'https://ntrs.nasa.gov/citations/19700020471'
      end
    end

    it 'skips a citation already archived' do
      Dir.mktmpdir do |root|
        run_in root
        run_in root

        expect(WebMock).to have_requested(:get, pdf_url).once
      end
    end

    context 'when NTRS has no plaintext for the file' do
      before { stub_request(:get, text_url).to_return(status: 404) }

      it 'archives the rest' do
        Dir.mktmpdir do |root|
          dir = run_in root

          expect(File).to     exist File.join(dir, '19700020471.pdf')
          expect(File).not_to exist File.join(dir, '19700020471.txt')
        end
      end
    end

    context 'when the citation has no files to download' do
      before do
        stub_request(:get, 'https://ntrs.nasa.gov/api/citations/19670009663')
          .to_return(status: 200, body: File.read('spec/fixtures/http/citation-19670009663.json'))
      end

      it 'raises NotAvailable and writes nothing' do
        Dir.mktmpdir do |root|
          expect { run_in root, NTRS::Downloader::Identifier.new('19670009663') }
            .to raise_error NTRS::Downloader::NotAvailable
          expect(Dir.children(root)).to be_empty
        end
      end
    end

    context 'when NTRS has no such citation' do
      before { stub_request(:get, 'https://ntrs.nasa.gov/api/citations/19999999999').to_return(status: 404) }

      it 'raises PaperNotFound' do
        Dir.mktmpdir do |root|
          expect { run_in root, NTRS::Downloader::Identifier.new('19999999999') }
            .to raise_error NTRS::Downloader::PaperNotFound
        end
      end
    end

    context 'when a download fails partway' do
      before { stub_request(:get, pdf_url).to_return(status: 500) }

      it 'leaves no paper folder, so it is not mistaken for archived' do
        Dir.mktmpdir do |root|
          expect { run_in root }.to raise_error DL::Core::HTTPError
          expect(File).not_to exist File.join(root, paper_dir)
        end
      end
    end
  end
end
