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
    rebuild 2
    manifest_sha256 "5a2ff7bb944953a5c870781f411b20697a02391f6d01f8e1c9dc1cafc465586f"
    sha256 cellar: :any, arm64_golden_gate: "dc4c1ec645f55270517cdf132ff267beb18bc35a156b91b3e9690e17e6bb227a"
    sha256 cellar: :any, arm64_tahoe:       "1fb2b437ff237ac4fa943a4d9adb5cc7f05e61f1edb233e7b2bafedf386c5c23"
    sha256 cellar: :any, arm64_sequoia:     "d7f33f20be35a9b61b687cbb6473d10b1273f03a384f2b37953843689a935f4d"
    sha256 cellar: :any, arm64_linux:       "0bf676395e4e6334aac5d4953a303cac406c728ae261e471b9ec59e38f7c59ea"
    sha256 cellar: :any, x86_64_linux:      "6a5c1d47ac5c682c646770e836aca13973ffd07e2720f7051da523abe82dc28a"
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
