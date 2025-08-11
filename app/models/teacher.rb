class Teacher < ApplicationRecord
  has_many :sections, dependent: :destroy

  validates :first_name, :last_name, presence: true
end
