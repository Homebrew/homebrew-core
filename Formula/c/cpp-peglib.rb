class CppPeglib < Formula
  desc "Header-only PEG (Parsing Expression Grammars) library for C++"
  homepage "https://yhirose.github.io/cpp-peglib/"
  url "https://github.com/yhirose/cpp-peglib/archive/refs/tags/v1.32.0.tar.gz"
  sha256 "071f48f8b5ad2c97257ed747f5aecd6a9f672a91d2d66c0e6923e3008bbfa653"
  license "MIT"

  bottle do
    manifest_sha256 "3fdf712cccbc3587b48950b069d8a6e9ca7be38fb99a3e14384f7f754f38b847"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5a37c29bd7ea12e11a224846d1d56def01cbe021a741bd8504b62c744b8b5b5e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cee95537c8f93df3771a3d074c1ab442811998388d090b3e3c747019b42a18d0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "803d72728d26c27913acc46ebf4396042076fde8cebdebe99e03dc03642ca807"
    sha256 cellar: :any,                 arm64_linux:       "8f477a7e1e5216a353ba2234202aa0a02a508e3179375adcdde1ace9331bd938"
    sha256 cellar: :any,                 x86_64_linux:      "50dfbcb6cf62a6b94bcc15a8bb99886cfc35258a0c0bcf18fe8756df914b6340"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %w[
      -DBUILD_TESTS=OFF
      -DPEGLIB_BUILD_LINT=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    bin.install "build/lint/peglint"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <peglib.h>

      int main() {
        peg::parser parser(R"(
          START <- [0-9]+
        )");

        std::string input = "12345";
        return parser.parse(input) ? 0 : 1;
      }
    CPP

    system ENV.cxx, "-std=c++17", "test.cpp", "-I#{include}", "-o", "test"
    system "./test"

    (testpath/"grammar.peg").write <<~EOS
      START <- [0-9]+ EOF
      EOF <- !.
    EOS

    (testpath/"source.txt").write "12345"

    output = shell_output("#{bin}/peglint --profile #{testpath}/grammar.peg #{testpath}/source.txt")
    assert_match "success", output
  end
end
