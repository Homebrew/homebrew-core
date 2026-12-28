class Cbmc < Formula
  desc "C Bounded Model Checker"
  homepage "https://www.cprover.org/cbmc/"
  url "https://github.com/diffblue/cbmc.git",
      tag:      "cbmc-6.11.0",
      revision: "820ff0f555b43fb78e0cd9332e498461bd14244b"
  license "BSD-4-Clause"

  bottle do
    rebuild 1
    manifest_sha256 "1c07eb814dc3fb717adc6f1efc57b386dc49f09b1cd375a9ea9ec381fdaae729"
    sha256 cellar: :any, arm64_golden_gate: "20d38a72fe8c736391948ce7e49ce404482785583df044fced51ff9dab67c2b5"
    sha256 cellar: :any, arm64_tahoe:       "5115e8a09b1ba1777227054889e95b971543775c67954ddf2a7a714a87cf3340"
    sha256 cellar: :any, arm64_sequoia:     "3a1acba234ec52a331eb0d3c151e92c557f9b0a574e1e8ef0fa2b4ff5fcefa55"
    sha256 cellar: :any, arm64_linux:       "0a7da6e0168eb59a50976cbb955d86d5b63e9fc06d382c513beed2a2632698f9"
    sha256 cellar: :any, x86_64_linux:      "e17a75ac402bbb1de5b428c1b6267a1c3003c68ee334d0c5923128f1ccd04091"
  end

  depends_on "cadical" => :build
  depends_on "cmake" => :build
  depends_on "maven" => :build
  depends_on "openjdk@21" => :build
  depends_on "rust" => :build
  depends_on "minisat"

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build

  # Apply open PR to build with brew minisat
  patch do
    url "https://github.com/diffblue/cbmc/commit/11bd126b3704fdc5ed71ca3f17ade721fe694228.patch?full_index=1"
    sha256 "070fee34c38d5571a8e2c0d70d2782d630cc776d77de1337b16f08f4b8144080"
    type :unofficial
    resolves "https://github.com/diffblue/cbmc/pull/9870"
  end

  deny_network_access!

  def fetch
    ENV["JAVA_HOME"] = dep("openjdk").opt_prefix

    # `mvn dependency:go-offline` didn't work so running mvn commands with network access
    cd "jbmc/lib/java-models-library" do
      system "mvn", "-Dmaven.test.skip=true", "package"
    end
    cd "jbmc/regression" do
      system "mvn", "-Dmaven.test.skip=true", "package"
    end
  end

  def install
    ENV["JAVA_HOME"] = dep("openjdk").opt_prefix

    system "cmake", "-S", ".", "-B", "build",
           "-DCMAKE_C_COMPILER=#{ENV.cc}", # upstream will bypass shim if unset
           "-Dsat_impl=system-minisat2;system-cadical",
           *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # lib contains only `jar` files
    libexec.install lib
  end

  test do
    # Find a pointer out of bounds error
    (testpath/"main.c").write <<~C
      #include <stdlib.h>
      int main() {
        char *ptr = malloc(10);
        char c = ptr[10];
      }
    C
    assert_match "VERIFICATION FAILED",
                 shell_output("#{bin}/cbmc --pointer-check main.c", 10)
  end
end
