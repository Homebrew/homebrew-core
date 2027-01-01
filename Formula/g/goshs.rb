class Goshs < Formula
  desc "Simple, yet feature-rich web server written in Go"
  homepage "https://goshs.de"
  url "https://github.com/goshs-labs/goshs/archive/refs/tags/v2.2.0.tar.gz"
  sha256 "9c12722584c5f0189d48e4230566ccc861af882bb0a28885e93380a432530e6d"
  license "MIT"
  head "https://github.com/goshs-labs/goshs.git", branch: "main"

  bottle do
    manifest_sha256 "fd5689035ccae6454f6d8c61aaa5e31b33e1e4078cc634599e610993e6152894"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "452b1a8ce0d0ff0c589a48237b2ac2568020099e0f28a9d366ca241786832a3e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "452b1a8ce0d0ff0c589a48237b2ac2568020099e0f28a9d366ca241786832a3e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "452b1a8ce0d0ff0c589a48237b2ac2568020099e0f28a9d366ca241786832a3e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "043c35433b9d8144822e27bcb0e581054a83fd44b775c58f922f7ce2e371b36b"
    sha256 cellar: :any,                 x86_64_linux:      "71e947af46c8bab4d10ae03f1696cd9d2ad460c5396f35f7d56bb593f40d8ede"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/goshs -v")

    (testpath/"test.txt").write "Hello, Goshs!"

    port = free_port
    with_test_process(bin/"goshs", "-p", port.to_s, "-d", testpath, "-si") do
      output = shell_output("curl --retry 5 --retry-connrefused -s http://localhost:#{port}/test.txt")
      assert_match "Hello, Goshs!", output
    end
  end
end
