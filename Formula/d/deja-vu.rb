class DejaVu < Formula
  desc "Local searchable memory over the session histories of coding agents"
  homepage "https://github.com/vshulcz/deja-vu"
  url "https://github.com/vshulcz/deja-vu/archive/refs/tags/v0.25.3.tar.gz"
  sha256 "1413490bb4bbf8c3e33431e0f86962cd21ea3eb611834ae34742926e5affb83d"
  license "MIT"
  head "https://github.com/vshulcz/deja-vu.git", branch: "main"

  bottle do
    manifest_sha256 "9d9e63ef8437fe268385f4818a20e14af54f4efd0d1a382e81beccdbe4b089e3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2b8d36dbb44cae4a4c2cd96a5f108da232b3bf8124213804b95e4fbfc15e093b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2b8d36dbb44cae4a4c2cd96a5f108da232b3bf8124213804b95e4fbfc15e093b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b8d36dbb44cae4a4c2cd96a5f108da232b3bf8124213804b95e4fbfc15e093b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ece7998558f2638fe3dfe211cd2c12b59a2b6c8633bcea0f98b4da4fd5122b0b"
    sha256 cellar: :any,                 x86_64_linux:      "74d9132df28942452587dc3a3978e098da46ab53c6f9cf54e82c6b7cfdbb6114"
  end

  depends_on "go" => :build

  conflicts_with "deja", because: "both install `deja` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"deja"), "./cmd/deja"

    generate_completions_from_executable(bin/"deja", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/deja version")
    assert_match '"schema_version": 2', shell_output("#{bin}/deja doctor --json --offline")
    assert_match "no matches", shell_output("#{bin}/deja search nothing-is-indexed-here 2>&1")
  end
end
