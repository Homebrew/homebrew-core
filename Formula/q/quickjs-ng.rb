class QuickjsNg < Formula
  desc "QuickJS, the Next Generation: a mighty JavaScript engine"
  homepage "https://quickjs-ng.github.io/quickjs/"
  url "https://github.com/quickjs-ng/quickjs/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "99e20b45dc75293abad3a795957de1a5302e16bdbc707c93550aaf20c9891baf"
  license "MIT"
  compatibility_version 1
  head "https://github.com/quickjs-ng/quickjs.git", branch: "master"

  bottle do
    manifest_sha256 "d111cd88b3a987776b508440d6661f245c5e5f6c81e126130e9c33e307f17288"
    sha256 cellar: :any, arm64_golden_gate: "ffa8e58c01868783002b13870b3646524d237b8926e5d224b6869ff8cbb51636"
    sha256 cellar: :any, arm64_tahoe:       "e1b7743ebc0902fc7d8a5bd1ed71b682c093e77121ab3c040f6bc5082b556f93"
    sha256 cellar: :any, arm64_sequoia:     "bbda12b303546e96d4bdcecedfab6bbd35964307ec70d4a261741caaaf236dd0"
    sha256 cellar: :any, arm64_linux:       "6bb9396df6108c163c0bdd658958d70dcb78702455e26f73e9dd463cd129b119"
    sha256 cellar: :any, x86_64_linux:      "e1b5c6d6ff9831d14e87d883aaa97b1e66506feb0f8e1049fcbc5af9509dfecc"
  end

  depends_on "cmake" => :build

  conflicts_with "quickjs", because: "both install a `qjs` binary"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
      "-DBUILD_SHARED_LIBS=ON",
      "-DQJS_BUILD_LIBC=ON",
      "-DCMAKE_MACOSX_RPATH=OFF",
      *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    output = shell_output("#{bin}/qjs --eval 'const js=\"JS\"; console.log(`Q${js}${(7 + 35)}`);'")
    assert_match "QJS42", output

    test_file = testpath/"test.js"
    test_file.write "console.log('hello');"
    system bin/"qjsc", test_file
    assert_path_exists testpath/"out.c"
  end
end
