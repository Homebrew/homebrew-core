class AwsNuke < Formula
  desc "Nuke a whole AWS account and delete all its resources"
  homepage "https://aws-nuke.ekristen.dev"
  url "https://github.com/ekristen/aws-nuke/archive/refs/tags/v3.70.0.tar.gz"
  sha256 "2c6cd2d730a0d81a318aa10959fdc837e8c3d32f095d99f41f3b5351dbd9f400"
  license "MIT"
  head "https://github.com/ekristen/aws-nuke.git", branch: "main"

  bottle do
    manifest_sha256 "76a17b3b43c7074dc7ec26be143f4db505d44c1bf9f7d0474003d45fc61d7bf9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "76abb86f969e0f95d8f41ba0e141311e8e3565c2ed7dd9307d32d24021e56356"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "76abb86f969e0f95d8f41ba0e141311e8e3565c2ed7dd9307d32d24021e56356"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "76abb86f969e0f95d8f41ba0e141311e8e3565c2ed7dd9307d32d24021e56356"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7278adf97ba1436ae374be99513c761037b8f5bf406b135d1c219674a6cfde86"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7dfba750750be227e5e532a97c5d801429ff83c117c719fb90abecb04cf4dbf6"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/ekristen/aws-nuke/v#{version.major}/pkg/common.SUMMARY=#{version}]
    ENV["CGO_ENABLED"] = "0"
    system "go", "build", *std_go_args(ldflags:)

    pkgshare.install "pkg/config"

    generate_completions_from_executable(bin/"aws-nuke", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aws-nuke --version")
    assert_match "InvalidClientTokenId", shell_output(
      "#{bin}/aws-nuke run --config #{pkgshare}/config/testdata/example.yaml \
      --access-key-id fake --secret-access-key fake 2>&1",
      1,
    )
    assert_match "IAMUser", shell_output("#{bin}/aws-nuke resource-types")
  end
end
