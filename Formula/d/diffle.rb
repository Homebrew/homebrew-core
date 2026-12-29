class Diffle < Formula
  desc "Keyboard-first diff viewer with LSP support and GitHub integration"
  homepage "https://github.com/moritzwilksch/diffle"
  url "https://github.com/moritzwilksch/diffle/archive/refs/tags/v0.5.8.tar.gz"
  sha256 "14898980e731e2d6b9128ae1290482ab9111f12034f4f942a722d921315318f7"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "cc1cf051ba86803cefe66592a24525b952694fc14f417865c61ed378e1bc91c1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c85a543881005abc1094990fc3f571e332e8a8907678c3d52e0cdbad622ae3c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "88d450abf37cd2a09eff85e899e9dedf02ec2eca142f6073fd5ef255d766e66d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "77e231288a04f97bbc171db34098ddfc6ad56ceb158622c517684cc7f4efb75a"
    sha256 cellar: :any,                 arm64_linux:       "4aa1c2484aeb595be57d84e16539e113f0bdc6efebaa4856d0fecf99ba6beecd"
    sha256 cellar: :any,                 x86_64_linux:      "04129a7dcbc7e7c6f17e5dfc7a358c4ce69357eac2453733361aa0dba95ec584"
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
