module NTRS
  module Downloader
    # Field order is the reading order of the metadata sidecars.
    Metadata = Data.define(
      :ntrs_id,
      :ntrs_url,
      :title,
      :authors,
      :abstract,
      :published,
      :submitted,
      :subjects,
      :report_type,
      :center,
      :report_numbers,
      :distribution,
      :copyright
    )
  end
end
