class GooseLang < Formula
  desc "Systems programming language with flat, pointer-free data structures"
  homepage "https://aardappel.github.io/goose/"
  url "https://github.com/aardappel/goose/archive/refs/tags/v2026.7.tar.gz"
  sha256 "9d10ec2aec8ca45dc22c774abe49b0e73104df47d94cd69178a13d4de09770bc"
  license all_of: ["Apache-2.0", "LGPL-2.0-or-later"]
  head "https://github.com/aardappel/goose.git", branch: "master"

  bottle do
    manifest_sha256 "a8338e168646cfb02d29074b285c5a392fd431597852ec844c510f4e433b3be1"
    sha256 arm64_golden_gate: "dc6a0f7e5b28c436f882bea9335525088151257b377c6d241c38b18dbfd0bd2a"
    sha256 arm64_tahoe:       "01dd564fe4d8f3d655a25e4c4a3fb266382ca0330f36b517c7ed42c72bb3e7f7"
    sha256 arm64_sequoia:     "26942648b36f7f11d7e62d18f42825f5a96a463fdda0e200356b92c31c338e00"
    sha256 arm64_linux:       "dc3fc48a40f8620f45d9e42c9b137778bd8d6119f5bba417bd41510576bc2787"
    sha256 x86_64_linux:      "17a5372f01a6e2fac380a30d27f5371942feafe9dd09f655e8cff054f1f05307"
  end

  depends_on "cmake" => :build

  conflicts_with "goose", "block-goose-cli", because: "both install `goose` binaries"

  # Fix build with the macOS 15 SDK, which lacks `std::jthread`.
  patch do
    url "https://github.com/aardappel/goose/commit/e1143dfb8a69749866123b926d0c31ae4939627f.patch?full_index=1"
    sha256 "4f28b17d8cf80ce41c584b7735871c481143d405d324156e4db05a2db88081a3"
    type :unofficial
    resolves "https://github.com/aardappel/goose/pull/653"
  end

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
