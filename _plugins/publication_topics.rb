require "nokogiri"

PUBLICATION_TOPICS = {
  "hydroclimate" => ["Urban Hydroclimatology and Climate Extremes", "城市水文气候与极端事件"],
  "resilience" => ["Urban Resilience and Flood Risk", "城市韧性与洪涝风险"],
  "environment" => ["Urban Environments, Mobility and Well-Being", "城市环境、交通与居民福祉"]
}.freeze

Jekyll::Hooks.register :site, :post_render do |site|
  site.pages.each do |page|
    next unless page.data["section"] == "publications"

    document = Nokogiri::HTML5(page.output)
    list = document.at_css("ol.bibliography")
    next unless list

    entries = list.css("li").group_by do |item|
      item.at_css("[data-topic]")["data-topic"]
    end
    unknown = entries.keys - PUBLICATION_TOPICS.keys
    raise "Unknown publication topics: #{unknown.inspect}" unless unknown.empty?

    PUBLICATION_TOPICS.each do |topic, labels|
      next unless entries.key?(topic)

      section = document.create_element("section", class: "publication-topic")
      section.add_child(document.create_element("h2", labels[page.data["lang"] == "zh" ? 1 : 0]))
      years = entries[topic].group_by { |item| item.at_css("[data-year]")["data-year"] }
      years.keys.sort.reverse_each do |year|
        group = document.create_element("div", class: "publication-year")
        group.add_child(document.create_element("h3", year))
        papers = document.create_element("ul", class: "bibliography", role: "list")
        years[year].each { |item| papers.add_child(item) }
        group.add_child(papers)
        section.add_child(group)
      end
      list.add_previous_sibling(section)
    end
    list.remove
    page.output = document.to_html
  end
end
