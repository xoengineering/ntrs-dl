require 'tmpdir'

# Option parsing, --input, and error reporting are specified in dl-core.
RSpec.describe NTRS::Downloader::CLI do
  let(:stdout) { StringIO.new }
  let(:stderr) { StringIO.new }

  before do
    stub_request(:get, 'https://ntrs.nasa.gov/api/citations/19700020471')
      .to_return(status: 200, body: File.read('spec/fixtures/http/citation-19700020471.json'))
    stub_request(:get, 'https://ntrs.nasa.gov/api/citations/19700020471/downloads/19700020471.pdf')
      .to_return(status: 200, body: File.binread('spec/fixtures/http/pdf-19700020471.pdf'))
    stub_request(:get, 'https://ntrs.nasa.gov/api/citations/19700020471/downloads/19700020471.txt')
      .to_return(status: 200, body: File.read('spec/fixtures/http/text-19700020471.txt'))
    stub_request(:get, 'https://ntrs.nasa.gov/api/citations/19670009663')
      .to_return(status: 200, body: File.read('spec/fixtures/http/citation-19670009663.json'))
  end

  def run_with arguments
    described_class.new(arguments, stderr:, stdout:).run
  end

  it 'archives an NTRS citation URL and prints its folder' do
    Dir.mktmpdir do |root|
      status = run_with ['-p', root, '--rate-limit', '0', 'https://ntrs.nasa.gov/citations/19700020471']

      expect(status).to eq 0
      expect(stdout.string).to include '19700020471-operation-lion'
    end
  end

  it 'reports a citation with no public files and exits non-zero' do
    Dir.mktmpdir do |root|
      expect(run_with(['-p', root, '--rate-limit', '0', '19670009663'])).to eq 1
      expect(stderr.string).to eq "19670009663: #{NTRS::Downloader::NotAvailable.new.message}\n"
    end
  end

  it "uses ntrs-dl's usage line and version" do
    run_with ['-h']
    run_with ['--version']

    expect(stdout.string).to start_with 'Usage: ntrs-dl [options] <NTRS_ID_OR_URL>'
    expect(stdout.string).to end_with "#{NTRS::Downloader::VERSION}\n"
  end
end
