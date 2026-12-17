class Grype < Formula
  desc "Vulnerability scanner for container images and filesystems"
  homepage "https://github.com/anchore/grype"
  url "https://github.com/anchore/grype/archive/refs/tags/v0.124.0.tar.gz"
  sha256 "11e45594f73761fd4442fc9c147fa28845a06bd08c87c647cb33b3036062cbd4"
  license "Apache-2.0"
  head "https://github.com/anchore/grype.git", branch: "main"

  bottle do
    manifest_sha256 "1864e8d367e015dcd100f463c514ac314848094c913c4b40b1461f5925b9e537"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ed419514c2f1d1b3c6c832aa382091fef6d9ffdb1ddeaf7421204b2998b5d942"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ef8c9e61ce2a608998e827472eb907fbe1e83e145defc306bbf423c89555501d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9631b61b816a0603a44d28a72df239dbd67704c49d3c3272a87c4eba0563525f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f23d1aab491f5f57e69116f6c464a70c6dcb0ed03aeae5c102b923793bc4d1e1"
    sha256 cellar: :any,                 x86_64_linux:      "2ff3938ed147c99402c495460d555b43c717c06c9de7ca9e7bae33315027964b"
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
