class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.19.2.tar.gz"
  sha256 "f761a5fcea8e806dc97d5eebb3af116dfc81e83a291c608a14176ec2d2308b3f"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "4bb7fe52570cb7c2bcadc067db018866d356a4483ebba7be4e518e79553aa475"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cc5744ebe92c2c85b8d5422e8025f457bdb345c835ee6c8539a18de8986fd823"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "82789f98574315022faede63706054e11d09e96d40d1eb9da52b93af96a61b3b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d75a90ac9025f475702abe0e17e05c7c32482ca4452c267c90163037332f7690"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9fe5da4f22dc4c9d7eef91df264d02186c8aa8902a0441209f35a118d0c8d25f"
    sha256 cellar: :any,                 x86_64_linux:      "934f296efbcbd4cac1423ba0a89034c7732e6a7945ed0858f93c773c1db466c6"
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
