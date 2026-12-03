class DuaCli < Formula
  desc "View disk space usage and delete unwanted data, fast"
  homepage "https://lib.rs/crates/dua-cli"
  url "https://github.com/Byron/dua-cli/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "6ec2375fe0fbddacb464215a7029bbe9898c6b78ae182229660e3c3c729a6966"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "230b3d6b5284bcb2e3022fe5930c9ded72ff8a3120a7407ead316e85323bad14"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "647833e11d26aef973838e85879abfcf2829e74a452054358949e01083117f84"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e7899db0f48d20df798fd1c6627f21cbd3d36ca1ee736bfe2b4e610a0439731d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bfac79212d97db67be3e6c60a05f193a5c6d3f25294f9f16280e99af355c0c79"
    sha256 cellar: :any,                 arm64_linux:       "7d5f72de0aaefd9c691c1f1f36460ffd2e26f47dfe5688a23c556193934d46a8"
    sha256 cellar: :any,                 x86_64_linux:      "1e6bafc98662b5bbd7b1a9d3a99a1901b464a1d4440a6a20aa9380d9ebe3ba11"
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
