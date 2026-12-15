class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.18.3.tar.gz"
  sha256 "f2b9d2ed905bf80079b4c6c91eb7c885727457c827eea818927c84f6e30e9129"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "28c24615c1b64f1bdd5037c256c46947c02aa2e49964117ab937c8066b86cb04"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "253ebe7d6abeb7ff2da0162e56e264e382b737a8773c295c6e92709fc80230a7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ba9f24d1f3d3213557515f5e5188ff0ad6619539d99caaaf5c3170a152af6a5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9e541b146096dc8d09ef9a4935eb0aa6a3b8c398b7d3ae6f907d91f178648d60"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dec96f3bbe91e2f0ee5320b7d8c3c00d822424d981394bc74d14e5b02ab0fbfa"
    sha256 cellar: :any,                 x86_64_linux:      "3f37ed143a0baec51c6d1e9f0a68084e6dcd4bd1277af8d1ffc1629865e18b81"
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
