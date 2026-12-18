class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.21.1.tar.gz"
  sha256 "0eaf42eab880a59e8d0e466979f4ab5c5d014d6fbc3f18616b360e0dd0427a34"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "827790a67baed530d83503108809035d647df205c77081728fe808b1beedce1b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b8af775ee33ff1b82287dc2dc62d14f2490ad6d382c3e31bcb933e0bed33baf8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "55593d3c462f888d419f507e6d396939bae91026b4565e2103b6929132296bbf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6fd512cc4e770c324b0edeb9a61328228aa3ce2d874958dbe37bc56e97dc20b9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bfc819cc5ecd346a84692332ff6f857011037c5552cf45764b715114ce7a7260"
    sha256 cellar: :any,                 x86_64_linux:      "9568418254652fc81ecfb4762adc166de9d2cbbcaedb88a63092094246b00d2c"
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
