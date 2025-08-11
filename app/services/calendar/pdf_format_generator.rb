
class Calendar::PdfFormatGenerator
  def generate(calendar_data, output_path)
    Prawn::Document.generate(output_path) do |pdf|
      pdf.text "Student Calendar", size: 24, style: :bold, align: :center
      pdf.move_down 20

      table_data = [ [ "Subject", "Weekdays", "Start Time", "End Time", "Teacher", "Classroom" ] ]
      calendar_data.each do |calendar|
        section = calendar.section

        table_data << [
          section.subject.name,
          section.weekdays.join(", "),
          section.start_time.strftime("%H:%M:%S"),
          section.end_time.strftime("%H:%M:%S"),
          section.teacher.last_name,
          section.classroom.name
        ]
      end

      pdf.table(table_data, header: true, row_colors: [ "F0F0F0", "FFFFFF" ])
    end
  end
end
