class MdTui < Formula
  desc "Markdown renderer in the terminal written in rust"
  homepage "https://github.com/henriklovhaug/md-tui"
  url "https://github.com/henriklovhaug/md-tui/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "40b8f7e51e8949c32a23a18f35c418bf8a9a1434862980e118249079d15978ff"
  license "AGPL-3.0-or-later"

  bottle do
    manifest_sha256 "546030fae1bb30dfe1ea2fb2554742c9780640c6ce9ebb328f75e1d685ac653e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6beea9bc3f3d74c144d4b461c25644eb17975ed6c43707a8cd5e1621fd8236bd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bee212811b404d322eb1dfb2f762dc93ec752553583a815b5fa9cc7242f4e0f3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7f48bc767fa7830f1e5defacf343feb15b45679a05e554826d6161c46a2dbd05"
    sha256 cellar: :any,                 arm64_linux:       "b9f79f4acd8b2a9acf9e31c457572d8d91e4729a2fbbae07fbc0c3a2c9fb3445"
    sha256 cellar: :any,                 x86_64_linux:      "eec1f056bf024955c395fb8e7c10f57c8035d90971b8c00a7ca450eda1f65c54"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    require "io/console"

    (testpath/"test.md").write "# Hello World"
    PTY.spawn(bin/"mdt", testpath/"test.md") do |r, w, _pid|
      r.winsize = [80, 43]
      sleep 1
      w.write "q"
      assert_match "Hello World", r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    end
  end
end
