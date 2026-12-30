class Sculta < Formula
  desc "Headless 3D modelling engine and MCP server for AI agents"
  homepage "https://github.com/wrong-nebula/sculta"
  url "https://registry.npmjs.org/sculta-3d/-/sculta-3d-0.6.0.tgz"
  sha256 "5a4a1e26ab1d940b0669640267af9a309e609f224088186809f4f267afc90206"
  license "MIT"

  depends_on "node"

  deny_network_access!

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    pipe_output("#{bin}/sculta eval --out plate.glb", "plate = box(4, 2, 0.5) | cut(box(1, 1, 1))", 0)
    assert_match "vol=3.5", shell_output("#{bin}/sculta inspect plate.glb")

    json = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"homebrew","version":"1.0"}}}
    JSON
    assert_match version.to_s, pipe_output(bin/"sculta-mcp", json, 0)
  end
end
