class Post < ApplicationRecord
  enum :status, { draft: 0, published: 1, archived: 2 }

  validates :title, :body, presence: true
  validates :slug, presence: true, uniqueness: true

  before_validation :generate_slug, if: -> { slug.blank? && title.present? }

  scope :recent, -> { order(published_at: :desc, created_at: :desc) }
  scope :published, -> { where(status: :published) }
  scope :drafts, -> { where(status: :draft) }

  def publish!
    update!(status: :published, published_at: Time.current)
  end

  def published?
    status == "published"
  end

  def draft?
    status == "draft"
  end

  # Returns a plain-text excerpt of the body, truncated to the given length.
  def excerpt(length = 140)
    plain = ActionView::Base.full_sanitizer.sanitize(body.to_s).squish
    plain.truncate(length)
  end

  def word_count
    ActionView::Base.full_sanitizer.sanitize(body.to_s).scan(/\w+/).size
  end

  # Estimate reading time in minutes (rounded up).
  def reading_time_minutes(wpm = 200)
    (word_count / wpm.to_f).ceil
  end

  # Use slug in URLs
  def to_param
    slug
  end

  private

  def generate_slug
    base = title.to_s.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/^-|-$/, "")
    candidate = base
    n = 2
    while self.class.exists?(slug: candidate)
      candidate = "#{base}-#{n}"
      n += 1
    end
    self.slug = candidate
  end
end

