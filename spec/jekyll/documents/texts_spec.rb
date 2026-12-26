# frozen_string_literal: true

require "spec_helper"
require "tmpdir"

RSpec.describe Jekyll::Documents::Texts do
  def render(template, config = {}, page = {}, variables = {})
    Liquid::Template.parse(template).render!(variables,
                                             registers: { site: make_site(config), page: page })
  end

  it "has every text in every language" do
    expect(Jekyll::I18nFlow::LocaleCheck.new(described_class::CATALOG).problems).to be_empty
  end

  it "follows the page's language, then the site's, then English" do
    template = '{{ "category" | documents_text }}'
    expect(render(template)).to eq("Category")
    expect(render(template, "lang" => "da-DK")).to eq("Kategori")
    expect(render(template, { "lang" => "da" }, { "lang" => "en" })).to eq("Category")
    expect(render(template, "lang" => "ja")).to eq("Category")
  end

  it "includes Spanish, German and French" do
    texts = %w[es de fr].map { |lang| render('{{ "pdf" | file_type_icon_tag }}', "lang" => lang) }
    expect(texts).to match([/alt="Archivo PDF"/, /alt="PDF-Datei"/, /alt="Fichier PDF"/])
  end

  it "includes Arabic, Hindi and Chinese" do
    template = '{{ "pdf" | file_type_icon_tag }}'
    texts = %w[ar hi zh-CN].map { |lang| render(template, "lang" => lang) }
    expect(texts).to match([/alt="ملف PDF"/, /alt="PDF फ़ाइल"/, /alt="PDF 文件"/])
  end

  { "ar" => /\p{Arabic}/, "hi" => /\p{Devanagari}/, "zh" => /\p{Han}/ }.each do |lang, script|
    it "has every #{lang} text in the language's own script" do
      expect(described_class::CATALOG.locale(lang).values).to all(match(script))
    end
  end

  it "prefers the site's own texts and keeps the rest" do
    config = { "lang" => "da", "documents" => { "labels" => { "da" => { "date" => "Udgivet" } } } }
    expect(render('{{ "date" | documents_text }} {{ "download" | documents_text }}', config))
      .to eq("Udgivet Hent")
  end

  it "translates the alternative text of icons, unless the tag has one" do
    doc = { "file_type" => "pdf", "icon_url" => "/a.svg" }
    danish = { "lang" => "da" }
    expect(render("{% document_icon doc %}", danish, {}, { "doc" => doc }))
      .to include('alt="PDF-fil"')
    expect(render('{{ "pdf" | file_type_icon_tag }}', danish)).to include('alt="PDF-fil"')
    expect(render("{% document_icon doc alt:'Plan' %}", danish, {}, { "doc" => doc }))
      .to include('alt="Plan"')
  end

  # The English texts are also in the script, for sites with their own older
  # copy of documents_search.html.
  it "has the same English texts in the search script" do
    script = File.read(File.expand_path("../../../assets/js/documents-search.js", __dir__))
    english = described_class::CATALOG.locale("en")
    %w[file_icon no_results search_error untitled].each do |key|
      expect(script).to include("#{key}: #{english[key].to_json}")
    end
  end

  describe "the templates" do
    let(:dir) { Dir.mktmpdir("documents-danish") }

    after { FileUtils.rm_rf(dir) }

    def write(path, content)
      file = File.join(dir, path)
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, content)
    end

    def build(config)
      write("assets/documents/plans/2026-03-01_Plan.pdf", "x")
      write("_layouts/default.html", "{{ content }}")
      write("index.html", "---\n---\n{% include category_list.html %}" \
                          "{% include documents_search.html %}")
      defaults = { "source" => dir, "destination" => File.join(dir, "_site"), "quiet" => true,
                   "disable_disk_cache" => true }
      Jekyll::Site.new(Jekyll.configuration(defaults.merge(config))).process
      %w[index.html documents/plans/plan/index.html].map do |path|
        File.read(File.join(dir, "_site", path))
      end
    end

    it "are Danish on a Danish site" do
      labels = { "no_results" => "Intet </script>" }
      index, document = build("lang" => "da", "documents" => { "labels" => labels })

      expect(document).to include("<strong>Dato:</strong> <span dir=\"ltr\">2026-03-01</span>",
                                  "Hent (PDF)",
                                  "<strong>Kategori:</strong> plans", 'alt="PDF-fil"')
      expect(index).to include('placeholder="Søg i dokumenter…" aria-label="Søg i dokumenter"',
                               'alt="Mappe"', "{type}-fil", 'no_results: "Intet \u003c/script>"')
    end

    # Without `dir` a browser shows the date after an Arabic word as 01-03-2026.
    it "keep the date's order on an Arabic site" do
      index, document = build("lang" => "ar")

      expect(document).to include('<strong>التاريخ:</strong> <span dir="ltr">2026-03-01</span>',
                                  "تنزيل (PDF)")
      expect(index).to include('aria-label="ابحث في المستندات"', 'alt="مجلد"')
    end

    it "are English by default" do
      index, document = build({})

      expect(document).to include("<strong>Date:</strong>", "<strong>Category:</strong>",
                                  "Download (PDF)")
      expect(index).to include('placeholder="Search documents…" aria-label="Search documents"',
                               'alt="Folder"')
    end
  end
end
