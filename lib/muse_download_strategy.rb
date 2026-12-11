# frozen_string_literal: true

require "cgi/escape"
require "download_strategy"
require "uri"

# Resolves Muse's expiring signed DMG URL from its public Sparkle appcast.
class MuseDownloadStrategy < CurlDownloadStrategy
  ENCLOSURE_URL_REGEX = /<enclosure\b[^>]*\burl=(?:"([^"]+)"|'([^']+)')/i

  private

  def resolve_url_basename_time_file_size(url, timeout: nil)
    @resolved_info_cache ||= {}
    return @resolved_info_cache.fetch(url) if @resolved_info_cache.include?(url)

    appcast = curl_output(url, timeout:).stdout
    enclosure_url = extract_enclosure_url(appcast)

    unless valid_enclosure_url?(enclosure_url)
      raise CurlDownloadStrategyError.new(url, "Could not resolve Muse DMG URL from Sparkle appcast.")
    end

    final_url, _, time, file_size, content_type, = super(enclosure_url, timeout:)
    basename = File.basename(URI.parse(final_url).path)

    @resolved_info_cache[url] = [final_url, basename, time, file_size, content_type, true]
  end

  def extract_enclosure_url(appcast)
    match = appcast.match(ENCLOSURE_URL_REGEX)
    raw_url = match && (match[1] || match[2])
    return if raw_url.nil?

    CGI.unescapeHTML(raw_url)
  end

  def valid_enclosure_url?(enclosure_url)
    uri = URI.parse(enclosure_url.to_s)
    return false unless uri.is_a?(URI::HTTPS)
    return false unless uri.host&.end_with?(".fbcdn.net")

    uri.path.end_with?(".dmg")
  rescue URI::InvalidURIError
    false
  end
end
