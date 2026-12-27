# frozen_string_literal: true

require "zlib"

# Liquid filter `image_size`: returns [width, height] of a local image as it is
# displayed (JPEG EXIF orientation applied), or nil if the size cannot be read.
#
#   {% assign size = photo.path | image_size %}
#
# Pure Ruby, no gems: reads only the headers of JPEG, PNG, GIF and WebP files.
# Results are cached per path and mtime for the duration of the build.
module ImageSize
  CACHE = {}

  module_function

  def read(path)
    key = [path, File.mtime(path).to_i]
    return CACHE[key] if CACHE.key?(key)

    CACHE[key] = File.open(path, "rb") { |f| detect(f) }
  rescue StandardError
    nil
  end

  def detect(f)
    head = f.read(32) || ""
    f.rewind
    if head.start_with?("\xFF\xD8".b)
      jpeg(f)
    elsif head.start_with?("\x89PNG".b)
      head[16, 8].unpack("NN")
    elsif head.start_with?("GIF8")
      head[6, 4].unpack("vv")
    elsif head[0, 4] == "RIFF" && head[8, 4] == "WEBP"
      webp(f)
    end
  end

  def jpeg(f)
    f.seek(2)
    orientation = 1
    loop do
      marker = f.read(2)
      return nil unless marker && marker.getbyte(0) == 0xFF

      type = marker.getbyte(1)
      next f.seek(-1, IO::SEEK_CUR) if type == 0xFF # fill byte
      next if type.between?(0xD0, 0xD9) || type == 0x01 # markers without length

      len = f.read(2).unpack1("n")
      if type == 0xE1
        orientation = exif_orientation(f.read(len - 2)) || orientation
      elsif (0xC0..0xCF).cover?(type) && ![0xC4, 0xC8, 0xCC].include?(type)
        h, w = f.read(5).unpack("xnn")
        return orientation.between?(5, 8) ? [h, w] : [w, h]
      else
        f.seek(len - 2, IO::SEEK_CUR)
      end
    end
  end

  def exif_orientation(data)
    return nil unless data&.start_with?("Exif\0\0".b)

    tiff = data[6..]
    fmt = tiff[0, 2] == "II" ? "v" : "n"
    long = fmt == "v" ? "V" : "N"
    ifd = tiff[4, 4].unpack1(long)
    count = tiff[ifd, 2].unpack1(fmt)
    count.times do |i|
      entry = tiff[ifd + 2 + i * 12, 12]
      return entry[8, 2].unpack1(fmt) if entry && entry[0, 2].unpack1(fmt) == 0x0112
    end
    nil
  rescue StandardError
    nil
  end

  def webp(f)
    f.seek(12)
    chunk = f.read(4)
    data = f.read(26) || ""
    case chunk
    when "VP8X"
      w = data[8, 3].unpack("C3").each_with_index.sum { |b, i| b << (8 * i) } + 1
      h = data[11, 3].unpack("C3").each_with_index.sum { |b, i| b << (8 * i) } + 1
      [w, h]
    when "VP8 "
      w, h = data[10, 4].unpack("vv")
      [w & 0x3FFF, h & 0x3FFF]
    when "VP8L"
      bits = data[5, 4].unpack1("V")
      [(bits & 0x3FFF) + 1, ((bits >> 14) & 0x3FFF) + 1]
    end
  end
end

module Jekyll
  module ImageSizeFilter
    def image_size(path)
      return nil if path.nil? || path.to_s.empty?

      site = @context.registers[:site]
      full = File.join(site.source, path.to_s.sub(%r{\A/}, ""))
      File.file?(full) ? ImageSize.read(full) : nil
    end

    # Groups photos (static files) into gallery rows, keeping their order as
    # far as possible:
    # - one or two landscape photos (width/height >= WIDE_RATIO), picked at
    #   random, are "featured": each gets a row of its own, two columns wide
    #   (how many also depends on keeping the remaining count even);
    # - every other photo, landscape or not, is paired two per row; a photo
    #   waiting for its partner is not flushed by a featured row, so no row is
    #   left half empty except, at most, the last one.
    # The pick is seeded, so the layout only changes when the seed does:
    # `photos_seed` in _config.yml if set, otherwise the set of file names
    # (adding or removing a photo reshuffles it).
    # Each item: {"photo" => file, "width", "height", "ratio", "wide"}.
    # Photos whose size cannot be read are treated as square.
    WIDE_RATIO = 1.3

    def photo_rows(files, seed = nil)
      items = Array(files).map do |file|
        rel = file.is_a?(Jekyll::StaticFile) ? file.relative_path : file["path"]
        w, h = image_size(rel) || [1, 1]
        { "photo" => file, "path" => rel.to_s, "width" => w, "height" => h,
          "ratio" => (w.to_f / h).round(4), "wide" => false }
      end

      seed = Zlib.crc32(items.map { |i| i["path"] }.join("\n")) if seed.nil? || seed.to_s.empty?
      rng = Random.new(Zlib.crc32(seed.to_s))
      landscape = items.select { |i| i["ratio"] >= WIDE_RATIO }
      # One or two featured photos, at random; but if the other count would
      # leave the rest pairing up evenly (no half-empty last row), take that.
      count = [1 + rng.rand(2), landscape.size].min
      other = 3 - count
      count = other if (items.size - count).odd? && other <= landscape.size
      landscape.sample(count, random: rng).each { |i| i["wide"] = true }

      rows = []
      pending = nil
      items.each do |item|
        if item["wide"]
          rows << [item]
        elsif pending
          rows << [pending, item]
          pending = nil
        else
          pending = item
        end
      end
      rows << [pending] if pending
      rows
    end
  end
end

Liquid::Template.register_filter(Jekyll::ImageSizeFilter)
