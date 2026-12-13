class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1019.tar.gz"
  sha256 "34294cfdebc78576a6b43eaa7d335f1510a4ab31b90daa1a4d632d4c2248c600"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "799faa59e86daad7a2eaab0e5ca61ffdc503b887652c92dbf004c631fd0a1540"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ddf639916a0ffef02d17bbc1ce457dbfb89dbef2ebc73ca6e36e5d2c45f2d8b8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fa0f10e11da4f88f9c268a6d5319b340479005815cf337c1ced3a2589259be09"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "809b472d392697137a0e5317f89723e9775be42e90622bd60ea255dc655983df"
    sha256 cellar: :any,                 arm64_linux:       "13a8480626c0e32b7a16d7e6427eacff71aa3cbc5778b208da82cae69b0bf1fe"
    sha256 cellar: :any,                 x86_64_linux:      "30ff53bedb0d0b1a7b146466d10def60e2b61cba38af95f76c4dc961ae5e49e9"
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
