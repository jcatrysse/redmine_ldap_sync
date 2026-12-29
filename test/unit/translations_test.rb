# frozen_string_literal: true

# Copyright (C) 2011-2013  The Redmine LDAP Sync Authors
#
# This file is part of Redmine LDAP Sync.
#
# Redmine LDAP Sync is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# Redmine LDAP Sync is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with Redmine LDAP Sync.  If not, see <http://www.gnu.org/licenses/>.

require File.expand_path('../test_helper', __dir__)

# The texts of the languages that are kept complete
class TranslationsTest < ActiveSupport::TestCase
  LANGUAGES = %w[nl fr de es].freeze
  TEXTS = {
    'de' => {
      'label_ldap_synchronization' => 'LDAP-Synchronisation',
      'label_ldap_servers' => 'LDAP-Server',
      'label_synchronize' => 'Synchronisieren',
      'label_minutes' => 'Minuten'
    }
  }.freeze

  TEXTS.each do |locale, texts|
    define_method("test_#{locale}_texts_are_translated") do
      texts.each { |key, text| assert_equal text, ::I18n.t(key, locale: locale), key }
    end
  end

  def test_the_languages_have_every_english_text_with_its_interpolations
    wrong = LANGUAGES.index_with { |locale| differences(texts('en'), texts(locale)) }
    assert_equal({}, wrong.reject { |_, keys| keys.empty? })
  end

  private

  # Every text of this plugin in one language: { 'label_x' => 'X', 'label_y.one' => 'Y' }
  def texts(locale)
    flatten(YAML.load_file(File.expand_path("../../config/locales/#{locale}.yml", __dir__))[locale])
  end

  def differences(english, translated)
    english.reject { |key, text| translated.key?(key) && names(text) == names(translated[key]) }.keys
  end

  def names(text) = text.scan(/%\{\w+\}/).uniq.sort

  def flatten(tree, prefix = nil)
    tree.each_with_object({}) do |(key, value), all|
      path = [prefix, key].compact.join('.')
      value.is_a?(Hash) ? all.merge!(flatten(value, path)) : all[path] = value.to_s
    end
  end
end
