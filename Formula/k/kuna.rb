class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1021.tar.gz"
  sha256 "221eb097eb4a992c44fb76838a9f55a78451501f48169462f01a42e96b7f52e3"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e03f727ad6e8ac2123853b43b684339cf37aa6990002f7c31eddb3321a89773c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1db572b7b0dfc4ac92f10f5e2eaf715b8bc7a5352bb06695e1e9456a6a261b9c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1db5a48fee2b984a00bc416be1a470beebba405d1a961075a12dfdc44e0d8778"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d1740961d40ced482c7983e7b937e4faccc5f0c4e1e9bccf5bed80880ee1657d"
    sha256 cellar: :any,                 arm64_linux:       "483c946f9b65b72c2dabf355c2d2e4404ac1828d4ef5b1888ea7fc16d470762e"
    sha256 cellar: :any,                 x86_64_linux:      "3544212f49a2cbb26eaa1e4edca10f0268cf5e403344b5ed651d500b6c225640"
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
