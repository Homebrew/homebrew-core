class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1014.tar.gz"
  sha256 "52ec6acb760fc19764d207623572bd26d5df53909e404184956a7bd26559027c"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "486ad05257692ac53c22ded4bedf82774c0cf7b59884a633b13b172085702bfd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3b5314b907dc4f9bb16d96490233e0e3d26ee2dc30f14b5a44d5312c7ff9d0d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "168cafa3c4c2b95d4d4edcf2b04dc0e7be1f0fea74a2daa0adb3cbb53acccc11"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "459af7bd3a2cf81fe07d09aee98d86d8e0886cd2fc817b2cde770703ce362e6d"
    sha256 cellar: :any,                 arm64_linux:       "92df40b5281e1b20aba5462329bad6461bb59cec82f834cec0a63fa4a1fb8c13"
    sha256 cellar: :any,                 x86_64_linux:      "7c3b1e5d9b8a8d1061e9d530c54dd34279cc5e3938096747a5d13b0951ed931f"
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
