# frozen_string_literal: true

require 'digest'
require 'fileutils'
require 'jekyll-katex/katex_js'

module Jekyll
  module Katex
    # Disk-based render cache for KaTeX expressions.
    #
    # Caches the HTML output of katex.renderToString calls in a Marshal file so
    # that expressions are only rendered once. Subsequent builds serve cached
    # HTML instantly instead of calling ExecJS/Node.js for every expression.
    #
    # Cache lives in .jekyll-cache/katex-cache.marshal (already gitignored).
    # Run `jekyll clean` to clear it.
    module Cache
      CACHE_DIR = '.jekyll-cache'
      CACHE_FILE = File.join(CACHE_DIR, 'katex-cache.marshal')

      @store = {}
      @dirty = false
      @hits = 0
      @misses = 0

      class << self
        def load_cache
          if File.exist?(CACHE_FILE)
            File.open(CACHE_FILE, 'rb') { |f| @store = Marshal.load(f) }
            Jekyll.logger.info 'KaTeX Cache:', "Loaded #{@store.size} cached expressions"
          else
            @store = {}
            Jekyll.logger.info 'KaTeX Cache:', 'No cache file found, starting fresh'
          end
          @dirty = false
          @hits = 0
          @misses = 0
        end

        def save_cache
          if @dirty
            FileUtils.mkdir_p(CACHE_DIR)
            File.open(CACHE_FILE, 'wb') { |f| Marshal.dump(@store, f) }
            Jekyll.logger.info 'KaTeX Cache:', "Saved #{@store.size} expressions (#{@hits} hits, #{@misses} misses)"
          else
            Jekyll.logger.info 'KaTeX Cache:', "No new expressions, skipping write (#{@hits} hits)"
          end
        end

        def render(latex_source, rendering_options)
          key = Digest::SHA256.hexdigest(latex_source + rendering_options.to_s)
          if @store.key?(key)
            @hits += 1
            @store[key]
          else
            @misses += 1
            result = KATEX_JS.call('katex.renderToString', latex_source, rendering_options)
            @store[key] = result
            @dirty = true
            result
          end
        end
      end
    end
  end
end
