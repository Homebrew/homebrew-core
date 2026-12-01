class Sabiql < Formula
  desc "Fast, safe-by-design, driverless, Vim-first DB TUI with ER diagrams"
  homepage "https://github.com/riii111/sabiql"
  url "https://github.com/riii111/sabiql/archive/refs/tags/v3.3.0.tar.gz"
  sha256 "208ed6a7683a32f2cd09db7598075b0d90c801a8237f5006cdcc7a442507ee76"
  license "MIT"

  bottle do
    manifest_sha256 "3cd0dec85ab78f7760895b2a74ab41c9451fa61a4cb1a124779ca31e14e28a36"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5691ac69f207972139e22faa5f2be6ad4da7dc5a39f059fc1762776e02737ecc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bc53e61a1e54f8fe682dd3cd97542cacae5b60b6cdfd8efd8c80992395a006fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8f874d14713a0eac84791d45b29f8056538a21a6e48abb1ce764d6f3c58364a1"
    sha256 cellar: :any,                 arm64_linux:       "358284de410d34b3bb1f9f1626b227fedc610f1d6e24157bedd19d546f0a2fd4"
    sha256 cellar: :any,                 x86_64_linux:      "07de9c589436c2f19e2e7dc80ec8c2506db65dd38d80aad7be311a30247fdd52"
  end

  depends_on "rust" => :build

  uses_from_macos "sqlite"

  deny_network_access!

  def fetch
    system "cargo", "fetch", "--locked"
  end

  def install
    system "cargo", "install", "--no-default-features", *std_cargo_args
  end

  def caveats
    <<~EOS
      PostgreSQL and MySQL support require psql or mysql in PATH.
      ER diagram export requires Graphviz in PATH.
    EOS
  end

  test do
    # sabiql is a TUI application, so only its non-interactive CLI behavior is tested.
    assert_match version.to_s, shell_output("#{bin}/sabiql --version")
    output = shell_output("#{bin}/sabiql update 2>&1", 1)
    assert_match "brew upgrade sabiql", output
  end
end
