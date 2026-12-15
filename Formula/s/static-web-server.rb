class StaticWebServer < Formula
  desc "High-performance and asynchronous web server for static files-serving"
  homepage "https://static-web-server.net"
  url "https://github.com/static-web-server/static-web-server/archive/refs/tags/v2.44.4.tar.gz"
  sha256 "69b3532a808a6c06b0c0c83a17f0b810cc6a74c1da8d1ab3c3012399ccc424c6"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/static-web-server/static-web-server.git", branch: "master"

  bottle do
    manifest_sha256 "c15689b9a9322cfa1654f55b73efeed462720fb6ffdd06c56668c2afba907091"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "71708b844c175c23f2a401e88fc65356605892dbe1ae6ecd652fdad3d1f2e383"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b2080e30e25bf42488942064b880a944a61ac897669f2e2bb7270af8112bcf3b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f419ad52f3cdbffdd4b13fe64622d3734b9cd134167d92ecb1a7c7f14da1fc14"
    sha256 cellar: :any,                 arm64_linux:       "4a4eb38f49caae10d20e5c3188ed0c99b0e114ae9091ea1204528bfe248a25ac"
    sha256 cellar: :any,                 x86_64_linux:      "e2cd684b64b366fa3708572acdd74a393227ceb8fce16f5bc87f70c56822cdd7"
  end

  depends_on "rust" => :build

  # `test do` block runs a local HTTP server.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    system bin/"static-web-server", "generate", buildpath
    bash_completion.install "completions/static-web-server.bash" => "static-web-server"
    fish_completion.install "completions/static-web-server.fish"
    zsh_completion.install "completions/_static-web-server"
    man1.install "man/static-web-server-generate.1", "man/static-web-server.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/static-web-server --version")

    (testpath/"index.html").write <<~HTML
      <html>
      <head><title>Test</title></head>
      <body><h1>Hello, Homebrew!</h1></body>
      </html>
    HTML

    port = free_port
    with_test_process(bin/"static-web-server", "--port", port.to_s, "--root", testpath.to_s) do
      sleep 2

      response = shell_output("curl -s http://127.0.0.1:#{port}")
      assert_match "Hello, Homebrew!", response
    end
  end
end
