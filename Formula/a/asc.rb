class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.12.0.tar.gz"
  sha256 "464aa07d171470fe867eaa343a02c4f212c3d5e5976f6a744cb826fa4d34c965"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "10a6bea146839883676132b99ef7fd546636e46ca7904ba99717fbc810021c6d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6185685c82538e1cedf01b475dbee5faab03f19f6ee526e2d0fcaed78da76a44"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d3e504c5bdace9523f178f3978ba9ebc677c243c6d59a58a0d43048e87d7ba9c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5a57d64e36eb75725963f9420e121862998dce98b99c2c95f6eb5a7263f75e20"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2460f7b4623d2c8c0f07b4a5316067b6aee0c96940ad6a1f3a0d7f8780cf79da"
    sha256 cellar: :any,                 x86_64_linux:      "e9f3f524f3895dbaf61c228d4fb6e3b8290bf16fa2a3d101d7870244d9b65630"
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
