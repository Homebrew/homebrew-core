class GooseLang < Formula
  desc "Systems programming language with flat, pointer-free data structures"
  homepage "https://aardappel.github.io/goose/"
  url "https://github.com/aardappel/goose/archive/refs/tags/v2026.8.tar.gz"
  sha256 "7d293a1f1e3953b7bc8c939678d974944a666f1566d4eb68e0906b156a2e334a"
  license all_of: ["Apache-2.0", "LGPL-2.0-or-later"]
  head "https://github.com/aardappel/goose.git", branch: "master"

  bottle do
    manifest_sha256 "2eb147deae82116f45c46ad36555a72bbdccef60f32db382d99f85fb639092b3"
    sha256 arm64_golden_gate: "4adeef9c594f3b57104f29277ac0f4b1f9ca71586759938275ef0a23b642c818"
    sha256 arm64_tahoe:       "4ca5f80447b163842ce212abdffe9b372c8129b040167743f3f1218edcaac24a"
    sha256 arm64_sequoia:     "8d8bf9145deb306401bb0a8fcbad608ecad47d2464659acbae543b0b16f205a1"
    sha256 arm64_linux:       "53b0780c0b3db3c29cd1154ee7da6db60fe521d5237f577ad1db98e46157df3a"
    sha256 x86_64_linux:      "a8371619494e01f011f55f5575fdfdc3662cff28d33f7092bb2a5de88975429b"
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
