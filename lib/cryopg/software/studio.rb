require "rack"
require "cgi"
require "securerandom"
require "stringio"
require_relative "cli"
require_relative "gui"
module CryoPG
  module Software
    class Studio
      def initialize(dir: ENV.fetch("CRYO_DATA_DIR") { File.join(Dir.home, ".cryo-ruby") })
        @dir = dir
        @token = SecureRandom.hex(32)
      end
      def call(env)
        request = Rack::Request.new(env)
        return reply(403, "Local access only") unless %w[localhost 127.0.0.1].include?(request.host)
        if request.get? && request.path_info == "/"
          return reply(200, page)
        end
        if request.get? && (match = request.path_info.match(/\A\/tool\/([a-z0-9_]+)\z/))
          id = match[1]
          return reply(404, "Tool not found") unless Registry.web?(id)
          action = request.params["action"] || Registry::TOOLS.fetch(id).fetch("actions").keys.first
          return reply(400, "Invalid action") unless action.is_a?(String) && GUI.module_for(id).fetch("actions").key?(action)
          return reply(200, page("", selected: id, action: action))
        end
        return reply(404, "Not found") unless request.post? && request.path_info == "/run"
        return reply(403, "Origin rejected") if env["HTTP_ORIGIN"] && env["HTTP_ORIGIN"] != request.base_url
        return reply(413, "Request too large") if request.content_length.to_i > 131_072
        return reply(415, "Form required") unless request.media_type == "application/x-www-form-urlencoded"
        body = request.body.read(131_073)
        return reply(413, "Request too large") if body.bytesize > 131_072
        params = Rack::Utils.parse_query(body)
        token = params["token"]
        return reply(403, "Invalid token") unless token.is_a?(String) && Rack::Utils.secure_compare(@token, token)
        tool, action = params.fetch("command", "").split(":", 2)
        return reply(403, "Tool not available in Web Studio") unless Registry.web?(tool)
        args = (1..3).map { |i| params.fetch("arg#{i}", "") }
        args.pop while args.last == ""
        return reply(400, "Invalid arguments") unless args.all? { |arg| arg.is_a?(String) } && Registry.valid?(tool, action, args.size)
        out, err = StringIO.new, StringIO.new
        status = CLI.run(["--data-dir", @dir, tool, action, *args], out: out, err: err)
        reply(status.zero? ? 200 : 422, page(status.zero? ? out.string : err.string, selected: tool, action: action))
      rescue ArgumentError, TypeError
        reply(400, "Invalid request")
      end
      def reply(status, body)
        [status, {"content-type"=>"text/html; charset=utf-8", "cache-control"=>"no-store", "x-content-type-options"=>"nosniff", "x-frame-options"=>"DENY", "content-security-policy"=>"default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'"}, [body]]
      end
      def esc(s) = CGI.escapeHTML(s.to_s)
      def page(output = "", selected: nil, action: nil)
        visible = GUI.modules.select { |m| m.fetch("web") }
        nav = GUI::GROUPS.map do |group, ids|
          cards = visible.select { |m| ids.include?(m.fetch("id")) }.map do |m|
            id = m.fetch("id")
            "<a class=\"tile\" href=\"/tool/#{esc(id)}\"><b>#{esc(m.fetch('title'))}</b><small>#{esc(m.fetch('de'))}</small></a>"
          end.join
          "<h3>#{esc(group)}</h3><div class=\"tiles\">#{cards}</div>"
        end.join
        if selected
          mod = GUI.module_for(selected)
          action_links = mod.fetch("actions").keys.map { |a| "<a class=\"action\" href=\"/tool/#{esc(selected)}?action=#{esc(a)}\">#{esc(a)}</a>" }.join
          fields = mod.fetch("actions").fetch(action).each_with_index.map do |field,i|
            n = i + 1
            label = esc(field.fetch("label"))
            control = field.fetch("multiline") ? "<textarea id=\"arg#{n}\" name=\"arg#{n}\" rows=\"4\"></textarea>" : "<input id=\"arg#{n}\" name=\"arg#{n}\">"
            "<label for=\"arg#{n}\">#{label}#{field.fetch('required') ? ' *' : ' (optional)'}</label>#{control}"
          end.join
          form = "<h2>#{esc(mod.fetch('title'))} <small>#{esc(mod.fetch('de'))}</small></h2><nav>#{action_links}</nav><input type=\"hidden\" name=\"command\" value=\"#{esc(selected + ':' + action)}\"><h3>#{esc(action)}</h3>#{fields}"
        else
          options = visible.flat_map { |m| m.fetch("actions").keys.map { |a| "<option value=\"#{esc(m.fetch('id') + ':' + a)}\">#{esc(m.fetch('title') + ' / ' + a)}</option>" } }.join
          form = "<h2>Quick command</h2><label for=\"command\">Tool / action</label><select id=\"command\" name=\"command\">#{options}</select>" + (1..3).map { |i| "<label for=\"arg#{i}\">Argument #{i}</label><textarea id=\"arg#{i}\" name=\"arg#{i}\" rows=\"2\"></textarea>" }.join
        end
        <<~HTML
          <!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>CryoPG Software Studio V3</title>
          <style>body{margin:0;font:15px system-ui;background:#140e19;color:#f6edf2}header{padding:24px;background:#261727;border-bottom:1px solid #79405c}h1{color:#ff7098;margin:0}main{max-width:1280px;margin:auto;padding:20px;display:grid;grid-template-columns: minmax(240px,1fr) minmax(300px,1.3fr);gap:20px}section,aside,pre{background:#281a29;border:1px solid #79405c;padding:18px;border-radius:12px}label,small{display:block;margin:10px 0 4px}small{color:#d8b8cd;font-size:12px}select,textarea,input:not([type=hidden]),button{box-sizing:border-box;width:100%;font:inherit;padding:10px;background:#1a1020;color:#fff;border:1px solid #ad6687;border-radius:6px}button{background:#922847;margin-top:12px;cursor:pointer}pre{white-space:pre-wrap;overflow-wrap:anywhere;max-height:480px;overflow:auto}a{color:#ffc4d8}.tiles{display:grid;grid-template-columns:repeat(auto-fit,minmax(125px,1fr));gap:8px}.tile,.action{display:block;text-decoration:none;padding:9px;border:1px solid #8e5471;border-radius:7px}.action{display:inline-block;margin:3px}.tile:hover,.action:hover{background:#63304d}@media(max-width:760px){main{grid-template-columns:1fr}}</style>
          <header><h1>♦ CryoPG Software Studio V3</h1><p>#{Registry::TOOLS.size} local programs · #{visible.size} browser modules · JSON / SQLite · <a href="/">Dashboard</a></p></header>
          <main><aside>#{nav}</aside><div><section><form action="/run" method="post"><input type="hidden" name="token" value="#{@token}">#{form}<button type="submit">Run locally</button></form></section><h2>Result</h2><pre>#{esc(output)}</pre></div></main></html>
        HTML
      end
    end
  end
end
