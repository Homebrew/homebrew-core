class Labctl < Formula
  desc "CLI tool for interacting with iximiuz labs and playgrounds"
  homepage "https://labs.iximiuz.com/playgrounds"
  url "https://github.com/iximiuz/labctl/archive/refs/tags/v0.1.118.tar.gz"
  sha256 "cdf7f8a6486990c213d35f2f4ae00bed9936f6ad937e068acaee229d126ed184"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "f3f48047fbee5167dd81386b3c1cfd3f665ea990eb35f540d25b4fe240b7dec5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2abaa24263b90172486d84f614e7d394b9ca0fe0f0da76eea56be0491dc85fd2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2abaa24263b90172486d84f614e7d394b9ca0fe0f0da76eea56be0491dc85fd2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2abaa24263b90172486d84f614e7d394b9ca0fe0f0da76eea56be0491dc85fd2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ca4b59019f8477fdafd8e43ba22fd10b33452f62fe013b938f681c1b70178347"
    sha256 cellar: :any,                 x86_64_linux:      "da91ecb81c93f4ea0bfd4b72a7ba9359d396bf0e4cb3f8c323ab7602707e2e34"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/labctl --version")

    assert_match "Not logged in.", shell_output("#{bin}/labctl auth whoami 2>&1")
    assert_match "authentication required.", shell_output("#{bin}/labctl playground list 2>&1", 1)
  end
end
