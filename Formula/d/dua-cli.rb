class DuaCli < Formula
  desc "View disk space usage and delete unwanted data, fast"
  homepage "https://lib.rs/crates/dua-cli"
  url "https://github.com/Byron/dua-cli/archive/refs/tags/v3.1.1.tar.gz"
  sha256 "772c589e0c7b016446b2261849d4b9d629197bd37193d2ca62935f145a54143a"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7190cb295b85730ac6ae9d9e092faf690d0dcce4bcfdb46fb6d0d0106f189c63"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c2acc4ded2a922622a5c435b5e532ef0470b7038eed96c10c93ce7637e3a87df"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6fd5d63431861d5007dfee2ceb21e7b6c9cc784fa7e3e6b08038cbf6ae94bf62"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba41b3e939c0f1885e7d13689c2d6a2618cb8646b6cca62b190271bd76f60174"
    sha256 cellar: :any,                 arm64_linux:       "a7d38ef0cf6617b1bb4f9400ce31f5359d3d6cab2316e4b23963a92a9530aeff"
    sha256 cellar: :any,                 x86_64_linux:      "3065767715205243f5540885405c9461f95e8f696f09cf6712aa9e1722682f41"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"dua", "completions", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    # Test that usage is correct for these 2 files.
    (testpath/"empty.txt").write("")
    (testpath/"file.txt").write("01")

    expected = %r{
      \s*0\s*B\s*#{testpath}/empty.txt\n
      \s*2\s*B\s*#{testpath}/file.txt\n
      \s*2\s*B\s*total\n
    }x
    assert_match expected, shell_output("#{bin}/dua -A #{testpath}/*.txt")
  end
end
