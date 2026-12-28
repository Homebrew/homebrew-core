class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.18.10.tar.gz"
  sha256 "e7543e491b240941334bd4917fd10483f3d7a8f18b20dc563766f454f512c6b5"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9af1b3980cd47285edf06deda3860400c03063a09a560a462ca4bb57565e02ba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "faf57cd7df7134cc0ed0ccd6209896259439993dc173fcbe9ce5a83bfb979f85"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f87cfc5e80f1cdac5dffc83d718422c35c7837663d76dedf44741948ddacfb8a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3ec21b2ac49e9c1649d6d9254a59506251d325ffdf7a662538de4d25b11ad02a"
    sha256 cellar: :any,                 arm64_linux:       "46e65b34f849c3df35d27b5c623f833249f2ec5c5ca4223f970fe3c09037809d"
    sha256 cellar: :any,                 x86_64_linux:      "7d42c8c10cdde89c6dc031c1ab0d457f21c455aa20338ee822deac60c43ad550"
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
