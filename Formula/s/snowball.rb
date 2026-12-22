class Snowball < Formula
  desc "Stemming algorithms"
  homepage "https://snowballstem.org"
  url "https://github.com/snowballstem/snowball/archive/refs/tags/v3.2.1.tar.gz"
  sha256 "78f19c30ce2a3c571db1a475dadfb341ac4fd9addafc411da88db94463b665c4"
  license "BSD-3-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "0be224ba15e780b7b718d1cd6869d88040eb89bb40d7047d5d814495779a5926"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e32ca63b2db358b193eb6593c0004917a4c8d79c3d7f9dcfcebaf47c050e9cd1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "955a7db3c8e337a6dd8dddcf9759c4c5a225eb5f54fe0d9760496243acb019f1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ac0723be1fe42990baf8253893efef5d8ec0d0e2a2fd47e7ab2378d027962432"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b27bfce6dc1c4a88578f411b47fb27e1f2874d48ed7ab466e4f8999636d4d606"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bc334c8c7152d840a2116a2d75022fcc5ec549697dbe02c61587ff8cdc1b75b2"
  end

  deny_network_access!

  def install
    system "make"

    lib.install "libstemmer.a"
    include.install Dir["include/*"]
    pkgshare.install "examples"
  end

  test do
    (testpath/"test.txt").write("connection")
    cp pkgshare/"examples/stemwords.c", testpath
    system ENV.cc, "stemwords.c", "-L#{lib}", "-lstemmer", "-o", "test"
    assert_equal "connect\n", shell_output("./test -i test.txt")
  end
end
