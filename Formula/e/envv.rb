class Envv < Formula
  desc "Shell-independent handling of environment variables"
  homepage "https://github.com/jakewendt/envv"
  url "https://github.com/jakewendt/envv/archive/refs/tags/v1.8.tar.gz"
  sha256 "23968812eee318783eacec92f3f3ff07d788d0f72a1a282ddadd1bc5d57c8cd1"
  license "MIT"

  bottle do
    manifest_sha256 "237893031456274ec129f230c5c4528c4330423deb6944ace5897a146893d897"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cb3ae3c3b2445c6928f7a3530591afa3f33f3e1102e1a48f83ef637630a7827b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5fce392c5fc11481b532323e2e433a992cefaac1550c602b294012fe1df00c8a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8962339027b683568bafdf5df3aa1ec92011947b2c47d64a8537888501ee322d"
    sha256 cellar: :any,                 arm64_linux:       "99c62002674b8ad2cc43437b661493aaa0e8c586b8a299ba2730eb9ceaed2aa4"
    sha256 cellar: :any,                 x86_64_linux:      "902f586377ba76a2501c186df8fb3a102a3dfad757617a4071e8656a8dc9c0d6"
  end

  deny_network_access!

  def install
    system "make"

    bin.install "envv"
    man1.install "envv.1"
  end

  test do
    ENV["mylist"] = "A:B:C"
    assert_equal "mylist=A:C; export mylist", shell_output("#{bin}/envv del mylist B").strip
    assert_equal "mylist=B:C; export mylist", shell_output("#{bin}/envv del mylist A").strip
    assert_equal "mylist=A:B; export mylist", shell_output("#{bin}/envv del mylist C").strip

    assert_empty shell_output("#{bin}/envv add mylist B").strip
    assert_equal "mylist=B:A:C; export mylist", shell_output("#{bin}/envv add mylist B 1").strip
    assert_equal "mylist=A:C:B; export mylist", shell_output("#{bin}/envv add mylist B 99").strip

    assert_equal "mylist=A:B:C:D; export mylist", shell_output("#{bin}/envv add mylist D").strip
    assert_equal "mylist=D:A:B:C; export mylist", shell_output("#{bin}/envv add mylist D 1").strip
    assert_equal "mylist=A:B:D:C; export mylist", shell_output("#{bin}/envv add mylist D 3").strip
  end
end
