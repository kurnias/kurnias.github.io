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

    # Photo gallery as a "bento" grid of square cells, 3 columns wide (2 on
    # narrow screens; see the nextkyll theme, _sass/pages/_photos.scss).
    #
    # photo_tiles decides, at build time, the order of the photos and the size
    # of every tile (columns x rows) for both grids, so that the grid packs
    # without holes, the way CSS `grid-auto-flow: dense` places them:
    # - a photo whose file name starts with "hlp_" (highlight) gets a large
    #   tile: portrait 2x3, landscape 3x2 (2x1 on two columns), square 2x2;
    # - other photos get a tile close to their shape (portrait 1x2, landscape
    #   2x1, square 1x1), or another size when that fills the grid better;
    #   tiles crop with object-fit: cover, and the cost of cropping is weighed
    #   against the cost of holes;
    # - wide tiles of the same width are not stacked in the same columns
    #   (3-column grid), so landscapes alternate left and right;
    # - highlights come first and the order stays close to the file names.
    # The search is seeded (`photos_seed` in _config.yml, otherwise the set of
    # file names), so the layout is stable from build to build.
    # Each item: {"photo", "width", "height", "shape", "highlight", "alt",
    # "cols", "rows", "cols_narrow", "rows_narrow"}.
    LANDSCAPE_RATIO = 1.3
    PORTRAIT_RATIO = 0.77
    HIGHLIGHT_PREFIX = "hlp_"
    GRIDS = [3, 2].freeze # columns: wide grid, narrow grid
    # Tile sizes [columns, rows] per grid, preferred first.
    TILE_OPTIONS = {
      3 => { false => { "portrait" => [[1, 2], [1, 1]],
                        "landscape" => [[2, 1], [1, 1]],
                        "square" => [[1, 1], [2, 2], [1, 2], [2, 1]] },
             true => { "portrait" => [[2, 3]], "landscape" => [[3, 2]], "square" => [[2, 2]] } },
      2 => { false => { "portrait" => [[1, 2], [1, 1]],
                        "landscape" => [[2, 1], [1, 1]],
                        "square" => [[1, 1], [2, 2], [1, 2], [2, 1]] },
             true => { "portrait" => [[2, 3]], "landscape" => [[2, 1]], "square" => [[2, 2]] } },
    }.freeze
    COST_INNER_HOLE = 100   # empty cell above the last row
    COST_TRAILING_HOLE = 12 # empty cell in the last row
    COST_CROP = 30          # per tile, times the fraction of the photo cut off
    COST_HIGHLIGHT_POS = 2  # per position a highlight sits from the top
    COST_MOVED = 0.2        # per position a photo moved from file-name order
    COST_STACKED = 20       # per pair of same-width wide tiles stacked in the same
                            # columns (3-column grid): keeps landscapes zigzagging
                            # left and right instead of piling up in one column

    def photo_tiles(files, seed = nil)
      items = Array(files).map do |file|
        rel = (file.is_a?(Jekyll::StaticFile) ? file.relative_path : file["path"]).to_s
        w, h = image_size(rel) || [1, 1]
        ratio = w.to_f / h
        base = File.basename(rel, ".*")
        highlight = base.downcase.start_with?(HIGHLIGHT_PREFIX)
        base = base[HIGHLIGHT_PREFIX.length..] if highlight
        shape = if ratio >= LANDSCAPE_RATIO then "landscape"
                elsif ratio <= PORTRAIT_RATIO then "portrait"
                else "square" end
        { "photo" => file, "path" => rel, "width" => w, "height" => h, "ratio" => ratio,
          "shape" => shape, "highlight" => highlight, "alt" => base.tr("-_", "  ").strip }
      end
      return [] if items.empty?

      seed = items.map { |i| i["path"] }.join("\n") if seed.nil? || seed.to_s.empty?
      rng = Random.new(Zlib.crc32(seed.to_s))
      order, choice = tile_search(items, rng)
      order.map do |i|
        (cols, rows), (cols_n, rows_n) = GRIDS.map { |g| tile_options(items[i], g)[choice[g][i]] }
        items[i].merge("cols" => cols, "rows" => rows, "cols_narrow" => cols_n, "rows_narrow" => rows_n)
      end
    end

    private

    def tile_options(item, cols)
      TILE_OPTIONS[cols][item["highlight"]][item["shape"]]
    end

    # Hill climbing from a few seeded starts. State: order (item indexes) and,
    # per grid, the chosen tile option of every item. Moves: swap two photos,
    # or pick another tile option for one photo in one grid.
    def tile_search(items, rng)
      n = items.size
      starts = [(0...n).sort_by { |i| [items[i]["highlight"] ? 0 : 1, i] }]
      [3, 240 / n].max.times { starts << (0...n).to_a.shuffle(random: rng) }
      best = nil
      starts.each do |order|
        state = [order, GRIDS.to_h { |g| [g, Array.new(n, 0)] }]
        cost = tile_cost(items, *state)
        loop do
          moves = (0...n).to_a.combination(2).map { |a, b| [:swap, a, b] }
          GRIDS.each do |g|
            n.times do |i|
              tile_options(items[i], g).size.times { |k| moves << [:tile, g, i, k] if k != state[1][g][i] }
            end
          end
          better = nil
          moves.shuffle(random: rng).each do |move|
            trial = tile_apply(state, move)
            trial_cost = tile_cost(items, *trial)
            next unless trial_cost < cost

            better = trial
            cost = trial_cost
          end
          break unless better

          state = better
        end
        best = [cost, state] if best.nil? || cost < best[0]
      end
      best[1]
    end

    def tile_apply(state, move)
      order, choice = state
      if move[0] == :swap
        order = order.dup
        order[move[1]], order[move[2]] = order[move[2]], order[move[1]]
      else
        _, g, i, k = move
        choice = choice.merge(g => choice[g].dup.tap { |c| c[i] = k })
      end
      [order, choice]
    end

    def tile_cost(items, order, choice)
      cost = 0.0
      GRIDS.each do |g|
        inner, trailing, stacked = tile_layout(order.map { |i| tile_options(items[i], g)[choice[g][i]] }, g)
        cost += inner * COST_INNER_HOLE + trailing * COST_TRAILING_HOLE
        # On two columns every landscape is full width, so stacking is unavoidable there.
        cost += stacked * COST_STACKED if g == GRIDS.first
        items.each_with_index do |item, i|
          w, h = tile_options(item, g)[choice[g][i]]
          tile = w.to_f / h
          cost += COST_CROP * (1 - [tile / item["ratio"], item["ratio"] / tile].min)
        end
      end
      order.each_with_index do |i, pos|
        cost += COST_HIGHLIGHT_POS * pos if items[i]["highlight"]
        cost += COST_MOVED * (pos - i).abs
      end
      cost
    end

    # Places tiles like CSS grid dense auto-placement (row by row, first spot
    # that fits) and returns [empty cells above the last row, empty cells in
    # it, pairs of wide tiles (2+ columns) of the same width stacked directly
    # on top of each other in the same columns].
    def tile_layout(spans, cols)
      taken = []
      placed = []
      spans.each do |w, h|
        w = [w, cols].min
        row = 0
        loop do
          col = (0..cols - w).find do |c|
            (row...row + h).all? { |r| (c...c + w).none? { |cc| taken[r] && taken[r][cc] } }
          end
          if col
            placed << [row, col, w, h]
            (row...row + h).each do |r|
              taken[r] ||= Array.new(cols, false)
              (col...col + w).each { |cc| taken[r][cc] = true }
            end
            break
          end
          row += 1
        end
      end
      return [0, 0, 0] if taken.empty?

      last = taken.size - 1
      inner = (0...last).sum { |r| (taken[r] || Array.new(cols, false)).count(false) }
      stacked = placed.combination(2).count do |a, b|
        top, bottom = a[0] < b[0] ? [a, b] : [b, a]
        top[2] >= 2 && top[1] == bottom[1] && top[2] == bottom[2] && top[0] + top[3] == bottom[0]
      end
      [inner, taken[last].count(false), stacked]
    end
  end
end

Liquid::Template.register_filter(Jekyll::ImageSizeFilter)
