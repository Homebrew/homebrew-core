class Tgrep < Formula
  desc "Trigram-indexed grep for fast regex search in large codebases"
  homepage "https://github.com/microsoft/tgrep"
  url "https://github.com/microsoft/tgrep/archive/refs/tags/v1.3.2.tar.gz"
  sha256 "48a47b2bd4fb70d64322dad7ab5bc69a3ba18b415af9b62ac4fec92fcd2c33bb"
  license "MIT"
  head "https://github.com/microsoft/tgrep.git", branch: "main"

  bottle do
    manifest_sha256 "67c046d4c44cddbb5d0e7a5b9d5b88a41b04073de2efee6f403a5f9f933a2d9d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f984b3021a2524f893678803c06b641c73470b75a28e31c37f17e72b99681518"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b6dc8e70e8c8acaeadc3ce6b8fd39a27faa57cbc9483dc6f1cc8e16bd006b866"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b9682e55fabb46fb0d671ce52a7912b2c2309aab50065628a4709712ec334ca4"
    sha256 cellar: :any,                 arm64_linux:       "3249d2d0dfef47ef61c350c9c637bde050fc039aecad9d35d3f93a6418c01148"
    sha256 cellar: :any,                 x86_64_linux:      "8dd3ee96b41fe5752d0f2c4533474d99901c4d91b691deb6d030833e5afd56b0"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", "--locked"
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "tgrep-cli")
  end

  test do
    (testpath/"src").mkpath
    (testpath/"src/main.rs").write <<~RUST
      fn main() {
          println!("hello trigram");
      }
    RUST
    (testpath/"src/lib.rs").write <<~RUST
      pub fn helper() -> u32 { 42 }
    RUST
    (testpath/"notes.txt").write "nothing to see here\n"

    system bin/"tgrep", "index", testpath

    matches = shell_output("#{bin}/tgrep 'hello trigram' #{testpath}")
    assert_match "src/main.rs", matches
    assert_match "hello trigram", matches

    assert_match version.to_s, shell_output("#{bin}/tgrep --version")
  end
end
