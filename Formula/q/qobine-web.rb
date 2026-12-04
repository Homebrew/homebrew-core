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
    manifest_sha256 "9bf3d6b34708ddc2daac552d0703f1defa0a21ecddaf90274d6b0cfdaddda878"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7eab8e3ba710f924a1984d733d868ae08afab13a89486aac6623e97a51cb447b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a07539de01db3f517de7d11c3ea7baedd8d55670f81fda4a667243793cc97f5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "279a075460c91862712b3427368b3f25a049105b100f9ce0e20263f508899be1"
    sha256 cellar: :any,                 arm64_linux:       "6c37937d689d5d4058c60e80a91f360d998a0dd6b6c7e89c823255435233d3f7"
    sha256 cellar: :any,                 x86_64_linux:      "9957c438da31c312b52ed942d6573e64f0b32aa6e5c86a8047a9e3aff6a49b4c"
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
