# frozen_string_literal: true

require "jekyll"
require_relative "jekyll/documents/version"
require_relative "jekyll/documents/configuration"
require_relative "jekyll/documents/texts"
require_relative "jekyll/documents/utils"
require_relative "jekyll/documents/filters"
require_relative "jekyll/documents/file_type_icons"
require_relative "jekyll/documents/generator"
require_relative "jekyll/documents/text_extraction_manifest"
require_relative "jekyll/documents/assets_generator"
require_relative "jekyll/documents/json_index_generator"
require_relative "jekyll/documents/layout_registrar"
require_relative "jekyll/documents/options_parser"
require_relative "jekyll/documents/tag_helpers"

# Liquid tag(s)
require_relative "jekyll/documents/tags/latest_documents"
require_relative "jekyll/documents/tags/document_icon"
require_relative "jekyll/documents/tags/doc_link"
require_relative "jekyll/documents/tags/doc_category"

require_relative "jekyll/documents/interface"

module Jekyll
  module Documents
    # Namespace module for the plugin.
  end
end
