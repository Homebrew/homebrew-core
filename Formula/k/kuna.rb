class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1022.tar.gz"
  sha256 "696c045d3429bcf78136c817d64f91a3e264b75d67e48637c2189ef831ac5626"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "567e399081974234e5a212bf61b94d2076978e97fc190ccaf2106e0af5f9a564"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "368db619a9d97c3caa49a604f0001814b76cf8ef92337d0073e8cf02b2dcfca6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9b9884c1f93e852540e9e7ffb1aad01a360cdb330c3b667b8458d7d3092726bf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e49d31d2f9f4b10fe1842bd8a3c363d4a6fa189b87cff3bc015be5114532ed83"
    sha256 cellar: :any,                 arm64_linux:       "57018a7340360ce104e6d860b52fff86c8e2a3543a42bb90e8e0ef824f4f61d7"
    sha256 cellar: :any,                 x86_64_linux:      "d594d3bb53ebd37d363e00f7f093ac546d14f1d5cbb89b26494bc3dd76883b65"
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
