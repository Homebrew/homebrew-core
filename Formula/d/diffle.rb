class Diffle < Formula
  desc "Keyboard-first diff viewer with LSP support and GitHub integration"
  homepage "https://github.com/moritzwilksch/diffle"
  url "https://github.com/moritzwilksch/diffle/archive/refs/tags/v0.5.6.tar.gz"
  sha256 "97000e4486473fa65466716219449946b68d834d41ae329293cc04289a509a3c"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "598cee1d5061e26b46603e73037010c99dec7b00c65c549c2a3fede9ce151b5c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "79b1b45583d30caa612f1de81659d24f6f1c05593dc771bb851309cfe1191a52"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b42a6b4a0924d984b9f80cf0a564c4c38de10a6498b854d7074f6dcb53e19ce3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7f32a4bb0be7120e1fb1c390953eebac0bb0cc7bd532d9672ab5fa0e578e31df"
    sha256 cellar: :any,                 arm64_linux:       "44e7e53e11f1471765195736926b5d484ecaf1fb546b7b921223c2b5aa9ef055"
    sha256 cellar: :any,                 x86_64_linux:      "26fc497db3edb7526f3f8382958c85fce24e48c0e15fad66191f82ca52ce1121"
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
