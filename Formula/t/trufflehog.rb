class Trufflehog < Formula
  desc "Find and verify credentials"
  homepage "https://trufflesecurity.com/"
  url "https://github.com/trufflesecurity/trufflehog/archive/refs/tags/v3.100.2.tar.gz"
  sha256 "5cf1bee631053886f1c7d31efcbd589a211e3f2a0563a7094b0de478427ba743"
  # upstream license ask, https://github.com/trufflesecurity/trufflehog/issues/1446
  license "AGPL-3.0-only"
  head "https://github.com/trufflesecurity/trufflehog.git", branch: "main"

  bottle do
    manifest_sha256 "f6363a59c5b5376ecf5b8f8e2f0d1f783aaafeb7cc3107cf790872fc8c079041"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f9e6ab08b2d9d49a162ba94af9bacba227891581cfb8c6d22a3f4ddfe63cb7f0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6906999c8a9976cca30345495bd7e56b48a4ff87a8d4cc6ad08e3440def21d13"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5e3ebefdfac553d0513729165076ed31ce47b5d68a9bcee22a71b5f7f10a8eef"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8ee6937bd9c1e9309d848d2e40ae23d420ac1b4e4d92ea7a675d8c862a735a09"
    sha256 cellar: :any,                 x86_64_linux:      "7b1056cf0f5a414e91b63686523db7230b138e8376836356bb8da1c5aa4c35d2"
  end

  depends_on "go" => :build

  # `test do` block scans a GitHub repository
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/trufflesecurity/trufflehog/v3/pkg/version.BuildVersion=#{version}"
    system "go", "build", *std_go_args(ldflags:)
    man1.install "docs/man/trufflehog.1"
  end

  test do
    repo = "https://github.com/trufflesecurity/test_keys"
    output = shell_output("#{bin}/trufflehog git #{repo} --no-update --only-verified 2>&1")
    expected = "{\"chunks\": 0, \"bytes\": 0, \"verified_secrets\": 0, \"unverified_secrets\": 0, \"scan_duration\":"
    assert_match expected, output

    assert_match version.to_s, shell_output("#{bin}/trufflehog --version 2>&1")
  end
end
