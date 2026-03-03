# frozen_string_literal: true

require 'jekyll'
require 'jekyll/tags/katex'
require 'jekyll/tags/katex_math_mode'
require 'jekyll-katex/cache'

Liquid::Template.register_tag('katex', Jekyll::Tags::Katex)
Liquid::Template.register_tag('katexmm', Jekyll::Tags::KatexMathMode)

Jekyll::Hooks.register :site, :after_init do |_site|
  Jekyll::Katex::Cache.load_cache
end

Jekyll::Hooks.register :site, :post_write do |_site|
  Jekyll::Katex::Cache.save_cache
end
