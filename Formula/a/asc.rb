class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.15.0.tar.gz"
  sha256 "5e7f3a91da1935936308908af2436bcff103170ca507a5943bb73d1d51e36b38"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "20e6e3433ddb4da255e664890de1bc7065bf18aba0f796a798ef97628ee4c1b4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "818b333c81487c761654354e258ff36db1029f65ab1c3c4069e413c8a4fc85a0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e78f4781d811126b584fc87ee98656a9f1305285f94acfb554b751e4c1db2458"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cefb65027208051f33b841f7f14e0c9f14fbaef386153a28f91f5a9317199d84"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7bac3397e7576f22dc33ecd7d9d471a30773dd9f6f50d7318c0ae6d5e08c9a95"
    sha256 cellar: :any,                 x86_64_linux:      "38f165ff2afc562e05b362785104cd63c378ba82bce65b9f299b7835a4968d14"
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
