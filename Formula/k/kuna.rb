class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1025.tar.gz"
  sha256 "aed862cbfab210a763332b843b500ca88ff34c1f5741c298eaf45d4ce6e59197"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "be7b3ea5ca1800aab01618fbbd04a157796b6c57207920a1f621d7932ded8a6c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e346831e9e3d5bce09bbc67f23c2041ef98e5ec1f7ef7869a1f7886176dfd4c0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c6d22d43fe7fd59f0af7e8d6ce708aa2f00ac0038fabe9b7247a34e5a9c50c62"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3ffc19b769cbc442b6df51d3cfbf17c1ac0741e190bd149159601d6e9ad5d131"
    sha256 cellar: :any,                 arm64_linux:       "bb8c0941dfb48181dc804471477816cab9424bf283d402c271221572a31cd554"
    sha256 cellar: :any,                 x86_64_linux:      "8418c8097de2ebea2a8a10d6336d8c94a2bfc783d7b733c11c56e124ef2cd895"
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
