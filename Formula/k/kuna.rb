class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1020.tar.gz"
  sha256 "ea0451833342f11d16bd4187e3c35a81621572dc4ed7845d1eb67bd9b0c0ec0f"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "44ffa6cf1a1c71149e75982a98fda209bffd7daab751bce67cad135d74d0bc17"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1e0234332fbaf064ffd14470b7221589685cb8b39a0bedb8937856f7853306d5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc6f16acc8c09d94865a65e202567af600c6f65b8a10aabd709e8c3c83f06aac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3fae54bcfabbbd795ede4d22978ffb98671b08e2d50cf4e8381b976030e80365"
    sha256 cellar: :any,                 arm64_linux:       "676472cc70319ff76f0191de51a9752e6660ac19b24f746306ba7a46e83bca41"
    sha256 cellar: :any,                 x86_64_linux:      "bfe941cb2652b8e880a5a2f513a16ea8c1ef4dde8efba71d9057971078e39a1b"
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
