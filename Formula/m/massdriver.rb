class Massdriver < Formula
  desc "Manage applications and infrastructure on Massdriver Cloud"
  homepage "https://www.massdriver.cloud/"
  url "https://github.com/massdriver-cloud/mass/archive/refs/tags/2.9.0.tar.gz"
  sha256 "4395329e1250f286d6a204197eed23c2f086212910a5645fc737c908bb89f583"
  license "Apache-2.0"
  head "https://github.com/massdriver-cloud/mass.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "bd5bb14c1d98e688f3c54a13489ca0a32ae565ca71e3bd82b9238c2d7d86d7ac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cf94aafd3da59fcf378736cf3ae2af7a72a95ae2eef43599970c3bfe7a7d9757"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cf94aafd3da59fcf378736cf3ae2af7a72a95ae2eef43599970c3bfe7a7d9757"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cf94aafd3da59fcf378736cf3ae2af7a72a95ae2eef43599970c3bfe7a7d9757"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0909d08de54271c6895b2d8ed6a8606bc17375844c2abf00c7a1daa8c7824ead"
    sha256 cellar: :any,                 x86_64_linux:      "943c01fcdb9e54a05dcf08c7d1bf5a9c1a0a8bb88d48c0018b25d5035a439ba1"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/massdriver-cloud/mass/internal/version.version=#{version}
      -X github.com/massdriver-cloud/mass/internal/version.gitSHA=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"mass")

    generate_completions_from_executable(bin/"mass", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mass version")

    ENV["MASSDRIVER_ORGANIZATION_ID"] = "homebrew"
    ENV["MASSDRIVER_API_KEY"] = "test"
    output = shell_output("#{bin}/mass bundle build 2>&1", 1)
    assert_match "Error: open massdriver.yaml: no such file or directory", output
  end
end
