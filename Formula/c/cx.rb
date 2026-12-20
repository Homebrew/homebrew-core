class Cx < Formula
  desc "CLI for querying and managing Coralogix observability data"
  homepage "https://github.com/coralogix/cx-cli"
  url "https://github.com/coralogix/cx-cli/archive/refs/tags/v0.1.40.tar.gz"
  sha256 "62b8ba49f514bb4c6bd4c7132ece0f7a8a759a44e8b269efb601c92845328965"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "6ffe28e1832720cebf39963e257bfaddc3caa16445dec718f270cf6b2838a4a4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "af1b289fb320dd75fafb7dca6209caf6826dfde54fc5bee45c8a21e007f99165"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5bceaf55636e69c89134cf91da0fd9b55b694b181dbc8aa0754309a9d7ff6ac4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2139d8fac58b354a5f7bee8e9881f298436c3005fe83fe023bbfd582238e95a1"
    sha256 cellar: :any,                 arm64_linux:       "8a34c95191b6c4aec8f8f023468785293e69ed78ad33b982afd7b6ffb6550698"
    sha256 cellar: :any,                 x86_64_linux:      "00d9281b6353f5a8c5021b145206f94a7f6d252c1fb5da030544e88efd00185a"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "dbus"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    ENV["CX_NO_UPDATE_NOTIFIER"] = "1"
    assert_match version.to_s, shell_output("#{bin}/cx --version")

    schema = JSON.parse(shell_output("#{bin}/cx schema"))
    assert_equal "cx", schema["name"]
  end
end
