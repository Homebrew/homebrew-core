class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.47.1.tar.gz"
  sha256 "59f33a98a4980a3b5a053928d4b1c8b11e2153d801c700e026e5e37f68b013bc"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "030bed458ae1c6cf9f817f49320a790428b398ffd99f6064ba31532ddb54988b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a1532c5e5b30b8adc66abf4f64fd717cba7bba3f80c4e80e9b8e9d1d6e342f33"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "abb6b25a19d154e516830324ae6c17a876509e0fc5657d7cb6ad0d04ec79207e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6ba09f1a37cca4630d69fe6e40e7aa8f31bd3364a8c2be7f4d4eaa059fe9c927"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "573f147eddc1ec425505496923380c522999406d856dea461845ed8f1e54bcc2"
    sha256 cellar: :any,                 x86_64_linux:      "4be8a8037d0dde7a9dff60b8105820b5d90c953998b26362efe5c13adefac8e3"
  end

  depends_on "go" => :build

  conflicts_with "bkt", because: "both install `bkt` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/avivsinai/bitbucket-cli/internal/build.versionFromLdflags=#{version}
      -X github.com/avivsinai/bitbucket-cli/internal/build.dateFromLdflags=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"bkt"), "./cmd/bkt"
    generate_completions_from_executable(bin/"bkt", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bkt --version")
    assert_match "No contexts configured", shell_output("#{bin}/bkt context list")
    assert_match "no active context", shell_output("#{bin}/bkt repo list 2>&1", 1)
  end
end
