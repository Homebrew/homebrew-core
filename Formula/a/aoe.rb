class Aoe < Formula
  desc "Terminal session manager for AI coding agents"
  homepage "https://github.com/agent-of-empires/agent-of-empires"
  url "https://github.com/agent-of-empires/agent-of-empires/archive/refs/tags/v1.32.0.tar.gz"
  sha256 "b8aa3c0e832b2b1ac59f8cf38d542aab2e986d6fb2b9ef0758e28df50dc92cce"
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
    manifest_sha256 "d5863951b382ffa2b2d9402a4857506e2721ea188df9da4a94800d6c7b0cbd92"
    sha256 cellar: :any, arm64_golden_gate: "10f1fae2d7af7e8ef6f75935d5240388991fce6af5e4d524ceea94594c1b60e3"
    sha256 cellar: :any, arm64_tahoe:       "f48497655320aad8f72e5740631507b00419ea47bc3146bd228aaf87a6df7092"
    sha256 cellar: :any, arm64_sequoia:     "9fbde77a0257d404b9404eadb77f1389a58e289b49770dc70eb5d7e85297abb6"
    sha256 cellar: :any, arm64_linux:       "90269bcd52e1b5a9aeec6cd801d22edd5c826dafeed96c8712d9e9b61f56c30d"
    sha256 cellar: :any, x86_64_linux:      "22ff32eb481c6e437e6edcd1b72a521c3bfb770a19bed98c30c1bbd5d6c8e929"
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
    # Work around SIGKILL on arm64 linux runner from fat LTO
    github_arm64_linux = OS.linux? && Hardware::CPU.arm? &&
                         ENV["HOMEBREW_GITHUB_ACTIONS"].present? &&
                         ENV["GITHUB_ACTIONS_HOMEBREW_SELF_HOSTED"].blank?
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "thin" if github_arm64_linux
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
