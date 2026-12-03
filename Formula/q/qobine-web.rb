class QobineWeb < Formula
  desc "Server and web based player for Qobuz"
  homepage "https://github.com/SofusA/qobine"
  license "GPL-3.0-only"
  head "https://github.com/sofusa/qobine.git", branch: "main"

  stable do
    url "https://github.com/SofusA/qobine/archive/refs/tags/v2026-12-03.tar.gz"
    sha256 "6f74b4731ff3f374c2a0521c31dc835f0beac74f1bd204f402fec5bc298455fb"

    # Fix broken `Cargo.lock`
    patch do
      url "https://github.com/SofusA/qobine/commit/868a0e9bd3955a581bc6704afa685d4faf54aaa8.patch?full_index=1"
      sha256 "f8eecf5383781036d9eee8c7111f09228b3be53bcd020633da09ed9f45d787c3"
      type :backport
    end
  end

  livecheck do
    url :stable
    regex(/^v?(\d+(?:[._-]\d+)+)$/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1bd221c4cd4b77b76af49b6ad533bfc817d4ec9d6a2e5c1bb8787a85678ca44b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fe63842aa982f630e89e5894075dcf582fd91f0c62d4441fa78b9df7c492c778"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c875a4cb91126917357bdf607863b5669b898405fe0a3d0e86be7cebe748c3f0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "992bb1854c57297fc1362aedd20e6f410d4f92bb40424f8b0310e2e24dc0e178"
    sha256 cellar: :any,                 arm64_linux:       "bcd12e863ae6dbe2458255f312c2ad84c7ab664c4c6c482d981c5d5405bc53e0"
    sha256 cellar: :any,                 x86_64_linux:      "f83a35729a6783a6f33a381e318dba010c790664f8a4a1c23c8daae1f3063ece"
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
    system "cargo", "install", *std_cargo_args(path: "web-module")
  end

  test do
    _, stdout, = Open3.popen2("#{bin}/qobine-web login")
    assert_match "Login to Qobuz in browser...", stdout.gets("Login to Qobuz in browser...")
  end
end
