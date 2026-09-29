RSpec.describe NTRS::Downloader::Identifier do
  describe '.new' do
    [
      '19700020471',
      ' 19700020471 ',
      'https://ntrs.nasa.gov/citations/19700020471',
      'ntrs.nasa.gov/citations/19700020471',
      'https://ntrs.nasa.gov/api/citations/19700020471',
      'https://ntrs.nasa.gov/api/citations/19700020471/downloads/19700020471.pdf'
    ].each do |input|
      it "parses #{input.inspect}" do
        expect(described_class.new(input).id).to eq '19700020471'
      end
    end

    [nil, '', 'not an id', '1970002047', 'https://example.com/citations/19700020471'].each do |input|
      it "rejects #{input.inspect}" do
        expect { described_class.new input }.to raise_error described_class::Invalid
      end
    end

    it 'names the input in the error message' do
      expect { described_class.new 'not an id' }
        .to raise_error described_class::Invalid, 'not an NTRS identifier: not an id'
    end
  end

  describe '#to_s' do
    it 'is the ID' do
      expect(described_class.new('https://ntrs.nasa.gov/citations/19700020471').to_s).to eq '19700020471'
    end
  end
end
