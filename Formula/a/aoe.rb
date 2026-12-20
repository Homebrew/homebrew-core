class Aoe < Formula
  desc "Terminal session manager for AI coding agents"
  homepage "https://github.com/agent-of-empires/agent-of-empires"
  url "https://github.com/agent-of-empires/agent-of-empires/archive/refs/tags/v1.30.0.tar.gz"
  sha256 "0b18b373ead07632d6b7dc54b7df91de6601857648513355cfb91c1c72d556aa"
  license "MIT"
  revision 1
  head "https://github.com/agent-of-empires/agent-of-empires.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "dcc5abe23193e09d034b07977667540af0a0c46b5d685eb243a4618b932adb6d"
    sha256 cellar: :any, arm64_golden_gate: "269e08f70901835e933e5692812918fb123f43ebb41e6963d0fa392c0b5c8ae0"
    sha256 cellar: :any, arm64_tahoe:       "b343496390aae8b0ea48fd4b111c806757cd835f2a7aef132a158c451e6e60de"
    sha256 cellar: :any, arm64_sequoia:     "735928d6ca5df4a0f6403668984fd17ffac0df306adfe6add1b55fa69e1286f9"
    sha256 cellar: :any, arm64_linux:       "a747f8e548f67c354f01656fa58dd6c8159e3c181689cead4fe8aa9242b2558a"
    sha256 cellar: :any, x86_64_linux:      "2b2280d6f913ae7e9864b65bda9defe922a18a4a69d1544a4b255dafed2c382f"
  end

  depends_on "node" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`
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
