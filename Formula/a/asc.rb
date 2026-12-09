class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.17.0.tar.gz"
  sha256 "5fa67015d67055fabc61d42508d982a4e6320edd1bb20e227dc878f7281478f5"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "0386490f1cb118cf1d8cbd238d2ec5116d4f8b2518d66f330f3a093e675ee096"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e9cc194c7b35cab28c308d10cc20f8ccd9fae0ee1c5bc2a7c966c80a281414f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b79eef3b6016d25ba7e964924489d238b5a2bebca90a6a0505eb72ec942011de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4594d51e4dd0dd3d640ea36cd7752c730a566746771a3e9f24a4905d0fbf15ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a9362ce18b11d302b49a4cc8b0c4900aee6f6ce16e691bc4c29607acb1d021f4"
    sha256 cellar: :any,                 x86_64_linux:      "2a533d867c6f6f4b33c795d4d1fc2e71f7870fa6a2eb813e2e1e8118f1193257"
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
