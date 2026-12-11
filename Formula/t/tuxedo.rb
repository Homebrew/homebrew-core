class Tuxedo < Formula
  desc "Fast, keyboard-driven terminal UI for todo.txt"
  homepage "https://github.com/webstonehq/tuxedo"
  url "https://github.com/webstonehq/tuxedo/archive/refs/tags/v2026.12.1.tar.gz"
  sha256 "02ee9e98673432c7bb1b8b1132f06f34f29f909c4a627c5d9449759d7ea13526"
  license "MIT"
  head "https://github.com/webstonehq/tuxedo.git", branch: "main"

  bottle do
    manifest_sha256 "e94bf33ed94d4aaa6c7068518cb3555885f0cd450345f2fb0429540f48e14bb5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "945ffcca5f3fb347f7123144914ad1a2740326888a9669be3aceb65eefccb76a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c86861abbc175c6454fdd76a2c7101cf9b6dc6f4600af9fbc0a77de68cb9df1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4fc2e52da1fb136fb17237ddfd2c0cef43956651961d7f11a0823b1989a2a5eb"
    sha256 cellar: :any,                 arm64_linux:       "1976b42a31c40f50efd5d8b3a3609c214622e4a9b069d0607bcb9712a213f04e"
    sha256 cellar: :any,                 x86_64_linux:      "84d4d269b1df02f57c768fc93586323138631a48a85fc145ce2191e1bda406ce"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    touch testpath/"todo.txt"
    system bin/"tuxedo", "add", "Hello from Homebrew"
    assert_match "Hello from Homebrew", (testpath/"todo.txt").read

    assert_match version.to_s, shell_output("#{bin}/tuxedo --version")
  end
end
