class Flowrs < Formula
  desc "TUI application for Apache Airflow"
  homepage "https://github.com/jvanbuel/flowrs"
  url "https://github.com/jvanbuel/flowrs/archive/refs/tags/flowrs-tui-v0.20.0.tar.gz"
  sha256 "268fe291d6ca2b2eda159781785960fa6ce6725207c04a94340daa791e97bbee"
  license "MIT"
  head "https://github.com/jvanbuel/flowrs.git", branch: "main"

  livecheck do
    url :stable
    regex(/^flowrs-tui-v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9e71dacf614b56b34675cf731a419d6875fe86ea1c5355c31b1d8a7fc91cabbb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4d254f8036e5ebbbf5d323ab21bd8587c7cc23d89ffb4833a2406c58403313dc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "89cb194cfd0f38e0be43bf73907afd1371cbd1823b0d8753832f683095eae657"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d39c81acda9816bca8bbf630851ae3919376254bf3c0a392ce96d656d2b84b1e"
    sha256 cellar: :any,                 arm64_linux:       "9a64540e39131550ee1207b3527ce3c2919fdcff637c5eb41f3da8c1ddebb543"
    sha256 cellar: :any,                 x86_64_linux:      "235891b0389597eb1aa34c69806cbe23f5113dab51fac7cae42638cd057576f5"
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
