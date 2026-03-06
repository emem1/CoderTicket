class Note < ActiveRecord::Base
  validates :title, presence: true
  validates :color, inclusion: { in: %w[#ffffff #fff9c4 #c8e6c9 #bbdefb #f8bbd0 #e1bee7 #ffe0b2] }

  scope :recent, -> { order(updated_at: :desc) }

  COLORS = {
    '#ffffff' => 'White',
    '#fff9c4' => 'Yellow',
    '#c8e6c9' => 'Green',
    '#bbdefb' => 'Blue',
    '#f8bbd0' => 'Pink',
    '#e1bee7' => 'Purple',
    '#ffe0b2' => 'Orange'
  }.freeze
end
