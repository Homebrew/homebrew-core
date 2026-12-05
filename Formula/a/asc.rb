class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.13.1.tar.gz"
  sha256 "e13dcb33d40af37528deab63cce9c3c780363061dc957519c5fd75fa6131e73b"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "6b61d408ec4c0d7492fc25656bfe211f9167b14a21d97d133ef69cd2f0d6b6ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4d8466ab1776e493eda7c426cb370bcb08bb61d27827e4ed0dd2d7182869c7e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8ee44b60ff8abad19f2647ac2cc80b4dd3d94ebc13514db9ce4fbb885a0663dc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2b4617d37da907f303a7890885b7972d5da8269d92e2d8bbb33ae255154bb458"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "345b5ccfb68b638396b2682b65e0050a30b69fc99d96e66a386e4119a2088a78"
    sha256 cellar: :any,                 x86_64_linux:      "c8dd94891b9b9b2330b1780c7a1b10ef2bb5aaf67827d6236c83e07dbdf0b5dc"
  end

  depends_on "go" => :build

  conflicts_with "asccli", because: "both install `asc` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"asc", "completion", "--shell")
  end

  test do
    system bin/"asc", "init", "--path", testpath/"ASC.md", "--link=false"
    assert_path_exists testpath/"ASC.md"
    assert_match "asc cli reference", (testpath/"ASC.md").read
    assert_match version.to_s, shell_output("#{bin}/asc version")
  end
end
