# frozen_string_literal: true

require 'zlib'

# Prints the patient report on thermal (receipt) printers such as the EPSON TM-T20.
#
# The report page is rendered in its 80mm layout, from the same data and logic as the A4 report, captured as an
# image and sent to the printer as ESC/POS raster graphics. Every ESC/POS printer prints these without a driver, so
# the printer is added to CUPS as a raw queue, e.g. lpadmin -p EPSON -E -v socket://<printer ip>:9100 -m raw
module ThermalPrintService
  # Printable width of 80mm paper at 203 dpi
  PRINT_WIDTH = 576
  # Rows sent per raster command
  BAND_HEIGHT = 128
  # Pixels darker than this print black
  DARKNESS_THRESHOLD = 160

  ESC = "\e".b
  GS = "\x1D".b
  INITIALIZE = "#{ESC}@".b
  FEED_AND_CUT = "#{ESC}d\x04#{GS}V\x42\x00".b

  class << self
    # report_url: the patient report page in its thermal layout
    def print_report(report_url, printer_name, order_ids)
      printed = send_to_printer(escpos(screenshot(report_url)), printer_name)
      PrintoutService.track_order_prints(order_ids, printer_name) if printed
      printed
    end

    def screenshot(url)
      Grover.new(url, viewport: { width: PRINT_WIDTH, height: 800, device_scale_factor: 1 }, full_page: true).to_png
    end

    # ESC/POS commands printing the PNG image
    def escpos(png)
      rows = raster_rows(png)
      out = String.new(INITIALIZE, encoding: Encoding::BINARY)
      rows.each_slice(BAND_HEIGHT) do |band|
        # GS v 0: print raster bit image (normal density), width in bytes and height in dots
        out << "#{GS}v0\x00".b << [band.first.bytesize, band.size].pack('vv') << band.join
      end
      out << FEED_AND_CUT
    end

    private

    # One string of PRINT_WIDTH bits per image row, a set bit printing black. Blank rows at the end are dropped.
    def raster_rows(png)
      width, height, channels, pixels = decode_png(png)
      row_bytes = PRINT_WIDTH / 8
      blank = ("\x00" * row_bytes).b
      rows = Array.new(height) do |y|
        bits = Array.new(row_bytes, 0)
        line = pixels[y]
        [width, PRINT_WIDTH].min.times do |x|
          i = x * channels
          next if channels == 4 && line[i + 3] < 128
          luminance = ((line[i] * 299) + (line[i + 1] * 587) + (line[i + 2] * 114)) / 1000
          bits[x >> 3] |= (0x80 >> (x & 7)) if luminance < DARKNESS_THRESHOLD
        end
        bits.pack('C*')
      end
      rows.pop while rows.any? && rows.last == blank
      rows
    end

    # Decodes the 8-bit RGB/RGBA, non interlaced PNG screenshots Chrome takes, to one array of bytes per row
    def decode_png(png)
      raise ArgumentError, 'Not a PNG image' unless png.byteslice(0, 8) == "\x89PNG\r\n\x1A\n".b

      offset = 8
      data = +''.b
      width = height = color_type = nil
      while offset < png.bytesize
        length, type = png.byteslice(offset, 8).unpack('Na4')
        chunk = png.byteslice(offset + 8, length)
        case type
        when 'IHDR'
          width, height, depth, color_type, _compression, _filter, interlace = chunk.unpack('NNCCCCC')
          raise ArgumentError, 'Unsupported PNG' unless depth == 8 && [2, 6].include?(color_type) && interlace.zero?
        when 'IDAT' then data << chunk
        when 'IEND' then break
        end
        offset += length + 12
      end
      channels = color_type == 6 ? 4 : 3
      [width, height, channels, unfilter(Zlib::Inflate.inflate(data).bytes, width * channels, height, channels)]
    end

    # Reverses the PNG row filters (none, sub, up, average, paeth)
    def unfilter(bytes, stride, height, bpp)
      previous = Array.new(stride, 0)
      Array.new(height) do |y|
        start = y * (stride + 1)
        filter = bytes[start]
        row = bytes[start + 1, stride]
        stride.times do |i|
          left = i >= bpp ? row[i - bpp] : 0
          up = previous[i]
          row[i] = case filter
                   when 1 then row[i] + left
                   when 2 then row[i] + up
                   when 3 then row[i] + ((left + up) >> 1)
                   when 4 then row[i] + paeth(left, up, i >= bpp ? previous[i - bpp] : 0)
                   else row[i]
                   end & 0xFF
        end
        previous = row
      end
    end

    def paeth(left, up, up_left)
      estimate = left + up - up_left
      to_left = (estimate - left).abs
      to_up = (estimate - up).abs
      to_up_left = (estimate - up_left).abs
      if to_left <= to_up && to_left <= to_up_left then left
      elsif to_up <= to_up_left then up
      else up_left
      end
    end

    # Sent as is (-o raw): the commands are for the printer, not for a CUPS driver
    def send_to_printer(data, printer_name)
      Tempfile.create(%w[thermal-report .bin], binmode: true) do |file|
        file.write(data)
        file.flush
        system('lp', '-d', printer_name, '-o', 'raw', file.path, out: File::NULL, err: File::NULL) || false
      end
    end
  end
end
