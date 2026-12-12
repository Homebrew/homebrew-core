class Aoe < Formula
  desc "Terminal session manager for AI coding agents"
  homepage "https://github.com/agent-of-empires/agent-of-empires"
  url "https://github.com/agent-of-empires/agent-of-empires/archive/refs/tags/v1.28.0.tar.gz"
  sha256 "b75085d3ca9837b06555b9ff2cb16a1e8c2eed0cd786a86fac67ae1cde8ae769"
  license "MIT"
  head "https://github.com/agent-of-empires/agent-of-empires.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "5fbb461edbea5d96fba553763796330667b59a39d2b463408da919db73816f3c"
    sha256 cellar: :any, arm64_golden_gate: "159a510205642c38655fd9e9533638f2dc671684444297b53d5984178e41d132"
    sha256 cellar: :any, arm64_tahoe:       "2675d4d50444195d23b9ad8dcc190174411db0f441b4bdd72a2b6f5784946385"
    sha256 cellar: :any, arm64_sequoia:     "13ed39fa2c91942ac3da548aa2b0c46d8786a0556ce462f07baeb55a776c26dc"
    sha256 cellar: :any, arm64_linux:       "928d043b921a15c5c971a2758f695dd31c1c650c54dda3ab746460133e26ea2e"
    sha256 cellar: :any, x86_64_linux:      "dbe3df5792876baeffcdec49674ffa3fc4874341bbc1f67b91f507c323000692"
  end

  depends_on "node" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"
  depends_on "openssl@4"
  depends_on "tmux" => :no_linkage

  uses_from_macos "sqlite", since: :tahoe # requires sqlite3_set_clientdata

  on_linux do
    depends_on "aws-lc" # cannot use on macOS due to openssl symbol conflict
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    cd "web" do
      system "npm", "ci", *std_npm_args(prefix: false)
    end
  end

  def install
    ENV["AWS_LC_SYS_USE_SYSTEM"] = "1" if OS.linux?
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"

    system "cargo", "install", *std_cargo_args(features: "web")
    generate_completions_from_executable(bin/"aoe", "completion", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    # Keep the tmux socket out of the shared `/tmp`, where the sandbox blocks connecting to stale ones
    ENV["TMUX_TMPDIR"] = testpath

    assert_match version.to_s, shell_output("#{bin}/aoe --version")

    system bin/"aoe", "init", testpath
    assert_match "Agent of Empires", (testpath/".agent-of-empires/config.toml").read

    output = shell_output("#{bin}/aoe init #{testpath} 2>&1", 1)
    assert_match "already exists", output

    status = JSON.parse(shell_output("#{bin}/aoe status --json"))
    assert_equal 0, status["total"]

    port = free_port
    with_test_process(bin/"aoe", "serve", "--port", port.to_s, "--no-auth", "--behind-proxy", "--allowed-host",
"127.0.0.1") do
      output = shell_output("curl --silent --retry 5 --retry-connrefused http://127.0.0.1:#{port}")
      assert_match "Agent of Empires", output
    end
  end
end
