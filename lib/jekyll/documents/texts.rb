# frozen_string_literal: true

require "jekyll-i18n-flow"

module Jekyll
  module Documents
    # The texts shown to visitors, in the page's language, then the site's.
    # They come from `locales/`; a site changes them with `documents.labels`.
    module Texts
      CATALOG = Jekyll::I18nFlow::Catalog.new(File.expand_path("locales", __dir__))

      module_function

      # One text, not HTML-escaped.
      # @param context [Liquid::Context, nil] without one, the text is English
      # @param values [Hash{Symbol => Object}] replacements for %{name}
      def text(key, context, **values)
        return CATALOG.text(key, "en", **values) unless context

        labels = Configuration.read(context.registers[:site])["labels"]
        catalog(labels).text(key, Jekyll::I18nFlow::Language.for_context(context), **values)
      end

      # One catalog per set of labels, so that a mistake in them warns once.
      def catalog(labels)
        @catalogs ||= {}
        @catalogs[labels] ||= CATALOG.with_overrides(labels, source: "documents.labels")
      end

      # Liquid filter for the templates: {{ "date" | documents_text | escape }}
      module Filter
        def documents_text(key)
          Texts.text(key, @context)
        end
      end
    end
  end
end

Liquid::Template.register_filter(Jekyll::Documents::Texts::Filter)
