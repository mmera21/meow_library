require "open-uri"
require "json"

USER_AGENT = "MeowLibrary student project (github.com/mmera21)".freeze
BOOKS_PER_GENRE = 20

# Our genre name => Open Library subject
GENRES = {
  "Fiction"     => "fiction",
  "Non-Fiction" => "history",
  "Science"     => "science",
  "Children"    => "children",
  "Cooking"     => "cooking",
  "Self Help"   => "self-help"
}.freeze

SEED_LOG = ActiveSupport::Logger.new($stdout)
SEED_LOG.formatter = proc { |_severity, _time, _progname, message| "#{message}\n" }

# Helpers ----------

def download(url)
  URI.parse(url).open("User-Agent" => USER_AGENT)
end

def fetch_json(url)
  JSON.parse(download(url).read)
rescue StandardError => e
  SEED_LOG.warn "  ! Could not load #{url}: #{e.message}"
  nil
end

# The description can come as a String or as { "type": ..., "value": "..." }
def work_description(work_key)
  data = fetch_json("https://openlibrary.org#{work_key}.json")
  return nil if data.nil?

  text = data["description"]
  text = text["value"] if text.is_a?(Hash)
  return nil if text.blank?

  text.split("----------").first.strip.truncate(1500)
end

def usable_work?(work)
  work.dig("authors", 0, "name").present? && work["cover_id"].present?
end

def random_price_attributes
  price = rand(12..34) + 0.99
  on_sale = rand < 0.2
  { price: price, on_sale: on_sale, sale_price: on_sale ? (price * 0.8).round(2) : nil }
end

def book_attributes(work, description)
  created_at = rand(5..120).days.ago
  {
    title:       work["title"].truncate(255),
    author:      work.dig("authors", 0, "name"),
    description: description,
    cover_id:    work["cover_id"],
    created_at:  created_at,
    updated_at:  created_at
  }.merge(random_price_attributes)
end

# Creates the book the first time we see it. Returns nil when it has no real description.
def find_or_create_book(work)
  product = Product.find_or_initialize_by(open_library_key: work["key"])
  return product if product.persisted?

  description = work_description(work["key"])
  return nil if description.blank?

  product.update!(book_attributes(work, description))
  product
end

#  Provinces (2026 tax rates) ----------
SEED_LOG.info "Seeding provinces..."
[
  ["Alberta", "AB", 0.05, 0, 0],
  ["British Columbia", "BC", 0.05, 0.07, 0],
  ["Manitoba", "MB", 0.05, 0.07, 0],
  ["New Brunswick", "NB", 0, 0, 0.15],
  ["Newfoundland and Labrador", "NL", 0, 0, 0.15],
  ["Northwest Territories", "NT", 0.05, 0, 0],
  ["Nova Scotia", "NS", 0, 0, 0.14],
  ["Nunavut", "NU", 0.05, 0, 0],
  ["Ontario", "ON", 0, 0, 0.13],
  ["Prince Edward Island", "PE", 0, 0, 0.15],
  ["Quebec", "QC", 0.05, 0.09975, 0],
  ["Saskatchewan", "SK", 0.05, 0.06, 0],
  ["Yukon", "YT", 0.05, 0, 0]
].each do |name, code, gst, pst, hst|
  province = Province.find_or_initialize_by(code: code)
  province.update!(name: name, gst_rate: gst, pst_rate: pst, hst_rate: hst)
end

#  About and Contact pages ----------
SEED_LOG.info "Seeding pages..."
Page.find_or_create_by!(slug: "about") do |page|
  page.title = "About Meow Library"
  page.content = <<~TEXT.squish
    Meow Library is a cat friendly independent bookstore in Osborne Village, Winnipeg.
    Since 2009 our team of eight book lovers, and our resident cats Frutilla and Mango,
    have helped readers find their next favourite book.
  TEXT
end
Page.find_or_create_by!(slug: "contact") do |page|
  page.title = "Contact Us"
  page.content = <<~TEXT.squish
    Visit us in Osborne Village, Winnipeg MB. Email hello@meowlibrary.ca
    or call (204) 555-0142. Open every day from 10 am to 8 pm.
  TEXT
end

# Categories and products from Open Library ----------
GENRES.each do |genre_name, subject|
  category = Category.find_or_create_by!(name: genre_name)
  data = fetch_json("https://openlibrary.org/subjects/#{subject}.json?limit=50") || {}
  works = data.fetch("works", []).select { |work| usable_work?(work) }

  books = works.lazy.filter_map { |work| find_or_create_book(work) }.first(BOOKS_PER_GENRE)
  books.each { |book| book.categories << category unless book.categories.include?(category) }
  SEED_LOG.info "Seeding #{genre_name}: #{books.size} books"
end

# Covers from Open Library (Active Storage) ----------
SEED_LOG.info "Attaching covers..."
Product.where.not(cover_id: nil).find_each do |product|
  next if product.image.attached?

  file = download("https://covers.openlibrary.org/b/id/#{product.cover_id}-L.jpg")
  product.image.attach(io: file, filename: "cover-#{product.cover_id}.jpg")
rescue StandardError => e
  SEED_LOG.warn "  ! Cover for #{product.title}: #{e.message}"
end

# Admin user ----------
AdminUser.find_or_create_by!(email: "admin@meowlibrary.ca") do |admin|
  admin.password = "password123"
  admin.password_confirmation = "password123"
end
SEED_LOG.info "Admin: admin@meowlibrary.ca / password123"

SEED_LOG.info "Done! #{Category.count} categories, #{Product.count} products, " \
              "#{Province.count} provinces."
