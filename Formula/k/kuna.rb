class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1018.tar.gz"
  sha256 "78269c4912fea5ddf60a8d6c9951d1ecc13f585e19cd0a021de0bcbc892aaf77"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "9d9458b96560465665bd9659fd1cc513c8863803365ff6501869990b5c4736b2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3781b26c9079332f3a37acb40b84bcdcc1d3aeb40c2c8309f1e3a36dc8c6a9e1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cc8f8fcb9d963b53cdab1aeb58e8fc5106e1ca3442cda3f6491a43c54fd70144"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "781fece2ba4ee2126562193d7b70c58d44b22a73aa16ef8973b90270c341cf41"
    sha256 cellar: :any,                 arm64_linux:       "1ab75e783ab547e252e4e2518925dbd2c7cf4aac9a82c4790450a7e11e7faed3"
    sha256 cellar: :any,                 x86_64_linux:      "f6ea6229b5d91b10002b63f6e5eb85e0af9b1b23a0708c52e31b3a67e190c0c3"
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
