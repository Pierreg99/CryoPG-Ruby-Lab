require "rack"
require "cgi"
require "securerandom"
require "stringio"
require_relative "cli"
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
        reply(status.zero? ? 200 : 422, page(status.zero? ? out.string : err.string))
      rescue ArgumentError, TypeError
        reply(400, "Invalid request")
      end
      def reply(status, body)
        [status, {"content-type"=>"text/html; charset=utf-8", "cache-control"=>"no-store", "x-content-type-options"=>"nosniff", "x-frame-options"=>"DENY", "content-security-policy"=>"default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'"}, [body]]
      end
      def esc(s) = CGI.escapeHTML(s.to_s)
      def page(output = "")
        options = Registry::TOOLS.select { |id, _| Registry.web?(id) }.flat_map do |id, meta|
          meta.fetch("actions").keys.map { |action| "<option value=\"#{esc(id + ':' + action)}\">#{esc(meta.fetch('en') + ' / ' + action)}</option>" }
        end.join
        catalog = Registry::TOOLS.select { |id, _| Registry.web?(id) }.map { |id, m| "<li><b>#{esc(id)}</b> #{esc(m.fetch('usage'))}</li>" }.join
        <<~HTML
          <!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>CryoPG Software Studio</title>
          <style>body{font:16px system-ui;background:#140e19;color:#f6edf2;max-width:900px;margin:auto;padding:20px}h1{color:#ff7098}section,pre{background:#281a29;border:1px solid #79405c;padding:18px;border-radius:12px}label{display:block;margin:12px 0 4px}select,textarea,button{box-sizing:border-box;width:100%;font:inherit;padding:10px;background:#1a1020;color:#fff;border:1px solid #ad6687;border-radius:6px}button{background:#922847;margin-top:12px;cursor:pointer}pre{white-space:pre-wrap;overflow-wrap:anywhere}li{margin:6px 0}</style>
          <h1>♦ CryoPG Software Studio</h1><p>Local workspace · #{Registry::TOOLS.count { |id,_| Registry.web?(id) }} browser tools · no external requests</p>
          <section><form action="/run" method="post"><input type="hidden" name="token" value="#{@token}"><label for="command">Tool / action</label><select id="command" name="command">#{options}</select>
          #{(1..3).map { |i| "<label for=\"arg#{i}\">Argument #{i}</label><textarea id=\"arg#{i}\" name=\"arg#{i}\" rows=\"2\"></textarea>" }.join}
          <button type="submit">Run locally</button></form></section><h2>Result</h2><pre>#{esc(output)}</pre><details><summary>Command reference</summary><ul>#{catalog}</ul></details></html>
        HTML
      end
    end
  end
end
