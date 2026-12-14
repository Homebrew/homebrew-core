class Proxify < Formula
  desc "Portable proxy for capturing, manipulating, and replaying HTTP/HTTPS traffic"
  homepage "https://projectdiscovery.io"
  url "https://github.com/projectdiscovery/proxify/archive/refs/tags/v0.0.18.tar.gz"
  sha256 "15528cf7fbec7617d4314e732ac6d9ef541446babe141e845b36b4c29fd1a23c"
  license "MIT"
  head "https://github.com/projectdiscovery/proxify.git", branch: "main"

  bottle do
    manifest_sha256 "8c56704a167808f9eb94ded6be4d0073104f1dc55a61400994a85fe2d029f50e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "be2ee187f746d136f5e3a9171a7fb6cc4a2772bb47f0786a9c83042613880a4e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "34dec2b71f029c5f2775a2ccbc203f6bc4ae07caaf22fcdb69233c69fe13d0bc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "04a2742661f9f87e11595a0c1f3cf0946609366143e84b99f46580c1d38248fa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ba397f584a5de895a93f23d7d9b4b5dbd0bfb3247c64428cd2580ff6117df8eb"
    sha256 cellar: :any,                 x86_64_linux:      "75cc238ff5ef3662a1042d38eb9097d3f5c0fa96c50129dd2ef1d6d5bd2a1a44"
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
