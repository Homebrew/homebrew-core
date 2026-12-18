class Diffle < Formula
  desc "Keyboard-first diff viewer with LSP support and GitHub integration"
  homepage "https://github.com/moritzwilksch/diffle"
  url "https://github.com/moritzwilksch/diffle/archive/refs/tags/v0.5.7.tar.gz"
  sha256 "4bed867631ec87006f5059b397c382323519b5579e82de5ac16007396ab0a301"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "4fe46181d9fa772178102564f5bc1c03f0b92fac5d1d4752262750f7db54c129"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5df8cd40cec3a04fa517126c30fce0e075adbeb83822421391125f49ed0a1a00"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "038263be7c8992dbbef4fd6ca410d35b38c26a94b7d66b399639a2f24f2a4eaf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ff93d51bf976f6181b53cdb881bf2a5c107aa6d6b8b3e1e724670ab92eb0299b"
    sha256 cellar: :any,                 arm64_linux:       "287c363c287f35f1bb2c7252d831fbe4df7ab9740c4e9ca0647f0d78bde13564"
    sha256 cellar: :any,                 x86_64_linux:      "945024b1d8841b8ecc2231f31d7d2928a25d947c59695c36b3deb4c3888fca42"
  end

  depends_on "node" => :build
  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "npm", "ci", "--ignore-scripts", *std_npm_args(prefix: false)
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "npm", "run", "build"
    system "cargo", "install", *std_cargo_args(path: "crates/diffle")

    generate_completions_from_executable(bin/"diffle", "completion", "--shell")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/diffle --version")

    system "git", "init", "--initial-branch=main"
    system "git", "config", "user.name", "BrewTestBot"
    system "git", "config", "user.email", "BrewTestBot@test.com"
    (testpath/"hello.txt").write "hello\n"
    system "git", "add", "hello.txt"
    system "git", "commit", "-m", "initial"
    (testpath/"hello.txt").append_lines "world"

    port = free_port
    args = ["--port", port.to_s, "--no-open", "--no-lsp", "--no-watch", "--keep-alive"]
    with_test_process(bin/"diffle", "working", *args) do
      sleep 5
      assert_match "<html", shell_output("curl -s http://127.0.0.1:#{port}/")
      assert_match "+world", shell_output("curl -s http://127.0.0.1:#{port}/api/patch")
    end
  end
end
