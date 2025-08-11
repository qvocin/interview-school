class Calendar::Generator
  def initialize(format:, calendar_data:)
    @generator = Calendar::FormatFactory.build(format)
    @calendar_data = calendar_data
  end

  def generate(output_path)
    @generator.generate(@calendar_data, output_path)
  end
end
