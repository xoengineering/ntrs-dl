module NTRS
  module Downloader
    # DL::Core::Client with ntrs-dl's User-Agent filled in. NTRS allows 500 requests
    # per 15 minutes. The 3-second default stays under that.
    class Client < DL::Core::Client
      SOURCE_URL = 'https://github.com/xoengineering/ntrs-dl'.freeze
      USER_AGENT = "ntrs-dl/#{VERSION} (+#{SOURCE_URL})".freeze

      def initialize log: nil, rate_limit: DEFAULT_RATE_LIMIT
        super(user_agent: USER_AGENT, log:, rate_limit:)
      end
    end
  end
end
