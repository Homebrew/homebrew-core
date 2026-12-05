class AwsIamAuthenticator < Formula
  desc "Use AWS IAM credentials to authenticate to Kubernetes"
  homepage "https://github.com/kubernetes-sigs/aws-iam-authenticator"
  url "https://github.com/kubernetes-sigs/aws-iam-authenticator/archive/refs/tags/v0.7.25.tar.gz"
  sha256 "13d9efbf2ec0662127805cb0a1b1ec8fae0df8895e8c173277bc0a559fd518d1"
  license "Apache-2.0"
  head "https://github.com/kubernetes-sigs/aws-iam-authenticator.git", branch: "master"

  # Upstream has marked a version as "pre-release" in the past, so we check
  # GitHub releases instead of Git tags. Upstream also doesn't always mark the
  # highest version as the "Latest" release, so we have to use the
  # `GithubReleases` strategy (instead of `GithubLatest`) for now.
  livecheck do
    url :stable
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "9a8c8f793f85f20bede1539430a8b487521b538a7b1d2958a1feb98c40e8d7b3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "99d92ef9c5b585053efe36e6c9b344b1d83c3812db38bcb1a04aa8efc9f35b44"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "95048e7833066b8fd97bf1f53d28897313ecbf2a1e5f2b0539a0f33973a7e23d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6eaec6bf97e4308d1a157b65a106257409d9ac1d77d3a99c7cd151669be579f1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a5a492df93640b3b7999e6145c7c8f51ab2f989711a9b203408e433b6fa739f2"
    sha256 cellar: :any,                 x86_64_linux:      "a5f641cfc531737ea027e421f218c60db1eb47131762dc1c721f47f71ea14e0b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X sigs.k8s.io/aws-iam-authenticator/pkg.Version=#{version}
      -X sigs.k8s.io/aws-iam-authenticator/pkg.CommitID=#{tap.user}
      -buildid=
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/aws-iam-authenticator"

    generate_completions_from_executable(bin/"aws-iam-authenticator", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/aws-iam-authenticator version")
    assert_match %Q("Version":"#{version}"), output

    system bin/"aws-iam-authenticator", "init", "-i", "test"
    contents = Dir.entries(".")
    ["cert.pem", "key.pem", "aws-iam-authenticator.kubeconfig"].each do |created|
      assert_includes contents, created
    end
  end
end
