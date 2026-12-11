class Sacad < Formula
  desc "Automatic cover art downloader"
  homepage "https://github.com/desbma/sacad"
  url "https://github.com/desbma/sacad/archive/refs/tags/3.0.6.tar.gz"
  sha256 "2be3b6cc118b8aaaca3fe8e5647b46dce4271aa90bace49b718a93be9f255ba9"
  license "MPL-2.0"
  head "https://github.com/desbma/sacad.git", branch: "master"

  bottle do
    manifest_sha256 "4d9111c8d871f3a39612921075704e7274ae9e638ca290179de57fd6ceea94f6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "47cfab8b0d04d2ccdbc32849bb69a0fe71f38b7e1cc1da2aef3ec0fcd387555b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a517a3ebfed0e84250468ecf5e65b3fafbf13a4f2d621c360264eec0cd767a2c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1d680a37ed73528a11619bf8f7d57c4ec7ab1dafb4ad8768b49286139564656e"
    sha256 cellar: :any,                 arm64_linux:       "12c3837c23823dc88609422e0fbc3787ccee6f7d9e4b2b186a37e87544ed4f0a"
    sha256 cellar: :any,                 x86_64_linux:      "89d5e742cfa2c2eb14fa7378192f15549bbb116acda2a1b1075694bd2a2e552b"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sacad --version")
    system bin/"sacad", "metallica", "master of puppets", "600", "AlbumArt.jpg"
  end
end
