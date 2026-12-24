# frozen_string_literal: true

module Jekyll
  module Documents
    class LatestDocumentsTag < Liquid::Tag
      def initialize(tag_name, markup, tokens)
        super
        @args = parse_args(markup)
      end

      public_class_method :new

      include TagHelpers
      include Jekyll::Filters::URLFilters

      def render(context)
        @context = context
        site = context.registers[:site]
        cfg  = Configuration.read(site)
        count = resolve_count(cfg)
        docs = select_documents(site, @args["category"], count)

        render_list(docs)
      end

      private

      def resolve_count(cfg)
        (@args["count"] || cfg["latest_default_count"] || 5).to_i
      end

      def select_documents(site, category, count)
        docs = site.collections["documents"]&.docs || []
        docs = docs.select { |doc| doc.data["category"] == category } if category
        docs.sort_by { |doc| doc.data["date"] || Time.at(0) }.reverse.first(count)
      end

      def render_list(docs)
        out = +"<ul class=\"latest-documents\">\n"
        docs.each { |doc| out << list_item(doc) }
        out << "</ul>\n"
        out
      end

      def list_item(doc)
        data = doc.data
        title = escape_html(data["title"])
        url   = escape_html(relative_url(doc.url))
        date  = (data["date"] || Time.at(0)).strftime("%Y-%m-%d")
        %(<li><a href="#{url}">#{title}</a> <small>(#{date})</small></li>\n)
      end

      # supports: count:5 category:'referat'
      def parse_args(markup)
        extract_options(markup)
      end
    end
  end
end

Liquid::Template.register_tag("latest_documents", Jekyll::Documents::LatestDocumentsTag)
