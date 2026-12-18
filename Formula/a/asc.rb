class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.21.0.tar.gz"
  sha256 "1221fe6d931d2b334253a43b008060ccbb355350d3836b340ee0cbf5087fae80"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "30efb1e0d60a058e8c10a3817dfaad0d93d751696d6b81103aa6855e63b3c4a7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "37ba15d5c8e33bede04de01ce5e92d636cabe3350d4b81bae099b935531a65f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "43d94f10fc30e098499bb6899e42c40f6e449d333cae73d3d90d7ab5a3e77d71"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "af6103084f8369a81259f78c73eb1c0f9b703993dd1eff5166e2ea9796cc8a72"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6b3e6b8fa039907b95a082baa6b0ed647898d7dc04bc88dbdd9f382de5b00a0a"
    sha256 cellar: :any,                 x86_64_linux:      "4d4e08470fab9113f2480e7de5444002348b9492a97d3678bbdde6d99939ec8b"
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
