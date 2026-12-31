class Envv < Formula
  desc "Shell-independent handling of environment variables"
  homepage "https://github.com/jakewendt/envv"
  url "https://github.com/jakewendt/envv/archive/refs/tags/v1.9.tar.gz"
  sha256 "45c975b7f1a41cb2052046cb96aef9c8982026b647830348c3740134a1d87e6a"
  license "MIT"

  bottle do
    manifest_sha256 "2e33967875cc5e1229fed4ca60ccd712d3963b2d616f7e13d37112ca2461e708"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "afc0115ed4754e553bd30c2821ec3189d46c528c64d46abeef2ee0d5c9e0098b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ca938a7b4bdd2c078622efa8e6f82c03dc316e474d5147b0e0016c768b9d7158"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "55e0a12746e3917eb4ac837adf9d2a117e3ead0b6bce6ef08e1c632390e0cc4a"
    sha256 cellar: :any,                 arm64_linux:       "e03259cfce87a6beca35974941b50cb6178a7868c4696df19ce55d71188cddad"
    sha256 cellar: :any,                 x86_64_linux:      "1cbab83e446924986fbca059afc2f6c634db75d15ccdab4d6c365e5b296ae7bd"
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
