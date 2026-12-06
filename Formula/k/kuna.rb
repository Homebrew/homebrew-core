class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1016.tar.gz"
  sha256 "1e6252e1cfcd366d7b204977be935d01c8496071cb1166e02044ec4b3c2c5e91"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d305358f95ce511e42ed7dc4cde56b3191220f848c9fc4c2df4b3d6108bc0e85"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "712123a030d4316ed8ee65cba55c0b210272780b3236d0f494306bc3b25fe0c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9005dec5a27ec194a07383e47fc235f8e2786c4d6a3231910344d3d382455fa7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "34074a9a6bcc0d6f988d5d2eb27cb514776b15962a5d9de6deb9ab1dba5d5fff"
    sha256 cellar: :any,                 arm64_linux:       "377e1800fa15271f5abfa7ddf9a2a151e3f7e92d11d8609b661829905659fdad"
    sha256 cellar: :any,                 x86_64_linux:      "9dbae24f1a6398e5e19631058809ec067c43a7209c2cd8b46849200e46b10439"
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
