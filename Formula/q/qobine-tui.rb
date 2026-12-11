class QobineTui < Formula
  desc "Tui player for Qobuz"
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
    manifest_sha256 "f3a7832ce758387974695e12a6ed810c32aeda6df48ee0d3aa44d0a23af52431"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "df2daf933c027467e4605b2f410a882f83ad4b544644e7fb6ac16284d782ebd3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a45ad4c11a091ac703de1b46ff6c84a06f3b4a8142327abb07c4f1a962222f41"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7f23b095fbc62537c655017455eeb6393bff99ce5f8efa0901bcc9196d910d2f"
    sha256 cellar: :any,                 arm64_linux:       "d924a7abe17cf55325a909bd302fb2ec5cff82629e8a99555ee6790ed2d81d88"
    sha256 cellar: :any,                 x86_64_linux:      "d78a9ceb47a318489ad74cffbbfbe4998079f89b9f4789abcd53bb049f573875"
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
