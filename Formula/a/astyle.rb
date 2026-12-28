class Astyle < Formula
  desc "Source code beautifier for C, C++, C#, and Java"
  homepage "https://astyle.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/astyle/astyle/astyle%203.6/astyle-3.6.30.tar.bz2"
  sha256 "0036c79b9ec127c2650a445d67e348eb37e4e2cc29a1f0daac6ec2cb7b1dc793"
  license "MIT"
  compatibility_version 1
  head "https://svn.code.sf.net/p/astyle/code/trunk/AStyle"

  livecheck do
    url :stable
    regex(%r{url=.*?/astyle[._-]v?(\d+(?:\.\d+)+)(?:[._-]linux)?\.t}i)
  end

  bottle do
    manifest_sha256 "c45693130a07e7907f6758b2b74e0a4a58141143f4e15877e16b4a34b5babfa2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6bcbdaa2ff4177303393461fb8dddd0af4da5692a9a3045ea56b28c8ecf23cf5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1f6d2b9efaf3edaa1b0478b82176005aca585c393e65259dec32f95d1ed3168c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d73d389b7be6c856d71ef277e14460c15e347819962a6368f6ce1ef6eb95db67"
    sha256 cellar: :any,                 arm64_linux:       "f6fca0c777720704477b9a4806b86ef8c15e6c0dfb32e9346f318c838e9d6c71"
    sha256 cellar: :any,                 x86_64_linux:      "cb9886ac90656cddc1990f8bf2d4579bf9f76ce87283c8204d06b3ce85f7d06d"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    man1.install "man/astyle.1"
  end

  test do
    (testpath/"test.c").write("int main(){return 0;}\n")
    system bin/"astyle", "--style=gnu", "--indent=spaces=4",
           "--lineend=linux", testpath/"test.c"
    assert_equal File.read("test.c"), <<~C
      int main()
      {
          return 0;
      }
    C
  end
end
