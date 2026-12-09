class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1017.tar.gz"
  sha256 "3683c5c870964b9beeb8b1dd583070e74f6e0bdd4821bcde6b1b2389b3ce875f"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ea6216152137499a0c26f7df8b68c3eafe11a54c110076f68c22906dff404fe3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b034224d678d1f4c153196d4c3d9eb6c03fab926afa01736e9e298c3f2417344"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21d01fb92457149f8ab986d02bca47430b37b96315578e2864d6589ab3b0740e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "25492aee00fb5bb142f10623e0d09cd105450591c3fbc96a171243d4d81bdc2e"
    sha256 cellar: :any,                 arm64_linux:       "0ef4ac08938a21120a784e2933235d4c4c9c2e99c048e09a6cbe0cc2d54b6be3"
    sha256 cellar: :any,                 x86_64_linux:      "a604e834dc84522c4b48039768ff773b4a1dc93a5127e823a2979fca01a162b2"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    cd "decompiler" do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    ENV["KUNA_VERSION"] = version.to_s
    system "make", "specs"

    cd "decompiler" do
      system "cargo", "install", *std_cargo_args(path: "crates/kuna-cli", features: ["embed-specs"])
    end
  end

  test do
    (testpath/"input.c").write <<~C
      int main(void) {
        return 42;
      }
    C

    system ENV.cc, "-O0", testpath/"input.c", "-o", testpath/"input"
    output = shell_output("#{bin}/kuna decompile #{testpath}/input main")
    assert_match(/return\s+(?:42|0x2a)\b/, output)
  end
end
