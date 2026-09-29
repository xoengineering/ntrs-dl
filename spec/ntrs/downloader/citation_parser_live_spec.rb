# Opt-in drift check against the real NTRS API: `NTRS_LIVE=1 script/test`.
# Fetches each citation that has a recorded fixture and expects it to parse into
# the same Metadata as the fixture. A failure means NTRS's API output changed and
# the fixture needs re-recording.
RSpec.describe NTRS::Downloader::CitationParser, :live do
  around do |example|
    WebMock.allow_net_connect!
    example.run
  ensure
    WebMock.disable_net_connect! allow_localhost: true
  end

  let(:client) { NTRS::Downloader::Client.new }

  it 'parses the live NTRS citations the same as each recorded fixture' do
    aggregate_failures do
      Dir.glob('spec/fixtures/http/citation-*.json').each do |path|
        ntrs_id  = File.basename(path, '.json').delete_prefix('citation-')
        response = client.get "https://ntrs.nasa.gov/api/citations/#{ntrs_id}"

        live     = described_class.new(response.to_s).metadata
        recorded = described_class.new(File.read(path)).metadata

        expect(live).to eq(recorded), "#{ntrs_id} drifted from #{path}"
      end
    end
  end
end
