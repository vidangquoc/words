html = File.read( Rails.root.join('public/syllables/template.html'), &:noblanks )
doc = Nokogiri::HTML(html)
row_template = doc.at('.syllable_row:last-child').to_xhtml
doc.at('.syllable_row').add_next_sibling(row_template)

#puts row
puts doc.to_xhtml(indent:2)