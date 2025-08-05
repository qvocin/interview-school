class Student < ApplicationRecord
  has_many :student_calendars, dependent: :destroy
  has_many :sections, through: :student_calendars

  validates :first_name, :last_name, presence: true
end
