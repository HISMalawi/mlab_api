# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ThermalPrintService do
  # Builds a PNG like Chrome's screenshots, each row written with the given PNG filter
  def png(pixels, channels: 4, filters: nil)
    height = pixels.size
    width = pixels.first.size
    stride = width * channels
    previous = Array.new(stride, 0)
    raw = pixels.each_with_index.map do |row, y|
      bytes = row.flat_map { |gray| channels == 4 ? [gray, gray, gray, 255] : [gray, gray, gray] }
      filter = filters ? filters[y] : 0
      encoded = bytes.each_index.map do |i|
        left = i >= channels ? bytes[i - channels] : 0
        up = previous[i]
        up_left = i >= channels ? previous[i - channels] : 0
        predictor = case filter
                    when 1 then left
                    when 2 then up
                    when 3 then (left + up) >> 1
                    when 4 then described_class.send(:paeth, left, up, up_left)
                    else 0
                    end
        (bytes[i] - predictor) & 0xFF
      end
      previous = bytes
      [filter, *encoded].pack('C*')
    end.join
    chunk = ->(type, data) { [data.bytesize].pack('N') + type + data + [Zlib.crc32(type + data)].pack('N') }
    "\x89PNG\r\n\x1A\n".b +
      chunk.call('IHDR', [width, height, 8, channels == 4 ? 6 : 2, 0, 0, 0].pack('NNCCCCC')) +
      chunk.call('IDAT', Zlib::Deflate.deflate(raw)) + chunk.call('IEND', ''.b)
  end

  # Rows of the raster images in the ESC/POS output
  def printed_rows(data)
    rows = []
    offset = 2
    while (offset = data.index("\x1Dv0\x00".b, offset))
      width_bytes, height = data.byteslice(offset + 4, 4).unpack('vv')
      offset += 8
      height.times do
        rows << data.byteslice(offset, width_bytes).bytes
        offset += width_bytes
      end
    end
    rows
  end

  BLACK = 0
  WHITE = 255

  describe '.escpos' do
    let(:image) do
      [
        [BLACK] * 8 + [WHITE] * 8,
        [WHITE] * 8 + [BLACK] * 8,
        [100, WHITE, 200, WHITE] + [WHITE] * 12,
        [WHITE] * 16,
        [WHITE] * 16
      ]
    end

    it 'prints the image as raster graphics on the 576 dot wide paper, then cuts it' do
      data = described_class.escpos(png(image))

      expect(data).to start_with("\e@".b)
      expect(data).to end_with("\ed\x04\x1DVB\x00".b)
      rows = printed_rows(data)
      expect(rows.map(&:size).uniq).to eq([72])
      # dark pixels print, light ones do not, and the blank rows at the end are left out
      expect(rows.map { |row| row.first(2) }).to eq([[0xFF, 0x00], [0x00, 0xFF], [0x80, 0x00]])
      expect(rows.flat_map { |row| row.drop(2) }.uniq).to eq([0])
    end

    it 'reads RGB screenshots and every PNG row filter' do
      expected = printed_rows(described_class.escpos(png(image)))

      expect(printed_rows(described_class.escpos(png(image, channels: 3)))).to eq(expected)
      expect(printed_rows(described_class.escpos(png(image, filters: [1, 2, 3, 4, 2])))).to eq(expected)
    end

    it 'sends long receipts in bands the printer accepts' do
      tall = Array.new(300) { [BLACK] * 8 }
      data = described_class.escpos(png(tall))

      expect(data.scan("\x1Dv0\x00".b).size).to eq(3)
      expect(printed_rows(data).size).to eq(300)
    end

    it 'rejects anything but a PNG' do
      expect { described_class.escpos('not an image') }.to raise_error(ArgumentError)
    end
  end

  describe '.print_report' do
    let(:url) { 'http://localhost/api/v1/print_reports?client_id=1&layout=thermal' }

    before do
      allow(described_class).to receive(:screenshot).with(url).and_return(png([[BLACK] * 8]))
      allow(PrintoutService).to receive(:track_order_prints)
    end

    it 'sends the receipt to the printer as is and counts the orders as printed on it' do
      allow(described_class).to receive(:system).and_return(true)

      expect(described_class.print_report(url, 'EPSON-TM-T20', [7, 8])).to be(true)
      expect(described_class).to have_received(:system)
        .with('lp', '-d', 'EPSON-TM-T20', '-o', 'raw', kind_of(String), out: File::NULL, err: File::NULL)
      expect(PrintoutService).to have_received(:track_order_prints).with([7, 8], 'EPSON-TM-T20')
    end

    it 'does not count the orders as printed when the printer does not take the job' do
      allow(described_class).to receive(:system).and_return(nil)

      expect(described_class.print_report(url, 'EPSON-TM-T20', [7])).to be(false)
      expect(PrintoutService).not_to have_received(:track_order_prints)
    end
  end
end
