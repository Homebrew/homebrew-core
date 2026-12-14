class Tgrep < Formula
  desc "Trigram-indexed grep for fast regex search in large codebases"
  homepage "https://github.com/microsoft/tgrep"
  url "https://github.com/microsoft/tgrep/archive/refs/tags/v1.3.1.tar.gz"
  sha256 "2eb49f98740a4172a9288100769e429b799745686c1a367a3d20c784fd9d39f2"
  license "MIT"
  head "https://github.com/microsoft/tgrep.git", branch: "main"

  bottle do
    manifest_sha256 "46536162a9e205b15c33c3bd9a249236e941aa4c7be50da060802a91d881c835"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e70031fbba7b6afadc13a79c40a5318f53a9235fa3391ecc5109415c4c79687d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6421d3766a9d9f18359723f1c15f9a9f580987618443ae5e68a6407a3dd809a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f2cc713a986352eb514d6a13df6ece517fa092882dd112e5be495917da7094fb"
    sha256 cellar: :any,                 arm64_linux:       "9b5c0645579724e4c9593f49bdaea7dadc8be60092749ced66fe5bd3b76b9833"
    sha256 cellar: :any,                 x86_64_linux:      "764e0c3f0f77d9e3ec81b8dc7c87c395e6886dd828410f407f02e55509045e69"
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
