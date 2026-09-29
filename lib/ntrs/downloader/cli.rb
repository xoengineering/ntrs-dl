module NTRS
  module Downloader
    class CLI < DL::Core::CLI
      def program = 'ntrs-dl'

      def target_name = 'NTRS_ID_OR_URL'

      # NTRS_DOWNLOAD_PATH, NTRS_RATE_LIMIT
      def env_prefix = 'NTRS'

      def default_path = File.join(Dir.home, 'Downloads', 'NTRS_Papers')

      def version = VERSION

      def user_agent = Client::USER_AGENT

      def client_for(rate_limit:, log:) = Client.new(rate_limit:, log:)

      def identifier_for(target) = Identifier.new(target)

      def archive_for(identifier, root:, client:) = Archive.new(identifier, root:, client:)
    end
  end
end
