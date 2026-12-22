class Grype < Formula
  desc "Vulnerability scanner for container images and filesystems"
  homepage "https://github.com/anchore/grype"
  url "https://github.com/anchore/grype/archive/refs/tags/v0.124.0.tar.gz"
  sha256 "11e45594f73761fd4442fc9c147fa28845a06bd08c87c647cb33b3036062cbd4"
  license "Apache-2.0"
  head "https://github.com/anchore/grype.git", branch: "main"

  bottle do
    manifest_sha256 "2e8a397f3a662550fb8c64b966d72f8e5c1d12e7675f5ab7fb7451163a65db0b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "16bc17b3f428c9e574e842ec076fbe5628cf38ca298e2b0135898a04f03aa7a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8f24a114d880ebb149166531c0bc47d891f2378aea26ffc81c112cc51dc7c815"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b76cae65731ba29e17dbae8aeda86f7f6a3d65286bbaf84682b756aa97e62290"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "be19347672ecfc9210f277231e60b57dddd9f84de49ca607441b7485b1507fd2"
    sha256 cellar: :any,                 x86_64_linux:      "5ab6be91abfebff35e04b18acb14b8283a2d15512a3be88c9a8a3c5f6d19e4ed"
  end

  depends_on "go" => :build

  # `test do` block downloads the vulnerability database
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.gitCommit=#{tap.user} -X main.buildDate=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/grype"

    generate_completions_from_executable(bin/"grype", "completion")
  end

  test do
    assert_match "database does not exist", shell_output("#{bin}/grype db status 2>&1", 1)
    assert_match "update to the latest db", shell_output("#{bin}/grype db check", 100)
    assert_match version.to_s, shell_output("#{bin}/grype version 2>&1")
  end
end
