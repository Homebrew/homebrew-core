class Diffle < Formula
  desc "Keyboard-first diff viewer with LSP support and GitHub integration"
  homepage "https://github.com/moritzwilksch/diffle"
  url "https://github.com/moritzwilksch/diffle/archive/refs/tags/v0.5.5.tar.gz"
  sha256 "15dad0238fce83d23859553fc211014a7d55a9b800653f0f683e3443f1002f88"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "f12ff3ac48a342da9e9ab6a08dca1fd0154251261863d51ab8605f5a2661261a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0c13bec36806ce2dbbc3890f434f5a031f599ecce5ab9151db5ac6ae59f815f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ecb660573a3c62561a8ab2ca30afa5a55bf713f9dac02b2cdddcdd7fe1564515"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c9513ec0a23ef56b5bfdf2f9ad662db305f7dcc77773c4ccf5cd8d4a0288192"
    sha256 cellar: :any,                 arm64_linux:       "b6cd8ccb540685613e8182bbb94df7fe48c53df52321ac7ae9fb3e794046fd80"
    sha256 cellar: :any,                 x86_64_linux:      "657aa52d441aa2fc2508448167b4eb9ef7313eb52e4e4e573cf57db72b78e094"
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
