class BitbucketCli < Formula
  desc "CLI for Bitbucket Cloud and Data Center"
  homepage "https://github.com/avivsinai/bitbucket-cli"
  url "https://github.com/avivsinai/bitbucket-cli/archive/refs/tags/v0.44.0.tar.gz"
  sha256 "8d5e64560004c4a79b0a927031529b38bb16c639c0c9ed4e56c0247591651d67"
  license "MIT"
  head "https://github.com/avivsinai/bitbucket-cli.git", branch: "master"

  bottle do
    manifest_sha256 "db220b35f11d745efbbcf30b649193af5e787e4875d2ec881309199c5997f2c9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7a45cfdcd5465ce9905de3be8eac4ce11ad166e676a00555ababf02f450b69a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "46df20600f79cbeae5ba7c9bf87d7593338929320c7c244595dac35df93ae567"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d08136d7e8d8b0d860ebedeea042b2de3a809e56fee7d6e102d3af1782f8de33"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cbd3d310dc178b37d98dbf15a5403d28dfdda25c99dc3ede5fc5615344a92f89"
    sha256 cellar: :any,                 x86_64_linux:      "271e5d950f8b8019012809374a811ac6ccd19c13b6dceea0e50003e7e7943b24"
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
