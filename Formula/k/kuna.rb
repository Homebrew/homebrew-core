class Kuna < Formula
  desc "Agent-first decompiler for analyzing native binaries"
  homepage "https://github.com/Noelo-Lab/kuna"
  url "https://github.com/Noelo-Lab/kuna/archive/refs/tags/v1.1024.tar.gz"
  sha256 "cd055f79495af952531a7fc7f669fdd08613c8ef2b64964b6abe9ab9e9f22ed1"
  license "Apache-2.0"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0f7749480b203e0fcdbf489fd507d9d3da8f9aef6f10ed926adbb19545fafb4c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ce87a52fb7449d9a58f018e781de166dff27409aa527abf8e0a35c870cd86697"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0fcbf0be2473464114bb3a60021fa583a9f751f3535e80530a66d5fc31a2a773"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ec67fe2e92b7566b3a4f9ace1255bb1e2a8eec42b47bad02caa4c92cf77bddd4"
    sha256 cellar: :any,                 arm64_linux:       "cfedec4371785a26b9fd90b325aed6110431f673c85b903eb0b376e34b6bac7e"
    sha256 cellar: :any,                 x86_64_linux:      "ba77d22db9a0943b3f0d8fce6938023e02f3dfd3eb7fd9bef55f3f4750c0ad5e"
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
