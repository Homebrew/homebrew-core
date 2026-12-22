class Proxify < Formula
  desc "Portable proxy for capturing, manipulating, and replaying HTTP/HTTPS traffic"
  homepage "https://projectdiscovery.io"
  url "https://github.com/projectdiscovery/proxify/archive/refs/tags/v0.0.18.tar.gz"
  sha256 "15528cf7fbec7617d4314e732ac6d9ef541446babe141e845b36b4c29fd1a23c"
  license "MIT"
  head "https://github.com/projectdiscovery/proxify.git", branch: "main"

  bottle do
    manifest_sha256 "d48f4af605ffaa4c23488d09b811b5c26ef38b8b9ab7e217982165ade67a1ab1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b6b32868fba7013c36b10e9065c54d221abf2e2b9df40e6de9a7f2bc1fafa2a5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "11011ec092bb9e90bc5890993a28e058e4bdac43e005305d5fb61b0cdbe3b522"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "211557e5983695d9992401c16beb05202f56bd59bdc486f1bc97fd152666dd72"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a63dfcfa5fcf9a8061c1b2d62ec04b7112b9aa57a601e77b70266e6accc60756"
    sha256 cellar: :any,                 x86_64_linux:      "fa771b68c39187e969ba3219a384b7357c62aa6deb2fcdff5bce7e53b1985eea"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/projectdiscovery/proxify/internal/runner.version=v#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/proxify"
  end

  test do
    # Other commands start proxify, which causes Homebrew CI to time out
    assert_match version.to_s, shell_output("#{bin}/proxify -version 2>&1")
    assert_match "given config file 'brew' does not exist", shell_output("#{bin}/proxify -config brew 2>&1", 1)
  end
end
