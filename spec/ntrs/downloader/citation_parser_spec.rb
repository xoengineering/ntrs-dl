RSpec.describe NTRS::Downloader::CitationParser do
  let(:json)   { File.read 'spec/fixtures/http/citation-19700020471.json' }
  let(:parser) { described_class.new json }

  describe '#metadata' do
    let(:metadata) { parser.metadata }

    it 'extracts the ID and citation URL' do
      expect(metadata.ntrs_id).to  eq '19700020471'
      expect(metadata.ntrs_url).to eq 'https://ntrs.nasa.gov/citations/19700020471'
    end

    it 'extracts the title and abstract' do
      expect(metadata.title).to    eq 'Operation LION - Report for network alert during Apollo 12'
      expect(metadata.abstract).to start_with 'Lunar International Observers Network transcript'
    end

    it 'extracts authors with their organizations as affiliations' do
      expect(metadata.authors).to eq [
        DL::Core::Author.new(name: 'Schneider, L. E.', affiliations: ['Lockheed Electronics Co.'])
      ]
    end

    it 'extracts the publication and submission dates' do
      expect(metadata.published).to eq '1970-01-06'
      expect(metadata.submitted).to eq '2013-08-05'
    end

    it 'extracts the subjects, report type, center, and report numbers' do
      expect(metadata.subjects).to       eq ['Space Sciences']
      expect(metadata.report_type).to    eq 'Contractor Report (CR)'
      expect(metadata.center).to         eq 'Legacy CDMS'
      expect(metadata.report_numbers).to eq ['NASA-CR-108477']
    end

    it 'extracts the distribution and copyright determination' do
      expect(metadata.distribution).to eq 'PUBLIC'
      expect(metadata.copyright).to    eq 'GOV_PUBLIC_USE_PERMITTED'
    end
  end

  describe '#downloads' do
    it 'lists each file with its absolute original and fulltext URLs' do
      expect(parser.downloads).to eq [
        NTRS::Downloader::CitationParser::Download.new(
          name:     '19700020471.pdf',
          original: 'https://ntrs.nasa.gov/api/citations/19700020471/downloads/19700020471.pdf',
          fulltext: 'https://ntrs.nasa.gov/api/citations/19700020471/downloads/19700020471.txt'
        )
      ]
    end

    it 'is empty for a citation with no files' do
      parser = described_class.new File.read('spec/fixtures/http/citation-19670009663.json')

      expect(parser.downloads).to eq []
    end
  end

  describe '#available?' do
    it 'is true for a public citation with files' do
      expect(parser).to be_available
    end

    it 'is false when NTRS lists no files' do
      expect(described_class.new(File.read('spec/fixtures/http/citation-19670009663.json'))).not_to be_available
    end

    it 'is false when the citation is not public' do
      restricted = JSON.parse(json).merge('distribution' => 'NASA_ONLY')

      expect(described_class.new(JSON.generate(restricted))).not_to be_available
    end
  end
end
