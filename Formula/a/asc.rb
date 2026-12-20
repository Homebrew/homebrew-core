class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.21.3.tar.gz"
  sha256 "816ae2c71a608e2fc1076994726bf6c97bab666ae70b870250b08946b2433261"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "dea450b579fc1ad96f1fad5b485edc03808e4e84c0690635e838efadaea71dbe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "75c67ff9a91a64ac1317b37fa43a64f79040418b28234320970eccbcf51f6b8b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f48e563a93ab6b06b6b0340e7bc9556db9eb7d3e324b208f648d3baca4f854fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "86c34ea13d6eb3d0baf907a53db8c56744028e20088de64aa10f43bbbe0c5bef"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8ccff9187346e1ac2712a635469c4f6f41e91e7272600c9d3607d32b0c6b983b"
    sha256 cellar: :any,                 x86_64_linux:      "185768a29f459e66b44e08a13113212a6b5f7e4841d38327a832071bbb09088a"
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
