class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.18.2.tar.gz"
  sha256 "293711afeb888dcebba520f02336be4a0e94871ac8bc03beb49dc6312b41556b"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "f89a284cde2a9c278ea678b4b934e5af99a0049487dd46038ae898cba962ee1e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fe63530e7cfde4a6f742973b45b0b830243aa0e01bc55046da95886984418a8b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "08bfda561874ed9f2f87dc8fbf814cdad26ba1252ce57d237abf4cc2a056dff7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "29a8c5dd8977901346e3b0c15ef2ab1e2e9420588f7bb3dc10635d0b31d15b2a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "15978969da37c37c9dd777887177518f8abf103243dd24997ec4a34470e9eff2"
    sha256 cellar: :any,                 x86_64_linux:      "41a3821a9c7e1f9c86dc3e9871b74e7d916200e1c0b655c7b4c49c428e29c0e4"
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
