class Ttl < Formula
  desc "Modern traceroute/mtr-style TUI with hop stats and ASN/geo enrichment"
  homepage "https://github.com/lance0/ttl"
  url "https://github.com/lance0/ttl/archive/refs/tags/v0.28.0.tar.gz"
  sha256 "8bb3cffa3bfa8faca4a7e12ce0fc4e8689502d6c42309a32953dd74141301004"
  license "MIT"

  head "https://github.com/lance0/ttl.git", branch: "master"

  bottle do
    manifest_sha256 "c2f1eb5089a4ab5456ab69638a7696e62c1207407a9449b4d5b2fd1b57e24720"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "54f4887e6704f072fb8c5485d8c1036e6a1d0c96ab2aba62d791471ceef33a4c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7a296a9770b416cce194469ba30ead06e62f1490576457fd4769aa776d22fed1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "93fc5dba7e1151fcb58f454be7682c9287c91d645f2de17f78f526cea10acb0a"
    sha256 cellar: :any,                 arm64_linux:       "3d7c2f8517dbf44e465c4d21f6e8f0822344878c05d2ad94409213016737e790"
    sha256 cellar: :any,                 x86_64_linux:      "e6a461f2f6e8ec6c11cc46290a70baef1d14d4722db808c6bfa36732701c9837"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"ttl", shell_parameter_format: "--completions=")
  end

  test do
    assert_match "ttl", shell_output("#{bin}/ttl --help")
    assert_match "Insufficient permissions", shell_output("#{bin}/ttl 127.0.0.1 2>&1", 1)
  end
end
