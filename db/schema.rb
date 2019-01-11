# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2019_01_11_122133) do

  create_table "excluded_syllables", id: :integer, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8", force: :cascade do |t|
    t.string "syllable_type"
    t.string "word"
    t.string "syllable"
    t.index ["word", "syllable_type", "syllable"], name: "index_excluded_syllables_on_word_and_syllable_type_and_syllable"
  end

  create_table "syllables", id: :integer, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8", force: :cascade do |t|
    t.string "syllable"
    t.integer "word_id"
    t.boolean "is_parsed", default: false
    t.string "consonant"
    t.string "vowel"
    t.string "single_consonant"
    t.string "single_vowel"
    t.string "leading_consonants"
    t.string "ending_consonants"
    t.string "corrected_consonant"
    t.string "corrected_vowel"
    t.string "corrected_single_consonant"
    t.string "corrected_single_vowel"
    t.string "consonant_vowel_consonant"
    t.string "corrected_consonant_vowel_consonant"
    t.string "single_consonant_last"
    t.string "corrected_single_consonant_last"
  end

  create_table "urls", id: :integer, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8", force: :cascade do |t|
    t.string "url"
    t.boolean "is_word_parsed", default: false
    t.boolean "is_url_scrawled", default: false
    t.integer "processed_order", default: 0
  end

  create_table "words", id: :integer, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8", force: :cascade do |t|
    t.string "content"
    t.boolean "pronunciation_fetched", default: false
    t.integer "pronunciation_fetched_times", default: 0
    t.integer "frequency", default: 0
    t.string "pronunciation"
    t.boolean "is_pronunciation_parsed", default: false
    t.string "corrected_pronunciation"
    t.boolean "is_pronunciation_corrected", default: false
    t.string "possible_pronunciations"
    t.string "pronunciation_source"
    t.boolean "pronunciation_fetching", default: false
    t.index ["content"], name: "index_words_on_content"
  end

end
