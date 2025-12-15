module Rack
  module DevMark
    module Theme
      class Base
        def initialize(options = {})
          raise RuntimeError, 'Abstract class can not be instantiated' if self.class == Rack::DevMark::Theme::Base
          @options = options
        end

        def insert_into(html, env, params = {})

        end

        private

        def stylesheet_link_tag(path, params = {})
          csp_nonce = params[:csp_nonce] ? " nonce='#{params[:csp_nonce]}'" : ''
          %Q~<style#{csp_nonce}>#{::File.open(::File.join(::File.dirname(__FILE__), '../../../../vendor/assets/stylesheets', path)).read}</style>~
        end

        def script_tag(wrapper_id, params = {})
          csp_nonce = params[:csp_nonce] ? " nonce='#{params[:csp_nonce]}'" : ''
          <<~SCRIPT
            <script#{csp_nonce}>
              (function() {
                var devMark = document.getElementById("#{wrapper_id}");
                if (!devMark) return; 
                devMark.addEventListener("click", function(event) {
                  event.target.style.display = 'none';
                })
              })();
            </script>
          SCRIPT
        end


        def gsub_tag_content(html, name, &block)
          String.new(html).gsub(%r{(<#{name}\s*[^>]*>)([^<]*)(</#{name}>)}im) do
            "#{$1}#{block.call($2)}#{$3}"
          end
        end

        def gsub_tag_attribute(html, name, attr, &block)
          String.new(html).gsub %r{(<#{name}\s*)([^>]*)(>)}im do
            s1, s2, s3 = $1, $2, $3
            s2.gsub! %r{(#{attr}=')([^']*)(')} do
              "#{$1}#{block.call($2)}#{$3}"
            end
            s2.gsub! %r{(#{attr}=")([^"]*)(")} do
              "#{$1}#{block.call($2)}#{$3}"
            end
            "#{s1}#{s2}#{s3}"
          end
        end
      end
    end
  end
end
