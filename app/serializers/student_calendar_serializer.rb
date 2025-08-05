class StudentCalendarSerializer < ActiveModel::Serializer
  attributes :id
  belongs_to :section
  belongs_to :student
end
