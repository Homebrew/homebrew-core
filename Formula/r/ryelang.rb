class Ryelang < Formula
  desc "Rye is a homoiconic programming language focused on fluid expressions"
  homepage "https://ryelang.org/"
  url "https://github.com/refaktor/rye/archive/refs/tags/v0.2.87.tar.gz"
  sha256 "fddd98ca722f6ad3eab0198e0526b61c71c194b8624d059bc298ba45e6050aa0"
  license "BSD-3-Clause"
  head "https://github.com/refaktor/rye.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "cf5c3f4871f22ba44e23800b97b39edd489002333ba6fda428f7ffd242f7511d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ae0d149b94bee77b9a2f6a696ea47faabf676b61b0d4fb930f4ae7b987b068f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "197beb78f74283cd6194fa3022dcb6b346c50a579cfd2c8c5cee075d04c8eff8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3a831ab11c06740dbaeb892bb3a3986307a9a586354455af60afe5f57f818922"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eecd3c1f731e546726c7c0a2787fff43996372f04e93e4aa4398eb3e60391433"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bffd4a705b4ff2429240acf37ba3504ace18c7f9ce83e307f5a572d5144cfca1"
  end

  depends_on "go" => :build

  conflicts_with "rye", because: "both install `rye` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"

    ldflags = %W[-X github.com/refaktor/rye/runner.Version=#{version}]

    system "go", "build", *std_go_args(ldflags:, output: bin/"rye")
    bin.install_symlink "rye" => "ryelang" # for backward compatibility
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rye --version")

    (testpath/"hello.rye").write <<~RYE
      "Hello World" .replace "World" "Mars" |print
      "12 8 12 16 8 6" .load .unique .sum |print
    RYE
    assert_path_exists testpath/"hello.rye"
    output = shell_output("#{bin}/rye hello.rye 2>&1")
    assert_match "Hello Mars\n42", output.strip
  end
end
