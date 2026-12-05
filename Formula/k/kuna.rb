class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1015.tar.gz"
  sha256 "a57245c8a2dc863e9e558f7fa507a07228b1d887c291ad5d2d2076b91915fb3c"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d51aed9bbdc21f2f82510db12aafdb44e2835bad83f4cea947cac121f6e76369"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "99ad02d388901010e4db824182152343aca2a96bd3386260d8b94f573162636e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f56341fb926fbfe02b4304f0be6319a40ed541ca314d957271885af415bf971b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e67104e94e997b731042ca490106e9f72426cad759c0201b165d1b8d2e63f7e2"
    sha256 cellar: :any,                 arm64_linux:       "2bea34d5d95352f8563ecdec2193fb5bd30eaddd5cfd770002785be139dc3afb"
    sha256 cellar: :any,                 x86_64_linux:      "c5a23bd8994789be58567d1c37926f84f3a67e3c272dacb00ab8e7a0bce14221"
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
