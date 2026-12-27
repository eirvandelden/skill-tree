# Sources: one wiki host per language.
sources = {
  "nl" => Source.find_or_create_by!(kind: "wikipedia", host: "nl.wikipedia.org", language: "nl"),
  "en" => Source.find_or_create_by!(kind: "wikipedia", host: "en.wikipedia.org", language: "en")
}

# Topics with the Wikipedia page of each language, paired by hand.
topics = [
  { emoji: "⛏️", nl: "Minecraft", en: "Minecraft", pages: { "nl" => "Minecraft", "en" => "Minecraft" } },
  { emoji: "🍕", nl: "Pizza's", en: "Pizzas", pages: { "nl" => "Pizza", "en" => "Pizza" } },
  { emoji: "🪐", nl: "Sterren en planeten", en: "Stars and planets",
    pages: { "nl" => "Zonnestelsel", "en" => "Solar System" } },
  { emoji: "⚡", nl: "Harry Potter", en: "Harry Potter",
    pages: { "nl" => "Harry Potter (boekenreeks)", "en" => "Harry Potter" } },
  { emoji: "🦫", nl: "Capibara's", en: "Capybaras", pages: { "nl" => "Capibara", "en" => "Capybara" } }
]

topics.each.with_index(1) do |data, position|
  topic = Topic.find_or_create_by!(name_nl: data[:nl]) do |record|
    record.name_en = data[:en]
    record.emoji = data[:emoji]
    record.position = position
  end

  references = data[:pages].to_h do |language, title|
    [ language, Reference.find_or_create_by!(topic: topic, source: sources.fetch(language), page_title: title) ]
  end
  references["nl"].update!(counterpart: references["en"]) unless references["nl"].counterpart
end

if Rails.env.development?
  { "admin@localhost" => :admin, "kid@localhost" => :user }.each do |email, role|
    User.find_or_create_by!(email: email) do |user|
      user.name = email.split("@").first.capitalize
      user.password = "Testtest1"
      user.role = role
      user.locale = "nl"
      user.level = 3
      user.dyslexia_font = role == :user
    end
  end
end
