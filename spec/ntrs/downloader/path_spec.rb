RSpec.describe NTRS::Downloader::Path do
  let(:metadata) do
    NTRS::Downloader::CitationParser.new(File.read('spec/fixtures/http/citation-19700020471.json')).metadata
  end

  describe '#to_s' do
    it 'is YYYY/MM/DD/<subject>/<ntrs-id>-<slug>' do
      expect(described_class.new(metadata).to_s)
        .to eq '1970/01/06/space-sciences/19700020471-operation-lion-report-for-network-alert-during-apollo-12'
    end

    it 'falls back to the submission date when there is no publication date' do
      expect(described_class.new(metadata.with(published: nil)).to_s).to start_with '2013/08/05/space-sciences/'
    end

    it 'uses uncategorized when there is no subject' do
      expect(described_class.new(metadata.with(subjects: [])).to_s).to start_with '1970/01/06/uncategorized/'
    end
  end
end
