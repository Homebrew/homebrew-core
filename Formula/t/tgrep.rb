class Tgrep < Formula
  desc "Trigram-indexed grep for fast regex search in large codebases"
  homepage "https://github.com/microsoft/tgrep"
  url "https://github.com/microsoft/tgrep/archive/refs/tags/v1.3.3.tar.gz"
  sha256 "0c752653af67b440dd1220a706f1fc163e08b9c835c00c814f2a5516f9f61de3"
  license "MIT"
  head "https://github.com/microsoft/tgrep.git", branch: "main"

  bottle do
    manifest_sha256 "1f1282cd9275b640323ef0f18978a3c1a59e5126c997257d1d2f22d14455f185"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c7693ccf9b0e5ef6b0306e35ba3fc01dbcb8189db586afe1d1b7488c60e32abd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9b7fca95590ae46d67191eec6e960ba2b69951bdd4721894ddd4b0bcd5852bf0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "861dc6ca63be453f9cb197fc3f52b1a2a50594ec9dfc730dd9e975eeb8059403"
    sha256 cellar: :any,                 arm64_linux:       "f34dbdb86f9e19601cd34765d64525c3ec06e8f57e9cff43770cb8f4dc457f39"
    sha256 cellar: :any,                 x86_64_linux:      "867c19a53188e924b203e9995373f016de9cff7edc77c31567bd365e7734dcbd"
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
