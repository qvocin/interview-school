
class SectionOverlapChecker
  def initialize(student, new_section)
    @student = student
    @new_section = new_section
  end

  def conflict?
    StudentCalendar.joins(:section)
                   .where(student_id: @student.id)
                   .where("sections.weekdays && ARRAY[?]::varchar[]", @new_section.weekdays)
                   .where("sections.start_time < ? AND ? < sections.end_time", @new_section.end_time, @new_section.start_time)
                   .exists?
  end
end
