class Tgrep < Formula
  desc "Trigram-indexed grep for fast regex search in large codebases"
  homepage "https://github.com/microsoft/tgrep"
  url "https://github.com/microsoft/tgrep/archive/refs/tags/v1.3.4.tar.gz"
  sha256 "e12eaae1c42410533da3ddcfe45c2cab5d9d2f4092801a065e40831eccdf5e83"
  license "MIT"
  head "https://github.com/microsoft/tgrep.git", branch: "main"

  bottle do
    manifest_sha256 "a4bd4bded05afe294f396519ad01d8da764ddbc01a45c31df33f71844d913079"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a74e99eb8305ff76c9f1dbb396ad2abfbc56eb68c2baeb50ab86cf20cb6ae762"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9ff0c7e84e2409b9e153d026d2c6305ac6c5ab7da2274afbbafc62e6cce7f7f7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6e7e38569b145cb6f18ee03027d4b79314b32e8e60ccb9093e88f4d56a9ccec9"
    sha256 cellar: :any,                 arm64_linux:       "098ef50b153ef6c88a7cd0840393ae6d8f4c369f42d038afa283cdfa2c67d1b8"
    sha256 cellar: :any,                 x86_64_linux:      "99f440c49ef57ac86d8bb1a1c6ec0465a528717b4f3c4ed58721cb9b0827415a"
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
