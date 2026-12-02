class Cx < Formula
  desc "CLI for querying and managing Coralogix observability data"
  homepage "https://github.com/coralogix/cx-cli"
  url "https://github.com/coralogix/cx-cli/archive/refs/tags/v0.1.38.tar.gz"
  sha256 "e5b47b0ad24cef698154ae0cfa01c47677670503fb0285eba0328cfa5e67a33f"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "6b46494b5c21b8a35e8a66eb0f1847a2f2470339fa38d08a711ec579f2e7503b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "10a95bc53493839f70cbf5ac9d2745502fb5e0ba8b654452066fe386f7cb8908"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f87adfe339988414669435ef66da03ec596bf36694bd347f9e505fac2acad098"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3d7165f8c9e8a244613480742067067f5f3317194140afae61572a47948deb48"
    sha256 cellar: :any,                 arm64_linux:       "48aa9575c7cfe819249f3eafc4af5f24e8fe8cc3500be4ce61fe02347f356a50"
    sha256 cellar: :any,                 x86_64_linux:      "75ce5ce88729f16b7ac4a4d491f2e66da1146664539820d608b5604364cc2130"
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
