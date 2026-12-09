class AktarCli < Formula
  desc "Upload files to your own S3, R2 or B2 bucket through the Aktar app"
  homepage "https://getaktar.com/cli/"
  url "https://registry.npmjs.org/@getaktar/cli/-/cli-0.11.0.tgz"
  sha256 "8a07313fae97b87743220e28937f462f249a96b01587082c278d92da14a312c9"
  license "MIT"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    # Carry node's path along, so apps that don't see the shell's PATH
    # (Typora's custom upload command, for one) can still run it.
    (bin/"aktar").write_env_script libexec/"bin/aktar", PATH: "#{formula_opt_bin("node")}:$PATH"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/aktar --version").strip
    # Nothing is listening in the test sandbox, so it says how to connect.
    output = shell_output("#{bin}/aktar status 2>&1", 3)
    assert_match "aktar login", output

    # The MCP server lists its tools without the app; --read-only leaves out uploads.
    requests = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"brew","version":"1"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized"}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON
    tools = pipe_output("#{bin}/aktar mcp --read-only --root #{testpath}", requests, 0)
    assert_match "\"list_bucket\"", tools
    refute_match "\"upload_file\"", tools
  end
end
