class Tbox < Formula
  desc "Glib-like multi-platform C library"
  homepage "https://tboox.top"
  url "https://github.com/tboox/tbox/archive/refs/tags/v1.8.3.tar.gz"
  sha256 "5c9789729047e80e90b221f9f511004b8647d993793cfb5943550ecd19a2ff23"
  license "Apache-2.0"
  head "https://github.com/tboox/tbox.git", branch: "dev"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "375ce50d63b24fc8495cafcdc5cd2c6b44c01286dd0a66ada5338d0d2900162b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eeccc890daca6000f1e101e55f79cb6ae945709c40178fd3aeb113dfb403c20c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3a5afda62c72b2290f05d66d09a9eb0c01fe9a98f484f06579749cc431cb762f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6e59219b7fd04a7fbae576c73957bf58cc3eec4177f0243c9cd4237325541e8c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cbc770b3250bd4ff903b47d3f31a5dfa1b529c4f65073a44bde80417324dc4d5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "393d1438652f8e64e831b62bf2035b1b0dfc1185cac7307d1f7aca3315442903"
  end

  depends_on "xmake" => :build

  deny_network_access!

  def install
    system "xmake", "config", "--charset=y", "--demo=n", "--small=y", "--xml=y",
           "--cflags=-Wno-error=misleading-indentation"
    system "xmake"
    system "xmake", "install", "-o", prefix
  end

  test do
    (testpath/"test.c").write <<~C
      #include <tbox/tbox.h>
      int main()
      {
        if (tb_init(tb_null, tb_null))
        {
          tb_trace_i("hello tbox!");
          tb_exit();
        }
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-ltbox", "-lm", "-pthread", "-o", "test"
    assert_equal "hello tbox!\n", shell_output("./test")
  end
end
