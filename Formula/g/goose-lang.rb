class GooseLang < Formula
  desc "Systems programming language with flat, pointer-free data structures"
  homepage "https://aardappel.github.io/goose/"
  url "https://github.com/aardappel/goose/archive/refs/tags/v2026.7.tar.gz"
  sha256 "9d10ec2aec8ca45dc22c774abe49b0e73104df47d94cd69178a13d4de09770bc"
  license all_of: ["Apache-2.0", "LGPL-2.0-or-later"]
  head "https://github.com/aardappel/goose.git", branch: "master"

  bottle do
    manifest_sha256 "4187ce367d6acf91f01f4ce9069a0e5f138214347b4d99ded1924be6ceb75f0c"
    sha256 arm64_golden_gate: "3402879491c592a7ccad5dcb8ca7197dc3fdc99384662f42791245d8b623c94e"
    sha256 arm64_tahoe:       "3d75aa719d92d8738cf1f6b6b9a79888399ababa2c055991ddec968a0d04e219"
    sha256 arm64_sequoia:     "7c72f3737b3a8e27115909b662fa1e67ff44556bc49af0da35ef5d368acdb540"
    sha256 arm64_linux:       "ba4ebbc77899dafd0cf4c1fb33aa2dffefeb97321d43a20ea1ed406d6d92abc6"
    sha256 x86_64_linux:      "7a847e48a8218928225e8b165a9f01d71f8d3d42e6c61d44d27cc87ebba9d7f7"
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
