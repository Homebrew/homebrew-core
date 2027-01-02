class Ryl < Formula
  desc "Fast YAML linter and formatter written in Rust"
  homepage "https://ryl-docs.pages.dev"
  url "https://github.com/owenlamont/ryl/archive/refs/tags/v0.32.0.tar.gz"
  sha256 "182d6bddebc08d269d132f4261f9dafdf0aa34946f5ac04a452d61159a0f8a26"
  license "MIT"

  bottle do
    manifest_sha256 "e39293ddf6e72dda8bd44bf6cc9e131d4ce4dbcd10d9778f912ca70b7402a25a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2e9f8a901ca3e0abbdb38712afc2c5ad5e3cf7d00c8656ce20456a79cb678588"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6375b30cd873f175a6463ea58e18f7d65df6262cc46cc13c5f3bc2f5caf0fd0c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d65469870afbf921dbd57707c6ac72198f28ce2a5d6b8454e3afc85ded91f8a2"
    sha256 cellar: :any,                 arm64_linux:       "3fd57502ebbf7ebd7edf599ad48a3c8a1bbbb690943df5a738b451ac6999cb6f"
    sha256 cellar: :any,                 x86_64_linux:      "9c997dc31efd409046ccbcca0c09cea47164ed0cb461a7a0dfabbd7fc712d2c6"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"ryl", "--generate-completions")
  end

  test do
    (testpath/"valid.yaml").write <<~YAML
      %YAML 1.2
      ---
      ...
    YAML
    system bin/"ryl", "check", "--enable", "ALL", "valid.yaml"
  end
end
