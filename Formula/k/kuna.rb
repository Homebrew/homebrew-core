class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1023.tar.gz"
  sha256 "1c365e4101e2e311ea43384f8564d99bbde837fe1f09cce0c35bf074fc1ee144"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "42aa2d3709a354e308a335e3ccf503931fe87716c67c9a47082da5c9ca794d77"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7b87c6a74647c96890a3cca2d3db95392fc38944f5d90a727a184cec0afec2c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "916b5368d71bedacbe63ac66211680ddc84b053c3d16dff5ccaa05d9e479a61f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7d5263c51f19f855190749551c7081677cf3e5548830fc9d370168e41a7fcef9"
    sha256 cellar: :any,                 arm64_linux:       "5a6edffe7a351dadfc76e53335b58eb8629bca886c639bb08ba0e5097b1005be"
    sha256 cellar: :any,                 x86_64_linux:      "60cc0d0ad449bec922a7f050c7567b1973f9666092e9c6b52f0e81ae2b88af30"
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
