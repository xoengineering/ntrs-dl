RSpec.describe NTRS::Downloader::Bibtex do
  let(:metadata) do
    NTRS::Downloader::CitationParser.new(File.read('spec/fixtures/http/citation-19700020471.json')).metadata
  end

  describe '#to_s' do
    it 'synthesizes a @techreport entry from the metadata' do
      expect(described_class.new(metadata).to_s).to eq <<~BIBTEX
        @techreport{schneider1970operation,
          title={Operation LION - Report for network alert during Apollo 12},
          author={Schneider, L. E.},
          institution={Lockheed Electronics Co.},
          year={1970},
          number={NASA-CR-108477},
          type={Contractor Report (CR)},
          url={https://ntrs.nasa.gov/citations/19700020471},
        }
      BIBTEX
    end
  end

  describe '#key' do
    it 'uses anonymous when there are no authors' do
      expect(described_class.new(metadata.with(authors: [])).key).to eq 'anonymous1970operation'
    end
  end
end
