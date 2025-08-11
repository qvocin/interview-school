class SectionSerializer < ActiveModel::Serializer
  attributes :id, :start_time, :end_time, :weekdays, :duration
  belongs_to :teacher
  belongs_to :subject
  belongs_to :classroom

  def start_time
    object.start_time.strftime("%H:%M") if object.start_time.present?
  end

  def end_time
    object.end_time.strftime("%H:%M") if object.end_time.present?
  end
end
