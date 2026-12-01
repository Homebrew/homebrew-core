class Tgrep < Formula
  desc "Trigram-indexed grep for fast regex search in large codebases"
  homepage "https://github.com/microsoft/tgrep"
  url "https://github.com/microsoft/tgrep/archive/refs/tags/v1.2.10.tar.gz"
  sha256 "eb804daba1d59438b72ca8ce566d9d2cb60484c4e07cf7181533461baa25a5bc"
  license "MIT"
  head "https://github.com/microsoft/tgrep.git", branch: "main"

  bottle do
    manifest_sha256 "853c690cc6d6901d90598b4b9bf144cc9e73c4c6318c3008c06fcd269c89ebec"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "253978fbf124bfddb02929d86f83f061ec2d08675f1be3e158ad34e1585ee7eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "007814d771f886d2448fc1ef8ab58c2d5d9578aba68f2b78f94706c8d4181626"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2a3935f60a9ab35493f3ad9090fe44934131ebfe02e991a4429b43d4da5d19e6"
    sha256 cellar: :any,                 arm64_linux:       "e1f681b7b3f3ff8c698d3dfed675e3a100609f3395100ac7659c4fe921fed810"
    sha256 cellar: :any,                 x86_64_linux:      "ba2cafcb0d0daaf7afb7c9f5a4d4feb5023d2a271556e959c56aeb85aec28f40"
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
