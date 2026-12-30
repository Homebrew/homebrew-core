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
    manifest_sha256 "181f16e6e8229aad7ab173a946ca7d93997be47a2f3dddda7b6592162ef94570"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f669f7ab8a5243a90bac60d5de2516167b63a32fad533a0b470777301153a6c9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ce9a13d3c2440e3f3e6998a1784983ae305c8b8355cf8b5e932929d33fe8c0e2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b85f62e2f75f751d12a2bc8f0348ac5f5e58c18fe1c4077efdab032dd1331a89"
    sha256 cellar: :any,                 arm64_linux:       "03ed0bab49aaf7ecc74311f71df40e404542d8cf1290571304a540066be97514"
    sha256 cellar: :any,                 x86_64_linux:      "82be92c6eeffa676487d3a53bbfad67b3e5169740d5359a3a83f31268b971e44"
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
