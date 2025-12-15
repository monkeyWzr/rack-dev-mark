# Thanks to https://github.com/simonwhitaker/github-fork-ribbon-css
require 'rack/dev-mark/theme/base'

module Rack
  module DevMark
    module Theme
      class GithubForkRibbon < Base
        def insert_into(html, env, params = {})
          revision = params[:revision]
          timestamp = params[:timestamp]
          csp_nonce = params[:csp_nonce]

          position = @options[:position] || 'left'
          color = @options[:color] || 'red'
          fixed = @options[:fixed] ? ' fixed' : ''
          title = []
          title << revision if revision.to_s != ''
          title << timestamp if timestamp.to_s != ''
          title = title.join("&#10;")

          style_tag_str = <<-EOS
#{stylesheet_link_tag "github-fork-ribbon-css/gh-fork-ribbon.css", csp_nonce: csp_nonce}
<!--[if lt IE 9]>
#{stylesheet_link_tag "github-fork-ribbon-css/gh-fork-ribbon.ie.css"}
<![endif]-->
          EOS

          wrapper_id = "dev-mark-wrapper"
          div_tag_str = <<-EOS
<div id="#{wrapper_id}" class="github-fork-ribbon-wrapper #{position}#{fixed}" title="#{title}"><div class="github-fork-ribbon #{color}"><span class="github-fork-ribbon-text">#{env}</span></div></div>
#{script_tag(wrapper_id, csp_nonce: csp_nonce)}
          EOS

          html
            .sub(%r{(</head>)}i, "#{style_tag_str.strip}\\1")
            .sub(%r{(<body[^>]*>)}i, "\\1#{div_tag_str.strip}")
        end
      end
    end
  end
end
