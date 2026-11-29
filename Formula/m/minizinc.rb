class Minizinc < Formula
  desc "Medium-level constraint modeling language"
  homepage "https://www.minizinc.org/"
  url "https://github.com/MiniZinc/libminizinc/archive/refs/tags/2.11.0.tar.gz"
  sha256 "9c88aa270864d78c4f39437533796f5bf60bf71bec78f02685742b2c44aeba26"
  license "MPL-2.0"
  revision 1
  head "https://github.com/MiniZinc/libminizinc.git", branch: "develop"

  bottle do
    manifest_sha256 "cf30bdd94f164d4eae4c7aa557034b38743a67cf32701d70e3052ea5112a2b2c"
    sha256 arm64_golden_gate: "2113a431192b4e1c142472a1ac7b668f83569f8e4cf145c04ff5a5f0ea198489"
    sha256 arm64_tahoe:       "66d9dc7982479c46c7976694cafd1ce33e136295793cf065f41aa331523dbdf2"
    sha256 arm64_sequoia:     "892a2be39bc381bf0e8610a502c56b1fa1b3b827a63dc2ad1c35cc67157ae47e"
    sha256 arm64_linux:       "7ebdf661a44160f4bc351d71f631f0862c6c12c9d6094a654cae6714bf87d24e"
    sha256 x86_64_linux:      "17a4fa65d9c2538a717ebc5428f0a315f92aba5bc19e5e2ae16ca60c6ec05d02"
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
