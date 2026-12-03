class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.17.1.tar.gz"
  sha256 "6620ab91dadc910f217f73cfe55e4d5198ccd7194a4882d0d23af6f6ee8187b6"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0771dbe82d2b491135f51f431a2649799cc9f2e39a21be62d4a496808ec1b38c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "505067d4573d83f28822f2d0e6367573f1316beb67ca34da5b9431cb56cf7e28"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "30b1e0be74e933b043eb2f1bd4f629628cca3db6b88c3b6a5bded2e428c17d72"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e974966c7b7c74b5158d52718f34abc4db826285a26f042422f2a28053d201d3"
    sha256 cellar: :any,                 arm64_linux:       "15728ecf2a5a02875148f7a79079774df64cfcb7218d9855b0ddaf6cc3665582"
    sha256 cellar: :any,                 x86_64_linux:      "954db98d8b95601b7888469a8e2e2396fcfafef191a6c86ec3cf0cc287cbf5dc"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flowrs --version")
    assert_match "No servers found in the config file", shell_output("#{bin}/flowrs config list")
  end
end
