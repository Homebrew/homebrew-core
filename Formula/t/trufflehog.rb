class Trufflehog < Formula
  desc "Find and verify credentials"
  homepage "https://trufflesecurity.com/"
  url "https://github.com/trufflesecurity/trufflehog/archive/refs/tags/v3.101.0.tar.gz"
  sha256 "385e2aeebe2200d6f5fa4b9a4a04361dc6d7b97c96a3c33461479da142f4f6c1"
  # upstream license ask, https://github.com/trufflesecurity/trufflehog/issues/1446
  license "AGPL-3.0-only"
  head "https://github.com/trufflesecurity/trufflehog.git", branch: "main"

  bottle do
    manifest_sha256 "b1eb279dfe38bd01d3ca3fc8e9550b571034ae798cc36d50e446f927b7e1f224"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8c80ca45a360409ce5485e1415b54950555c6bf72829c7fb19d8c776bd6631ce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "977e1c9be6c828f1e51d2323257221d31a4c87eb5293d92eacfd8c675c361cc1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e3770f350413b6ca3e5426e99c26b81365880a7467e72665b2e97d09053a49e2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8cd61e76132194402646503080a36867ea0420652e84395f275c6d744426f054"
    sha256 cellar: :any,                 x86_64_linux:      "07fdc1a3312154e6cd567571d3230ef88c0c02cf5e5ab5e97ae342b267b3436a"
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
