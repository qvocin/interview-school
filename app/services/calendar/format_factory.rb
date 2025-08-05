class Calendar::FormatFactory
  def self.build(format)
    case format.to_sym
    when :pdf
      Calendar::PdfFormatGenerator.new
    else
      raise ArgumentError, "Unsupported format: #{format}"
    end
  end
end
