class Minizinc < Formula
  desc "Medium-level constraint modeling language"
  homepage "https://www.minizinc.org/"
  url "https://github.com/MiniZinc/libminizinc/archive/refs/tags/2.11.1.tar.gz"
  sha256 "c28f63d3e1329e0eff8c2863678f0447d7668049efbbcc2d6764e0be9e41edf9"
  license "MPL-2.0"
  head "https://github.com/MiniZinc/libminizinc.git", branch: "develop"

  bottle do
    manifest_sha256 "a0f9328cb11b340aa5bcbbc342546ea649aa230601fd9196813a466925ea9674"
    sha256 arm64_golden_gate: "1c741f036230fae577cbdcbb60514b47708a956694373db2b6f8414caa7a881d"
    sha256 arm64_tahoe:       "3992c635c5e57e0abed035d3c14b75032459ec33ec8c5820e9df75eba9b0d0cb"
    sha256 arm64_sequoia:     "b4eaba5db6bbf5b1b0ccd5beaccedfbb5358c1fde34c5e1fdb2b6ddd20c1e090"
    sha256 arm64_linux:       "b87e26fe2fef562b096229ecfb87e81c6a5a8aa4881ff86864a89c8704441b8c"
    sha256 x86_64_linux:      "d3b674e902e8de49759c3a001fa7ece858037b5db4a052fa7b5ace91d1bf9693"
  end

  depends_on "cmake" => :build

  depends_on "cbc"
  depends_on "cgl"
  depends_on "clp"
  depends_on "coinutils"
  depends_on "gecode"
  depends_on "osi"

  resource "tree-sitter" do
    url "https://github.com/tree-sitter/tree-sitter/archive/refs/tags/v0.26.12.tar.gz"
    sha256 "428e2b182fe38eddc100d8bd851e47c96921a69281b66abafc25ba4b0aaeeeab"

    livecheck do
      url "https://raw.githubusercontent.com/MiniZinc/libminizinc/#{LATEST_VERSION}/cmake/targets/libminizinc_parser.cmake"
      regex(%r{tree-sitter/archive/refs/tags/v?(\d+(?:\.\d+)+)\.t}i)
    end
  end

  resource "tree-feller" do
    url "https://github.com/Dekker1/tree-feller/archive/refs/tags/v0.1.1.tar.gz"
    sha256 "4a6b463da95ec6a9a1014732df6e77dabdb5e20c95cd9005107d1d4596e92cf9"

    livecheck do
      url "https://raw.githubusercontent.com/MiniZinc/libminizinc/#{LATEST_VERSION}/cmake/targets/libminizinc_parser.cmake"
      regex(%r{tree-feller/archive/refs/tags/v?(\d+(?:\.\d+)+)\.t}i)
    end
  end

  deny_network_access!

  def install
    (buildpath/"tree-sitter").install resource("tree-sitter")
    (buildpath/"tree-feller").install resource("tree-feller")

    # Avoid overlinking to `qtbase` via Gecode's exported CMake targets
    ENV.append "LDFLAGS", "-Wl,-dead_strip_dylibs" if OS.mac?

    args = %W[
      -DMZN_USE_MIMALLOC=OFF
      -DFETCHCONTENT_FULLY_DISCONNECTED=ON
      -DFETCHCONTENT_SOURCE_DIR_TREE-SITTER=#{buildpath}/tree-sitter
      -DFETCHCONTENT_SOURCE_DIR_TREE_FELLER=#{buildpath}/tree-feller
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"satisfy.mzn").write <<~EOS
      array[1..2] of var bool: x;
      constraint x[1] xor x[2];
      solve satisfy;
    EOS
    assert_match "----------", shell_output("#{bin}/minizinc --solver gecode_presolver satisfy.mzn").strip

    (testpath/"optimise.mzn").write <<~EOS
      array[1..2] of var 1..3: x;
      constraint x[1] < x[2];
      solve maximize sum(x);
    EOS
    assert_match "==========", shell_output("#{bin}/minizinc --solver cbc optimise.mzn").strip
  end
end
