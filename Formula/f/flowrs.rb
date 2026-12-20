class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.18.2.tar.gz"
  sha256 "cab85ab3716134c3578863ad5e32b4a1bcfa986a21d8dec2f8f71915a3fd0c19"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b0913800691c32c4f8048575675af1d1fcef8616e8ab5df00519e58b4931b63d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c6188fd77145ac1fe4e961084ccc8ada6f0669aeb368484297cc98a25a7dcf92"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7622112fdbcf174689612c66cccac10e6eebc3b982ae7040c0367658a3d4b75e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "58c964e731253b2e7cc35edbd8f842d99f20229cec8c7206f32cee5b8b2b212e"
    sha256 cellar: :any,                 arm64_linux:       "f40cd447d9a0c999ea0e4a65e1ac87ad3665929ab33b6df1d94dd303cc8bee68"
    sha256 cellar: :any,                 x86_64_linux:      "e6168e414f6bb739679010479b386c103fb4806cb293fcf7ff74f3dde576c4d4"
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
