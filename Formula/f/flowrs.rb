class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.18.7.tar.gz"
  sha256 "76a10807e9faeda9c26403979ef5bb415ace3e2d40f52bd06fcfad08334f04bb"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1c0eba1c60fb7401edaeb3ade41f3594f22ac0c2dfbd6ad86310678f16d05190"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8cab0e785d879d7edece4adb8c190bbb92e8479dca503b19b06d7e3364cbb791"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7bef7a27dc8392c2435011bf43ef059c095a032098f53eccff0ad4ed496f05ba"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8ca0126998953c2e9be475350b63f0efc66cf85173391fb039b1d731dd7d1a1a"
    sha256 cellar: :any,                 arm64_linux:       "69af13990378d355996e51d2b5f271b96dbd05cac191212f5f1dbb40c4f259d3"
    sha256 cellar: :any,                 x86_64_linux:      "4cb79bd64434e551dd2e52f052ed3d922a215e31fff441d84b64bf3fac5afaaa"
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
