class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.21.2.tar.gz"
  sha256 "942117151d0578a76d7f498f996667f43b2b7632554eee243a59ed0808d680dc"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "10a7584aa2ef1695f1cb8d07ebe8638b0213646720165ac098995846d926b0dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d54c19e14a709ac189ceb699f92020f84f3912f3d1a8925cffeeafcb8dd9d456"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "73d2ac13bc8141ef114dad4bb31a59d622b928a4010552720b1452bf48d8e04f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c8167f63d0f1b62d2c95cd572b6a3afac90cf3493f37a3e2254211b127ea93b1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "47ddab08c720ada7640331d511c02fba1726d13821c229ffb8fcc8318ffd635e"
    sha256 cellar: :any,                 x86_64_linux:      "f993a2fb0ff70a52357285bcf7a889156e0aaae1a1f10ca753b518464bf5da46"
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
