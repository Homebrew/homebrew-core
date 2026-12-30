class Fw < Formula
  desc "Workspace productivity booster"
  homepage "https://github.com/brocode/fw"
  url "https://github.com/brocode/fw/archive/refs/tags/v2.22.0.tar.gz"
  sha256 "9ef42ab17fc18022b352c45d96b10471fa2f03b8cbc87c519e6d0b48fbca1641"
  license "WTFPL"

  # This repository also contains version tags for other tools (e.g., `v4.4.0`
  # is an `fblog` tag), so we can't reliably determine which tags are for `fw`.
  # Upstream only creates GitHub releases from `fw` tags, so we have to check
  # releases instead.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "33a6d6317cc7a682ee97a3451cb3872cc6af35d498c7dfe9b67737ec4bd780b6"
    sha256 cellar: :any, arm64_golden_gate: "92412474d3edabc5045ae34ed089093eadfb9af5fdedc2dff3020450daf5c9d6"
    sha256 cellar: :any, arm64_tahoe:       "df67eabc757b8db9fbc773f274d3163ee064a66bf8cec8f4ba7b874bd2eb67e8"
    sha256 cellar: :any, arm64_sequoia:     "24ad3e45dfd0087fd19e622623484de7a3c2f05bce16bae5e6b4ca32d5776566"
    sha256 cellar: :any, arm64_linux:       "15227cef5572d5fca9e2090c505310cb79b250f6303260daa6d1a929068bb086"
    sha256 cellar: :any, x86_64_linux:      "543084d46eee1c5f01123a9735dcb91839fc96d45505a2dc9494b33735a7e3d0"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"
  depends_on "libssh2"
  depends_on "openssl@4"

  resource "fw.1" do
    url "https://github.com/brocode/fw/releases/download/v2.22.0/fw.1"
    sha256 "2c27213d3c5dea906000ccb363ca70f167da0f67e74c243a890a935a102b3972"

    livecheck do
      formula :parent
    end
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", *std_cargo_args
    man1.install resource("fw.1")
  end

  test do
    assert_match "Synchronizing everything", shell_output("#{bin}/fw sync 2>&1", 1)
    assert_match "fw #{version}", shell_output("#{bin}/fw --version")
  end
end
