class Tgrep < Formula
  desc "Trigram-indexed grep for fast regex search in large codebases"
  homepage "https://github.com/microsoft/tgrep"
  url "https://github.com/microsoft/tgrep/archive/refs/tags/v1.3.0.tar.gz"
  sha256 "bc38c0e8166055e5f3285eac1ae0bc433ebf6e4c55e612fc026c43ea27f44458"
  license "MIT"
  head "https://github.com/microsoft/tgrep.git", branch: "main"

  bottle do
    manifest_sha256 "be55e6170784bad04430eccf0eff75f070361a4b752e6a1aeb2822535d2f6bd9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "595d5681305384c2115766eda37086e4f5ef1f346a7cc9230efbaac5bb2ea97c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "51cbc95b3f097499ed5299bebf25a74fb0b6e2509fededea0296c1785b8f6123"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fc6fd50b6f302ef271b5b5c54f48f473f35fa6fc860512029513648615cd2baf"
    sha256 cellar: :any,                 arm64_linux:       "30008d072893ed9116d0be6a7abdcb4cf4383cee42c5cd7efe58c3b363142d47"
    sha256 cellar: :any,                 x86_64_linux:      "484e1d5e22a4492d0590cca1237fd6a18cb11a389cf6c713f23233b7fb324fa6"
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
