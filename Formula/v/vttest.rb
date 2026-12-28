class Vttest < Formula
  desc "Test compatibility of VT100-compatible terminals"
  homepage "https://invisible-island.net/vttest/"
  url "https://invisible-mirror.net/archives/vttest/vttest-20261208.tgz"
  sha256 "a982417a8e271abf989750fcc815bdb2578cf4453915aec25141bc6c5f1bfcde"
  license "BSD-3-Clause"

  livecheck do
    url "https://invisible-mirror.net/archives/vttest/"
    regex(/href=.*?vttest[._-]v?(\d+(?:[.-]\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "d27e56d83c0c64c94f31a412e199c295f2fb0a0c17ec57f56dc34df0f2321862"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e44f0345e85d07acfe133a132beea7b019e3b376a2fc377881ab5275713358a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4327477c4d69b85c61faecee25f40b5f1616b4533ef32f2150eac7fb6ff7a23c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "136398f947d54c3dcfc1a8f80ce352075d31274eca782d1205459a3cbc802e44"
    sha256 cellar: :any,                 arm64_linux:       "cf75ec8bb94989e4f39bee2340df3d58c2d49618a1f2d786c95883972f6b427b"
    sha256 cellar: :any,                 x86_64_linux:      "faf9b93dff9ff7c8f3b14913512aa4374d76037046dfde7a0a7fd3b5ad11fd1c"
  end

  deny_network_access!

  def install
    system "./configure", "--prefix=#{prefix}", "--mandir=#{man}"
    system "make"
    system "make", "install"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vttest -V")
  end
end
