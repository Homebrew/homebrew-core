class GooseLang < Formula
  desc "Systems programming language with flat, pointer-free data structures"
  homepage "https://aardappel.github.io/goose/"
  url "https://github.com/aardappel/goose/archive/refs/tags/v2026.5.tar.gz"
  sha256 "4d810fff5940c611fd085247457ac686e3d404c5efaa7fdc983ea11982481453"
  license all_of: ["Apache-2.0", "LGPL-2.0-or-later"]
  head "https://github.com/aardappel/goose.git", branch: "master"

  bottle do
    manifest_sha256 "f4dc3ef5e2347acbb1d5984e84d6a04761277af47db3babe87f38dcf799234c4"
    sha256 arm64_golden_gate: "dca0dc8f7ccfe5d2257f0eb0652119e40719556156c03128f8505682041e3f56"
    sha256 arm64_tahoe:       "2eb0cc46dd879586d418a6075654c988652fb05fb126f23c56eecf0850d01711"
    sha256 arm64_sequoia:     "4d098c0a06350454218c6163700f42d219039b825382f53e402160902fae1cb6"
    sha256 arm64_linux:       "c600d7d95d5b5f7b4f9893b076f66182873bd014debc33f5f6a2d68f8de677e0"
    sha256 x86_64_linux:      "e12be830593ecb3b3dec8f02fe66bce9442e23472ae7a5c546612214baa46215"
  end

  depends_on "cmake" => :build

  conflicts_with "goose", "block-goose-cli", because: "both install `goose` binaries"

  deny_network_access!

  def install
    # The compiler looks beside its own binary first, then at these paths instead of the build tree.
    args = %W[
      -DGOOSE_VERSION=v#{version}
      -DGOOSE_STDLIB_PATH=#{pkgshare}/stdlib
      -DGOOSE_TCC_LIB_PATH=#{libexec}/tcclib
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"

    bin.install "build/goose"
    libexec.install "build/tcclib"
    pkgshare.install "stdlib", "samples"
    doc.install Dir["docs/*.md"]

    (man1/"goose.1").write Utils.safe_popen_read(bin/"goose", "help", "--man")
    generate_completions_from_executable(bin/"goose", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/goose version")

    (testpath/"hello.goose").write <<~GOOSE
      fn square(x: i64) -> i64 { return x * x; }

      fn main() {
          var t = 0;
          for x in [1, 2, 3, 4] { t += square(x); }
          print("hello goose ", t);
      }
    GOOSE
    assert_equal "hello goose 30", shell_output("#{bin}/goose hello.goose").strip
  end
end
