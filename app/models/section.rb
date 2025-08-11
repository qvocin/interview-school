class Section < ApplicationRecord
  belongs_to :teacher
  belongs_to :subject
  belongs_to :classroom

  has_many :student_calendars, dependent: :destroy
  has_many :students, through: :student_calendars

  validates :start_time, :end_time, :weekdays, presence: true
  validates :duration, presence: true, inclusion: { in: [ 50, 80 ] }

  validate :weekdays_format
  validate :start_and_end_times_within_allowed_range

  private

  def weekdays_format
    valid_days = %w[Mon Tue Wed Thu Fri]
    if weekdays.any? { |day| !valid_days.include?(day) }
      errors.add(:weekdays, "must be a valid days format (e.g., Mon,Wed,Fri)")
    end
  end

  def start_and_end_times_within_allowed_range
    return if start_time.blank? || end_time.blank?

    errors.add(:end_time, "must be after start time") if end_time <= start_time

    earliest = Time.zone.parse("07:30").seconds_since_midnight
    latest   = Time.zone.parse("22:00").seconds_since_midnight

    if start_time.seconds_since_midnight < earliest
      errors.add(:start_time, "must be at or after 7:30 AM")
    end

    if end_time.seconds_since_midnight > latest
      errors.add(:end_time, "must be at or before 10:00 PM")
    end
  end
end
