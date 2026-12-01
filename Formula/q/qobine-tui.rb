class QobineTui < Formula
  desc "Tui player for Qobuz"
  homepage "https://github.com/SofusA/qobine"
  url "https://github.com/SofusA/qobine/archive/refs/tags/v2026-12-01.tar.gz"
  sha256 "88d5dccef9d38b4b465a0bf0a9090a493834a73fc3ca77f4cca6fd8128366d17"
  license "GPL-3.0-only"
  head "https://github.com/sofusa/qobine.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:[._-]\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "df983ec820ce7fa1a1b4d39398646660076f8ccd651037a5743a388c67e45956"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "237a5bb90c234cfac694e28668b19e4f775a186758665bb6640b28703c1f34da"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "67bd8e656298d61eb3a86b6b35e4aa235de699f9b6c8167dd69001632c3fed61"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "15ab176664b0367c98f311a3f2db09882a181d65878aa0e19deb0e721bed573d"
    sha256 cellar: :any,                 arm64_linux:       "2f9fb0cc5646949fe46108b715efca1fc1fa54e6de8936a315cf260ce627fe1d"
    sha256 cellar: :any,                 x86_64_linux:      "1c31a78308f26606bcee3633cbb1798242103f213b7d7641e9a12fe623449e58"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
    depends_on "openssl@4"
    depends_on "pipewire"
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "tui-module")
  end

  test do
    _, stdout, = Open3.popen2("#{bin}/qobine-tui login")
    assert_match "Login to Qobuz in browser...", stdout.gets("\n")
  end
end
